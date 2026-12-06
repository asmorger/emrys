# Finding: the repository carried the trial and the kit into the product

Date: 2026-12-03
Found by: Andrew Morger; written by Claude Code (Opus 5.5)
During: preparing the repository to be made public, outside an increment
About: rule
Status: done

## What happened
Before the repository is made public, the prompt logs, the trial
material (design log, measures, cold readers, readiness list, the README
of the trial), the prompt-log and cold-reader templates, and `tools/flow`
were still in the tree, and `AGENTS.md`, the skills, `emrys finding new`
and the settings named them. This is a change that crosses all features
with no new intent, so it follows the route in `AGENTS.md`: the
architect, on the explicit word of the Product Owner, on its own branch.

## What you expected
A product repository with the process, the code, the specifications,
the records and the findings, and no material of the experiment.

## What you did then
On the word of Andrew Morger (2026-12-03), through AskUserQuestion: keep
`trial/findings` only; remove `tools/flow` and record the cases again
from emrys (engine record 0021, proposed); publish later as one squashed
commit in a new repository, so that the history with the prompt logs
stays private; licence MIT.

The specification sentences and expected texts that changed:
- `emrys finding new` no longer prints "If you change a file of the
  kit, add a line to trial/design-log.md." The sentences stay; the
  expected text of "emrys finding new: ..." (command line), of "the
  finding should be created" (core, finding new) and of 9 recorded cases
  changed.
- `emrys brief close` with `CONTRACT_COMPARE=yes` says to compare the
  table by hand instead of "Use "flow brief close"" (a unit test).
- 71 recorded cases: "flow <command>" became "emrys <command>", and the
  title of a new brief and the load of a draft are as emrys writes them.
- The tests of the cases are named "answers as recorded: <case>"
  instead of "answers as the script: <case>".

## Proposed change to the design
None beyond this change. The rule "Record the prompts" and the design
log end here: the version history and the findings keep the reasons.

## Why it is done
Andrew Morger approved the change and accepted engine record 0021 on
2026-12-03. The branch `foundation/prepare-public` merged into main.
