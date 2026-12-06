# 0002. An open question needs an ending at the close, and tools/flow does not ask for one

Status: accepted
Date: 2026-12-03
Level: feature
Feature: advance
Superseded by:

## Decision or non-goal
`emrys brief close` gives each open question of a brief an ending, as it
does for a non-goal and a decision: a spec, a record, or `(expires)`. A
brief with an open question that has no ending stays. `tools/flow brief
close` does not read the open questions: this is a difference from the
script, and it adds to the rows of record 0001.

## Reason
Finding an-open-question-outlives-its-brief, corrected on the word of
Andrew Morger, 2026-12-03. The brief help-for-agents closed with the
question "Does the document say that it follows a draft?" unanswered.
The Product Owner answered it after the merge, and the answer changed
the behavior of usage with no brief. An ending makes the agent ask the
Product Owner before the close, while the brief and its branch are still
open. Rejected: a new ending `(answered: ...)`, proposed in the finding;
the answer is written in the line, and the three endings that exist say
where it lives.

## Consequences
The Close skill asks the Product Owner each open question before the
close. An answer that needs new behavior is a new brief, and the line
expires. A recorded case of `brief close` with an open question would
differ from its snapshot of the script; no case has one today.
