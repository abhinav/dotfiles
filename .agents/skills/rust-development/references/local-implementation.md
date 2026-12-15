# Local implementation

## Let the reader follow the operation

Keep the main decisions and their consequences together.
Inline a forwarding helper, two helpers that only make sense together,
or a classification whose return type merely encodes where its one caller
should `continue` or `return`.
A callback can be the clearest place to see the whole sequence.

Extract a step when its interface lets readers skip the details.
A top-level overview, a complex guard, a loop body with its own early exits,
repeated error handling, or a query exercised directly by tests can justify
a helper even with one production caller.
If inlining buries the steps in nesting or repeats a substantial block,
give that work a name.

Prefer methods for related operations on a local type, especially when
one argument changes (`&mut self`) and the rest are inputs.
Use an associated function to construct a value and a free function when
the natural receiver belongs to another crate.
Save closures for callbacks, repeated work capturing locals, or test fixtures.

## Show how each case proceeds

Bind the successful value and move on with `?`, `let ... else`, or a `match`
whose other arms exit.
Bind a multiline expression before matching on it.
Keep nested matches when they select a value or express a decision table
or state machine.
For a policy with overlapping conditions, order guarded arms by precedence
and explain why each non-obvious case wins.
Move common work before the match when evaluation order permits.

For retries or state transitions, a `loop` can match each result,
update state, and `break` with the final value.
Label a loop when a reader could misidentify which loop an exit affects.
Use a block expression to limit the lifetime of temporaries.
An ordinary block leaves the destination of `?` unchanged.
In async code, a local result can bring several failures to one cleanup path.
Illustrative fragment:

```rust
let result = async {
    session.write_header().await?;
    session.write_body().await
}
.await;
if result.is_err() {
    session.discard().await;
}
result
```

If you extract a helper solely to limit where `?` returns, say why at the call.
Consider cancellation separately from returned errors.

## Read expressions in evaluation order

Split inside-out expressions into named steps.
Use separate bindings for independent calculations instead of building
a tuple only to destructure it.
Name meaningful constants or derive sizes with `size_of::<T>()`.
For example, a fixed-width read can show the bounds check and conversion
without a hard-coded byte count.
Here `from_le_bytes` determines the chunk size.

```rust
fn read_count(input: &[u8], offset: usize) -> Option<u32> {
    let remaining = input.get(offset..)?;
    let bytes = remaining.first_chunk()?;
    Some(u32::from_le_bytes(*bytes))
}
```

Keep a chain that reads in order, even with an intermediate `?`.
Place a needed comment directly above the relevant link.
Prefer familiar idioms such as `value.ok_or(Error::Missing)?`, direct
`.context(...)`, a pattern like `Ok((.., current))`, and array literals.
Use `if condition { Some(value) } else { None }` when a compound or
multiline condition makes `then` hard to follow.

## Expose useful type information

Add a local type annotation when understanding an expression otherwise requires
tracing later uses or another declaration, especially for `parse`, `into`,
and the result of a complex iterator chain.
Prefer annotating the binding when it identifies the value for the reader:

```rust
let limit: usize = raw_limit.parse()?;
```

Use a turbofish when the operation itself needs the type argument
or there is no useful binding to annotate.
Keep inference when the initializer or nearby context already makes the
relevant type clear; do not spell out unwieldy iterator or closure types.

## Keep ordinary operations in ordinary Rust

Prefer functions, types, traits, and modules when they express the needed contract.
Introduce a custom macro or code generation when required syntax or repeated
structure justifies the cost of understanding expansion and generated behavior.
Account for effects and control flow hidden from the call site,
and the ability to navigate and debug the implementation.
Use a declarative macro when it meets the need without procedural machinery.
Established derives and standard macros remain appropriate for their usual jobs.
