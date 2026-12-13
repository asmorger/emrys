# Finding: the statuses of a brief have no numbers, and a name is harder to say

Date: 2026-12-12
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: the onsite of a team, 2026-12-09 and 2026-12-10, where emrys was set up on four repositories of the team. Noted offline, written here on 2026-12-11
About: guidance
Status: open

## What happened
At the onsite, the team found it hard to say where a brief was by the
name of its status. "Step 3" is easier to say and to remember than
"specified".

## What you expected
Each status of a brief has a number that people can say. Andrew Morger,
2026-12-11: the numbers follow the statuses of a brief, not the steps of
the skills.

## What you did then
Nothing in the code.

## Proposed change to the design
- Number the statuses in order: 1 draft, 2 proposed, 3 accepted,
  4 specified. To decide: whether "closed" is 5.
- emrys prints the number beside the name, for example "3 accepted":
  in `emrys brief next`, in the output of `emrys brief advance`, in
  `emrys map render`, in the cycle report, in the skills and on the
  site.
- The file of a brief keeps the name only. The number comes from the
  order of the statuses, so a new status changes no file.
