# Finding: cold reader silent answers

Date: 2026-12-02
Found by: Claude Code (Opus 5.5)
During: the cold reader of advance
About: guidance
Status: done

## What happened
Of 10 questions from Part 1, the reader of the specifications stated 5,
partly stated 1, was silent on 4, and was wrong on 0. The records did
not change a score. The four silent answers: CONTRACT_COMPARE=yes, two
names, PULL_REQUESTS=yes, and a merge conflict. All four are rows of
Part 1. Unit tests mention CONTRACT_COMPARE, PULL_REQUESTS or the merge
message in brief_close_test and brief_advance_test. They carry no feature
id.

## What you expected
No answer is silent unless a record holds it as a non-goal.

## What you did then
Wrote the result in trial/cold-reader/advance.md. Added no
specification: the Product Owner decides which of the four sentences
they want.

## Proposed change to the design
A row of Part 1 that a person would ask about becomes a sentence, or the
brief says that it is a test only, and the Product Owner sees that list.

## Why it is done
Three changes, the last on the word of Andrew Morger (2026-12-03):
the brief row-endings gives each goal and example row the ending
`(spec: <name>)` or `(test: <name>)`, and `brief close` checks it; the
brief feature-full-page (engine record 0014) shows the tests of a
feature with `emrys feature specs <feature> --all`; and step 6 of the
Close skill lists each goal and row that ended with a test, for the
Product Owner, who also sees the page with --all before "shipped".
