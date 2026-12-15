# Testing

## Place tests by the boundary they check

Choose test placement from the boundary being checked.
Unit tests can remain inline; a separate test file is optional.
When splitting a module's unit tests into a separate file,
keep them in its child module named `tests`, gated by `#[cfg(test)]`.
For `src/foo.rs`, put the tests in `src/foo/tests.rs`
and declare the child in `src/foo.rs`:

```rust
#[cfg(test)]
mod tests;
```

The separate file contains the test module's items directly.
This preserves `foo::tests` and access to `foo`'s private items through `super`.
An integration test is a separate crate and checks external access.
Do not widen production visibility to fit a test directory.
Choose the test that detects a failure of the supported contract;
Rust's test layout does not make integration tests universally preferable.

## Check what the operation changed

Assert the promised effects alongside the return value.
A cleanup test should detect a method that returns the expected count
but deletes nothing.
Exercise the actual production query or mapping, avoiding copies in tests.
Test the project's behavior, leaving language mechanics, framework behavior,
and incidental details out of assertions and comments.

Share a new helper where other suites can use the same operation.
Give relevant fields realistic, mutually consistent values.
Use conspicuous placeholders for irrelevant details that still satisfy
the fixture's constraints.
Pass the time being evaluated as input to deterministic logic.

## Make failures name the behavior

