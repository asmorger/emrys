# Finding: an ending cannot name a sentence with parentheses

Date: 2026-12-03
Found by: Claude Code (Opus 5.5)
During: brief row-endings, Close skill
About: command
Status: done

## What happened
The three specifications of row-endings name endings in their sentences,
for example "…when its goal ends with (expires), one row ends with
(spec: <a specification that exists>)…". The Close skill asks for the
full sentence in the ending. `stet brief close` takes the last "( ... )"
of a line as its ending, so `(spec: <that sentence>)` has a ")" inside
it, and every goal, row and decision that named one of these
specifications had "no ending". A test run on a scratch copy showed 9
faults.

## What you expected
That a line can end with the name of any specification, as the skill
says.

## What you did then
Goals and rows now read the "( ... )" that closes at the end of the line,
with the parentheses inside in pairs (unit tests in
`specs/test/unit/brief_close_endings_test.gleam`). Non-goals and
decisions keep the rule of `tools/flow`, because the recorded cases
`nested-parentheses` and `two-parentheses` compare it with the script.
So a decision still cannot name such a specification: decision 1 of the
brief expired, though the specification states it.

## Proposed change to the design
Read the paired "( ... )" for non-goals and decisions too, when the
recorded cases no longer compare `brief close` with `tools/flow`
(the port is done). Until then, a decision or a non-goal that a
specification with parentheses states ends with (expires), and the
Close skill says so.

## Why it is done
A non-goal, an open question and a decision read the paired "( ... )"
at the end, as goals and rows do (feature record `docs/records/features/advance/0003-an-ending-is-the-pair-at-the-end.md`).
The recorded case nested-parentheses is removed. On the word of Andrew
Morger, 2026-12-03.
