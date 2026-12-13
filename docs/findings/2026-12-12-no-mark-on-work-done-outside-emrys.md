# Finding: work done outside emrys has no mark, and nothing shows that drift

Date: 2026-12-12
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: the onsite of a team, 2026-12-09 and 2026-12-10, where emrys was set up on four repositories of the team. Noted offline, written here on 2026-12-11
About: rule
Status: open

## What happened
A question of the team: a developer adds a feature without the brief
and the specifications. How does the team see that drift? The commits
of `emrys brief advance` say "on the word of <person>", and the merges
say "approved by <person>". A commit made without emrys has no mark.
Nothing compares a change of the code with a change of the
specifications.

## What you expected
The team can see which changes went through emrys and which did not.

## What you did then
Nothing in the code.

## Proposed change to the design
Options for a record:

1. A git trailer on each commit of emrys work, for example
   `Brief: <name>`. A report lists the commits on the main branch with
   no trailer. The cycle report can show them as "changes with no
   brief".
2. A check that finds a change of the code with no change of a
   specification of the same feature. This needs a link from a feature
   to its code, which emrys does not have (see
   `docs/discovery/scale-to-a-large-codebase.md`, item 2).

See also the finding `part-2-found-the-feature-built-after-part-1`:
work done outside emrys is how a feature exists with no specification.
