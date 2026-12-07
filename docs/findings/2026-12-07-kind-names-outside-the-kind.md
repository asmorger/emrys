# Finding: modules outside the kind find the order of the statuses again

Date: 2026-12-07
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: a review of the domain model of the core, no brief
About: rule
Status: done

## What happened
Engine record 0006 says that no code outside the module of the kind
names a status. Five places build a kind with no features and no
settings, `feature_work.kind([], "")`, only to read the names of its
statuses: `brief_advance.gleam` (two times), `brief_close.gleam`,
`brief_next.gleam` and `commands.gleam`. `brief_advance` then finds the
next and the last status with `list.drop_while`, apart from `kind.move`,
which finds them too. `brief_status.of_text` takes the new status as any
text.

## What you expected
One place that knows the order of the statuses: the kind. A writer of
a status takes only a move that the kind allowed.

## What you did then
Step 3 of the branch `refactor/domain-model`: engine record
0028. The five kinds are now `feature_work.shape()`, and the order is
asked of `kind`.

## Proposed change to the design
The kind gives an opaque status and an opaque move. The modules that
write a status take a move, and ask the kind for the next and the last
status.
