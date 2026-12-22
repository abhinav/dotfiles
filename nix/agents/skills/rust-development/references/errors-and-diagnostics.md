# Errors and diagnostics

## Follow the project's error representation

Choose from the error libraries the project already uses:

| Existing usage | Default for new code |
| --- | --- |
| Neither `anyhow` nor `thiserror`, and no equivalent library | Use neither. Use standard-library errors or handwritten `Display` and `Error` implementations. |
| Both `thiserror` and `anyhow` | Use `thiserror` for concrete errors in reusable modules and library code; use `anyhow` for application orchestration, top-level propagation, and generic test errors. |
| Only `thiserror` | Derive concrete production errors with `thiserror`; use lightweight standard-library error results where only propagation is needed. Do not add `anyhow` by default. |
| Only `anyhow` | Use it for application propagation and generic test errors. Handwrite concrete errors where a reusable contract needs typed distinctions; do not add `thiserror` by default. |
| Another error library | Follow how the rest of the project uses that library, including its test conventions. |

Choose typed distinctions from what callers handle, as described below.
Application orchestration often just adds context and propagates failure.
With both libraries, the signatures can look like:

```rust
// Concrete LoadError derives thiserror::Error; definitions and bodies omitted.
fn load(path: &Path) -> Result<Settings, LoadError> { /* ... */ }

// Application code can propagate LoadError with ? and add operation context.
fn run() -> anyhow::Result<()> { /* ... */ }
```

A module inside an application can still have a reusable typed contract.
Choose by the caller's needs, not whether the file belongs to a binary crate.
Do not replace established error libraries with handwritten boilerplate.

## Keep distinctions that callers act on

Return a typed error when callers use its distinctions for retry, fallback,
rejection, or another supported decision.
Keep those distinctions about the operation's contract,
rather than making a public variant for each implementation step.
Retain those distinctions until the handling decision is complete.
Where callers only propagate and report, use the project's established opaque
error type, or a lightweight standard-library result when no such type is in use.
Classify upstream failures consistently across sibling operations,
retaining the cause in a shared domain error when useful.
Translate to transport errors at the boundary.
Choose HTTP status codes by what the client should do next.

Preserve a cause as an error value when wrapping it.
Add context where the operation or input becomes known,
such as the attempted action and relevant path or identifier.
Converting a cause to a string loses structured inspection and its own sources.
With `thiserror`, use `#[error(transparent)]` when the source alone
identifies the failure.
Avoid repeating the same context at each layer.
If sending the request and reading the reply can yield the same error,
give each wrapper a short operation message and retain the source.
Pass an owned `format!(...)` result directly to a constructor that can
take it instead of borrowing it for another copy.
When no error library is in use, a handwritten wrapper can retain that context:

```rust
/// Failure to load the selected document.
#[derive(Debug)]
struct LoadError {
    /// Document whose contents could not be read.
    path: std::path::PathBuf,
    source: std::io::Error,
}

impl std::fmt::Display for LoadError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "failed to load {}", self.path.display())
    }
}

impl std::error::Error for LoadError {
    fn source(&self) -> Option<&(dyn std::error::Error + 'static)> {
        Some(&self.source)
    }
}
```

The standard trait implementations inherit their trait contracts.
The outer message supplies operation context;
the cause supplies the reason it failed.
The reporting boundary must display both.

## Report useful context once

Choose one owner for reporting an operation's failure.
Lower layers should generally return errors with context,
rather than logging and returning the same failure for another layer to log.
A handled retry or deliberately recovered failure can need its own diagnostic;
that is a separate event with its own purpose.

Inspect the project's reporter before changing error messages or source chains.
Preserving `source()` is insufficient if the final formatter prints only the
outer message.
For an existing `anyhow::Error` reporting boundary:

```rust
eprintln!("{error:#}");
```

Here alternate display includes the cause chain;
ordinary `{}` displays the outer error.
Other error types have different formatting contracts.
Preserve established diagnostic behavior,
and avoid putting a cause in both the outer display and its source chain
when the reporter would then duplicate it.

Use an error's stable fields or variants for program decisions,
rather than parsing its human-facing display text.
Include enough context for a useful report without exposing credentials,
private payloads, or other data outside the intended diagnostic contract.

## Write messages for the person who will act

Name what failed, then why.
Identify the actor when that helps someone fix the problem.
Include safe identifiers for correlation, both items in a collision,
and both sources and values in a disagreement.
Use familiar units and notation, such as hex offsets for a hex dump.

Lead operator status with the affected resource and what happened to it.
Check product terminology.
Omit internal components and addresses unless the reader can act on them.
Support tools may need those details.
When fallback succeeds, report failed attempts too.
For example, “Replica B accepted the upload after replica A timed out.”
For repeated waits, include elapsed time.
Give each field in a multiline report its own line labeled by source
or time, such as “state before” and “state after”.

Choose log levels by the condition, even if the process continues.
Use `error!` for bugs, corruption, or required intervention,
`warn!` for expected degradation, and `info!` or `debug!` for normal events.
Describe the failure itself, even when logging from code that records it.
Use the project's chain formatter and structured fields, including
`%` and `?` for display and debug where supported, instead of allocating
strings just to log them.
Check whether the framework already reports the event.

## Make panics describe broken invariants

Use `match`, `if let`, or `let ... else` to bind a present or successful value
instead of checking a variant and then calling `unwrap`.
The chosen branch should supply the value directly:

```rust
if let Some(job) = jobs.pop_front() {
    submit(job);
}
```

Handle operational failures or return them with context.
Even an apparently impossible value from a peer, file, or database
can recur on every restart.
Reject unusable configuration at startup.
Skip a bad record only when the contract permits incomplete results
and the remaining answer is still true.
For example, if an unreadable row could contain the highest issued number,
return an error instead of allocating from the largest readable value.

Assert or panic on a broken internal invariant or a forbidden call state.
State the invariant and include useful values.
When the distinction is subtle, explain the proof beside an `unwrap`
or distinguish misuse from operational failure in the types.

When `expect` expresses an invariant, state why the value must exist:

```rust
let selected = candidates
    .get(selected_index)
    .expect("selection index was produced from this unchanged candidate list");
```

This justification must be established by the surrounding code.
Prefer handling the missing case when ordinary mutation or external input
can invalidate the assumption.
Do not mechanically replace every `unwrap` with a longer message,
or add recovery that hides a broken invariant.

Reusable operations return their result to the owner of the process.
Let that owner finish required cleanup and return its exit status.
Calling `std::process::exit` skips stack destructors,
so it can abandon resource completion even on an otherwise successful path.
