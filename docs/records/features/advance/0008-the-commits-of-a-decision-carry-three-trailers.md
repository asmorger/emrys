# 0008. The commits of a decision carry three trailers, and the subject stays prose

Status: accepted
Date: 2026-12-14
Level: feature
Feature: advance
Superseded by:

## Decision or non-goal
Each commit and each merge that `emrys brief advance` makes ends with
three trailers: `Emrys-Event`, `Emrys-Decided-By` and `Emrys-Format`. A
program reads the trailers, and a person reads the subject. The words of
an event are a closed list: a status of the kind, `planning-merged` and
`implementation-merged`, with the word `fast-forward` after it in a
fast-forward. `Emrys-Decided-By` holds the text of `--by`, whole, and no
role. The format is `1`.

A reader of format 1 keeps four rules, so that emrys can add to the
format and not change it:
- It ignores a word after the event that it does not know. The words
  after the event are a set, with no order.
- It skips a commit whose event it does not know.
- It ignores a key that starts with `Emrys-` and that it does not know.
- It does not read a commit with more than one line `Emrys-Event` as a
  decision.

The instant of a decision is the author date of its commit. When the
same decision is in two commits, a reader takes the earliest.

## Reason
Brief decision-trailers, Andrew Morger, 2026-12-14. A tool that measures
the flow of decisions asked for a contract. The subject is not one: the
close has three wordings in the history of emrys, and the person has four
("decided by", "specified by", "approved by", "on the word of"). A trailer
is the same object as the commit, so the two cannot disagree, and a reader
needs no emrys. Rejected: the subject as the contract (it changes when
its words get better); nine trailers, one for each field (Andrew Morger:
"that many feels like too much"); a command that prints the events (each
reader then needs emrys and Node in each repository, and it does not work
on a mirror); a trailer for the status before (it follows from the event,
because a status only moves forward); a trailer for a tracker link.

Brief trailers-without-a-role, Andrew Morger, 2026-12-14: "drop the
role". The first form was `<person> (<role>)`. A review by the first
reader, before a publish, showed that the role follows from the event,
that emrys does not check it, and that a reader takes it for a checked
fact. The rule "the last group in parentheses is the role" could not
leave format 1 later, because a name can end with a group of its own. The
author date stays when a commit is rebased or picked, and the date of the
committer does not. The rules for a reader are part of the format: an
addition is safe only when each reader already ignores what it does not
know.

## Consequences
A reader finds each decision with `git log --format=%(trailers:only)`, on
a clone or a mirror. The reader of git takes only the last paragraph of a
message: a hook that adds a paragraph after the trailers hides them from
it, and emrys does not check that. The commits before this change have
no trailers, and no command reads the old subjects for them: a later
brief can add one. The commit that closes a brief has no trailer, because
a person makes it: the event `implementation-merged` marks the end. With
`PULL_REQUESTS=yes` a person merges, so that merge has no trailer, and a
team that squashes its pull requests loses the trailers of the planning:
such a team merges the planning with a merge commit to keep them.
Records, findings, horizons and cycle reports have no trailer. There is
no trailer `Emrys-Role`: a later brief can add it, as a new key, when
emrys can check a role. The owner of an area is only in the subject
(feature record advance/0007). A brief of no feature has the path
`none/<name>`, and `emrys map check` refuses a feature with the id
"none". The trailers are a public format in the history: a change of a
word is a change of the format. No published version wrote the role. Five
commits of the private repository carry it, from 2026-12-14: the merge of
decision-trailers, and the three statuses and the merge of the planning
of trailers-without-a-role.