Prefer separate `#[test]` functions calling a shared helper over a loop
through handwritten cases.
Each can run independently and a failure identifies the case.
Keep loops over a production inventory such as every registered resource
or enum variant, so additions receive coverage automatically.
When the project already uses [rstest](https://docs.rs/rstest/latest/rstest/),
or the user requests it, use rstest for tests that need its parameterized cases,
fixture injection, or other features.
A test with no rstest features uses `#[test]` or the project's async test
attribute, such as `#[tokio::test]`.

Choose scenario grouping before case syntax, including loop/table conversions
to rstest.
Parameterize inputs and expected observations within one understandable
setup, action, and checking sequence.
Each case's name, arguments, and nearby body should explain its state, action,
and why the result follows.
Shared construction, API calls, or assertion macros alone do not justify grouping.

Case data should have a meaningful use in every case.

| Case relationship | Grouping decision |
| --- | --- |
| Data varies within one scenario | Configuration booleans passed to the operation, complete expected `Result` values, predicate results, and related output fields can fit with unconditional checks. A short branch inspecting the actual result is reasonable when the shared action and expected outcomes remain clear. |
| A parameter selects different scenario histories: which state to establish, which failure to induce, which steps to perform, or which outcome to expect because of those choices | Split into named tests or coherent parameterized groups with distinguishing setup, actions, and expectations together. Even one environment/backend flag can require reconstruction across separated branches. |
| Unused columns, placeholders, assertion-enabling flags, or callbacks selecting steps | These are further signs to split. |

Judge grouping by the reader's reconstruction work, not parameter count
or repeated setup.
Helpers and fixtures may share incidental construction or meaningful setup;
moving a scenario selector into a helper does not reduce reconstruction work.

## Express cases with rstest

Use named `#[case::description(...)]` rows for related inputs and outcomes.
Each row becomes an independently runnable test with its own failure report.
Success and error cases can share a test when the expected result carries
the distinction and every case runs the same check:

```rust
use rstest::rstest;

// The application's parse_port rejects zero even though it fits in a u16.
#[rstest]
#[case::leading_zeroes("004", Ok(4))]
#[case::reserved("0", Err(PortError::Reserved))]
#[case::overflow("65536", Err(PortError::OutOfRange))]
fn parses_port(#[case] input: &str, #[case] expected: Result<u16, PortError>) {
    assert_eq!(parse_port(input), expected);
}
```

Use `#[values(...)]` for independent input dimensions
when every combination meaningfully exercises the same claim.
Check the product size; use case rows for values that belong together.
Filtering combinations in the body can leave passing tests that check nothing.
For `#[files(...)]`, group corpus files by the contract they exercise
and apply the same operation and checks to each file in that group.

Use `#[fixture]` for environment construction or a meaningful setup operation
whose name and contract let the reader understand the test without opening it.
Keep behavior-defining state visible at the test site:
a file replacement test should show the prior contents and the replacement.
Fixture defaults, dependency chains, and shared case templates earn their place
only when each scenario remains understandable where it is used.
For parsing tests, pass the original input to the parser in the body;
implicit fixture or case conversions must not perform the behavior under test.

Use the project's supported rstest version and runtime conventions.
For syntax and advanced features, consult its
[test attributes](https://docs.rs/rstest/latest/rstest/attr.rstest.html)
and [fixtures](https://docs.rs/rstest/latest/rstest/attr.fixture.html)
documentation for that version.

## Keep test errors lightweight

Use assertions with useful diagnostics for the behavior under test.
Let fallible setup and helpers use `?` with a cheap error representation.
Choose that representation from the project's existing libraries using
[Errors and diagnostics](errors-and-diagnostics.md#follow-the-projects-error-representation).
For a project using `anyhow`:

```rust
#[test]
fn settings_round_trip() -> anyhow::Result<()> {
    // Fallible setup, operation, and assertions omitted.
    Ok(())
}
```

Without a generic error library, a result such as
`Result<(), Box<dyn std::error::Error>>` or a simple string error is sufficient.
Production error contracts do not require a corresponding test-only hierarchy.
When testing production error behavior, assert its relevant variant or fields
instead of converting it to text and losing the distinction under test.

## Keep resource owners alive

Apply [Resources and completion](resources-and-completion.md)
to fixture guards and child processes, including assertion failures and timeouts.
Pass a temporary-resource guard's borrowed path when setup needs a location;
moving the guard into an `AsRef<Path>` argument can drop it before the test runs.
In rstest, a `#[once]` fixture shares a value that is never dropped;
use it only when shared state and process lifetime fit the fixture's contract,
not for resources that rely on ordinary destructor cleanup.

Configure child environments and working directories through `Command`
instead of mutating process globals shared by parallel tests.
When checking a CLI contract, run the actual package binary.
For a project already using `tempfile` and a binary named `widget`:

```rust
let fixture = tempfile::tempdir()?;
let output = std::process::Command::new(env!("CARGO_BIN_EXE_widget"))
    .current_dir(fixture.path())
    .env("APP_MODE", "test")
    .output()?;
assert!(output.status.success(), "stderr: {:?}", output.stderr);
```

Keep fixtures in the parent when the child exercises process termination.
For a long-lived child, its test fixture must own termination and waiting
on assertion failure and timeout paths too.
For a terminating command with bounded output, `output` or `wait_with_output`
can collect its outcome without a custom stream fixture.
Use explicit stream handling when output is unbounded or the fixture stays alive.
Check fallible cleanup explicitly when cleanup success is the behavior under test.

## Observe timer behavior rather than elapsed wall time

For async rstest tests, retain the project's runtime test attribute
and the fixture's readiness, shutdown, and joining obligations.
A test timeout bounds waiting; it does not establish readiness or cleanup.

In projects using Tokio, prefer its paused clock for Tokio backoff,
deadline, and interval behavior.
Synchronize readiness before timing the event,
then observe the resulting state transition or completion.
For a delay contract, have the worker report when it armed the timer
and timestamp the attempt with Tokio time:

```rust
let started_at = timer_ready.recv().await.expect("worker should arm its timer");
let attempt = attempts.recv().await.expect("worker should retry");
assert_eq!(attempt.number, 2);
assert_eq!(attempt.at - started_at, backoff);
```

Awaiting the attempt lets the paused clock advance to its deadline.
The timestamp assertion detects an early or late retry.
Jumping straight to `backoff` before the receive would hide an early deadline:
the worker could run at the jumped clock value instead.

The channel receive establishes progress;
the fixture must still own worker termination and joining.
`advance` makes timers ready without waiting for their tasks to finish.
Repeated `yield_now` calls do not establish readiness either.
Prefer awaiting the operation with automatic clock advancement
when that directly expresses the scenario;
use explicit advancement when the test needs a deliberate jump.

A paused Tokio clock does not control `std::time::Instant`, external processes,
or blocking work.
Keep tests of those boundaries when their behavior matters.
For executable documentation and intended rejection examples,
use the [documentation guidance](documentation.md#make-examples-teach-supported-use).
