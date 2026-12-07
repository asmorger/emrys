# Finding: three fast-forwards in one run need a branch for each draft, which the skill does not say

Date: 2026-12-07
Found by: Claude Code (Opus 5.5)
During: skill emrys-fast-forward, briefs root-is-a-folder, branch-prefix and start-a-root
About: skill
Status: open

## What happened
Andrew Morger asked for the drafts of three briefs in one run, by
fast-forward. The skill starts each brief with `emrys brief new` on
main, leaves the draft not committed, and lets `emrys brief advance
--fast-forward` create `plan/<name>` and commit. With three drafts in
one folder, the first advance would commit the files of all three
(`git add -A`). `AGENTS.md` also says to start a new session for each
brief.

Then `emrys brief advance start-a-root --fast-forward` refused:
"Architecture" is yes, but the planning adds no engine or client
record. The check before a fast-forward looks for a record added since
`HEAD` (`brief_advance.gleam` line 384), so a record committed with the
draft is not seen, while the check of acceptance after it looks since
`main...HEAD` (line 446). The planning branches of branch-prefix and
start-a-root also needed main merged into them first: each one added a
block at the end of `specs/test/command/command_line_test.gleam`, and the
merge into main by advance would have stopped on the conflict.

## What you expected
A route for more than one draft at a time, or a sentence that says to
do them one by one.

## What you did then
Created each branch `plan/<name>` from main by hand, wrote the draft
there, and committed it as a draft ("the draft of a fast-forward"),
with the status still "draft". `brief advance` accepts a brief that is
already on its planning branch (`plan_branch` gives `OnPlan`). The
three drafts were written in one session, on the request of Andrew
Morger, and each one read its own context. For the refusal, took the
record out of the index again (`git rm --cached`, one commit), so that
it was new since `HEAD` as the route expects; advance then committed it
with "proposed". Merged main into each later planning branch, and kept
both blocks of stubs.

## Proposed change to the design
The skill emrys-fast-forward says what to do for more than one brief:
one branch `plan/<name>` for each draft, made before the draft. Or
`emrys brief new` creates the planning branch itself. And the check
before a fast-forward looks for a new record since `main...HEAD`, as the
check of acceptance does, so that a record committed on the planning
branch counts.
