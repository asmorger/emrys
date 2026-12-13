# Finding: the agent retried its edits after two stacked questions were answered out of order

Date: 2026-12-12
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: the onsite of a team, 2026-12-09 and 2026-12-10, where emrys was set up on four repositories of the team. Noted offline, written here on 2026-12-11
About: other
Status: open

## What happened
In the harness Codex, during a skill, the agent asked two questions as
two stacked prompts. The person answered the second question before the
first. The agent then had to try its edits of a file several times
before one worked. No output was kept, and this was not reproduced.

## What you expected
Each answer goes to its question, and each edit is made once.

## What you did then
Nothing.

## Proposed change to the design
None. This is an observation, and it can be specific to the harness.
If it happens again, keep the name and version of the harness and the
output. Then check whether a skill asks two questions at the same time.
Each skill stops at one question, and a skill that asks two breaks its
own rule.
