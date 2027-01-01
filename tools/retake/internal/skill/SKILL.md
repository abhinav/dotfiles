---
name: retake
description: >-
  Start an interactive code review when the user requests Retake
  or says “let’s do a retake”.
---

Run this command from the checkout under review in a terminal the reviewer
can see and control. Use the current conversation for context and delivery.

```sh
{{retake}} review --from "$CODEX_THREAD_ID" --to "$CODEX_THREAD_ID"
```

As shown, the command reviews uncommitted changes.
To review a specific revision or range, append it to the command.
For example, append `main...-` to include branch changes and uncommitted edits.

Open a new window in the reviewer's existing tmux session by default.
Honor requests for a different terminal or layout.
If several sessions are attached, use `-t` to select the one for this checkout.

```sh
tmux new-window -P -c "$PWD" -e "PATH=$PATH" -- \
  {{retake}} review --from "$CODEX_THREAD_ID" --to "$CODEX_THREAD_ID"
```

For a requested pane split, replace `tmux new-window` with `tmux split-window`.

For Rex, use the following command.
If Rex has no session, replace `rex run` with `rex new retake` and omit `--label Retake`.

```sh
rex run --json --shell=none --env PATH --label Retake -c "$PWD" -- \
  {{retake}} review --from "$CODEX_THREAD_ID" --to "$CODEX_THREAD_ID"
```

If the sandbox blocks launch, retry with the tool's approval mechanism.
Once the review opens, tell the reviewer where to find it.
Explain that `Enter` sends feedback, `Shift+Enter` inserts a newline,
`Q:` marks an informational question, and `S` in a thread or `q` in the diff submits.

End the turn without waiting.
Retake queues any resulting instructions here as a new message.
Implement and verify them when they arrive.
