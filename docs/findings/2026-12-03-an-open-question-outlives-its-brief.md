# Finding: an open question outlives its brief

Date: 2026-12-03
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: after brief help-for-agents, the answer to its open question
About: skill
Status: done

## What happened
The brief help-for-agents closed with one open question: "The OpenCLI
draft is version 0.1. Does the document say that it follows a draft?"
`emrys brief close` deleted the brief: it gives an ending to goals,
non-goals, example rows and decisions, and not to open questions. After
the merge, the Product Owner answered it: "yes, mark the document as a
draft". The answer changed what `emrys help --json` prints, a behavior
of the feature usage, with no brief: a new specification and a commit
on the branch `fix/opencli-document-says-draft`.

## What you expected
The Brief skill says that an open question "can wait and does not change
the approach". Nothing says when it must be answered, and the close does
not ask.

## What you did then
Wrote the change with one specification, and this finding.

## Proposed change to the design
`emrys brief close` refuses a brief with an open question that has no
ending, as for a non-goal: `(answered: <the answer, by whom>)`, which
becomes a spec or a record like any line, or `(expires)`. The Close
skill asks the Product Owner the open questions before the close.

## Why it is done
`emrys brief close` refuses an open question with no ending, and the
Close skill asks the Product Owner each open question before the close
(feature record `docs/records/features/advance/0002-an-open-question-needs-an-ending.md`).
The ending is one of the three that exist, not a new `(answered: ...)`.
On the word of Andrew Morger, 2026-12-03.
