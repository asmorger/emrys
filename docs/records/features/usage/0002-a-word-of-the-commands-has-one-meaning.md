# 0002. A word of the commands has one meaning, and a group is a noun with a verb after it

Status: accepted
Date: 2026-12-13
Level: feature
Feature: usage
Superseded by:

## Decision or non-goal
A word of the commands has one meaning in each group: a verb that only
prints in one group does not write in another, `check` reads files, `new`
gives a template to fill, and `install` installs tools. A group is a
noun, and the word after it is a verb. Two exceptions are decided: the
word after `report` is the kind of the report, `cycle` or `tests`, and
the group `feature` keeps one command, `feature verify`.

## Reason
The brief one-meaning-for-each-command-name, Andrew Morger, 2026-12-13,
"to establish a clear and ubiquitous language", from the finding
`2026-12-13-command-names-reuse-words-for-two-meanings`: the commands
were written in bursts, and a person or an agent who learned a word in
one group guessed wrong in the next. `pending` printed for a feature and
wrote for a brief, and `brief status` read like a question and changed a
file. Rejected:
- `report new <kind>`: `new` gives a template that a person fills, and a
  report is complete when emrys writes it.
- `spec verify <feature>` in place of `feature verify`: it is too near
  `spec check`, and it judges a feature against the map, not a file.
- The words of the domain in the same change, `accepted`, `horizon` and
  the names of the steps: they change the statuses in files that exist.
  The finding keeps them as open proposals.

## Consequences
A new command takes the verb that the other groups use for the same
act, or a new word: `list` prints, `new` creates from a template,
`check` reads files. A later kind of report is one more word after
`report`. A name that changes leaves a former name behind it (engine
record 0042). The words "slug" and "level" stay in the code of the core,
as names of values and not as words that a person reads.
