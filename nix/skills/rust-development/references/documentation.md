# Documentation

## Tell callers what they can rely on

Use `//!` to orient readers to the crate or module, its entry points,
and the responsibilities callers retain.
Use `///` for item contracts.
Explain what a type represents and how callers use it before describing
relationships among its fields.
Put missing meaning such as units, range, ordering, and sentinel values
on the relevant field, variant, constant, or payload.
Keep whole-value invariants on the type.

Start a function summary with a verb in the file's usual style.
On public operations, describe success and every condition that produces
`None` or `Err`, including any effects left after partial failure.
Keep obvious private helpers brief.
Explain private contracts and surprising cases, skipping comments that
only repeat a declaration or catalogue routine no-op branches.
For trait implementations, inherit or link the trait contract and document
meaningful differences.
Document generated declarations at their source.

Use `# Errors`, `# Panics`, and `# Safety` when applicable,
with conditions and obligations rather than a list of type names.
For example, an abbreviated method implementation:

```rust
/// Replaces the label, reusing its buffer when possible.
///
/// # Errors
///
/// Returns [`InvalidLabel`] if `text` is empty or contains a line break.
/// The existing label is unchanged on error.
fn set_label(&mut self, text: &str) -> Result<(), InvalidLabel> {
    validate_label(text)?;
    text.clone_into(&mut self.label);
    Ok(())
}
```

That contract requires validation to enforce the stated restrictions
before mutation.
The signature already presents parameter and result types;
explain their relationship and consequences instead of restating them.

State material ownership and cost behavior, including retained borrows,
storage copies, and shared handles.
Document cancellation, abandonment, and completion obligations
when resource effects can outlive the call.
Claim allocation, complexity, atomicity, or compatibility guarantees only
when supported by the intended contract and implementation.

## Explain the reason at the decision

Use `//` beside the code that depends on an ordering constraint, a deliberate
tie-break, or a reason to avoid the obvious implementation.
Explain what a surprising match arm means and what earlier checks ruled out.
A short step label or a numbered overview can orient readers in a long path.
Put warnings where the next mistake would occur.
Keep a useful explanation from the discussion, omitting the task history,
repeated context, and links that leave the reader to infer the point.

For unsafe operations, follow the distinct caller and implementation
contracts in [Unsafe abstractions](unsafe.md#separate-caller-obligations-from-local-justification).

## Write literal comments and messages

Make each explanation understandable on its own.
Name the thing, event, or time a reader would otherwise have to guess.
Use complete sentences with real subjects and verbs.
Short field descriptions can follow their neighbors.
Unpack stacked nouns and check who owns what and which way a request travels.
Use established terms, defining an unfamiliar one only when it will recur.
Cut slogans, metaphors, and repeated transitions.
Keep a relevant joke alongside the literal explanation.

Say what an operation establishes.
For example, a controller accepting a shutdown request tells us neither
that the machine stopped nor that power to the outlet was cut.
State known guarantees plainly, label estimates, and leave out speculative
motives or promises of future fixes.

## Make examples teach supported use

Use intra-doc links such as ``[`Message::as_view`]``
instead of hard-coded rendered HTML paths.
Write public examples through the intended public API;
a link to a private helper cannot supply an external caller's contract.
Fix that explanation without widening visibility.

Add examples that teach a meaningful use or decision,
not a separate example for every trivial getter.
Keep error propagation and essential lifecycle obligations visible;
hide only incidental setup.
Make examples runnable by default.
Use `no_run` when execution needs an unavailable environment
or inappropriate side effects, while preserving compilation coverage.
Use `compile_fail` for an intentional rejected use,
and verify the intended restriction causes the failure.
Use `ignore` only for a useful intentionally untested fragment
with its reason visible, not to conceal a broken example.

After a rename or refactor, reread affected comments, links, examples,
errors, and status strings against the resulting behavior.
Carry the new term through each message.
Where rustfmt skips macro invocations or string continuations, wrap them
by hand at 80 columns without changing the emitted text.
Check required documentation coverage and links with available diagnostics.
