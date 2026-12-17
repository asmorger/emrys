# 0011. A decision stops when emrys cannot read what it needs

Status: accepted
Date: 2026-12-17
Level: feature
Feature: advance
Superseded by:

## Decision or non-goal
`emrys brief advance`, `brief close` and `brief drop` do not use a default
in place of a setting that has a fault. They also do not use 0 or an empty
list in place of an answer that git did not give: the commits of main that
are missing, the files that differ from main, and the new records.

Three non-goals. A command that only prints does not stop for a wrong
setting. emrys does not correct the settings file. Other questions to git
keep their defaults, such as the number of files in a commit.

## Reason
Brief stop-when-emrys-cannot-read, Andrew Morger, 2026-12-17, after a
review of the domain. With `pull_requests = "true"`, an approval merged
into main. With a tag named main, git printed a warning before the number,
and emrys merged with no gate.

A setting that only a later emrys knows is a fault too. emrys cannot tell
it from a typing error, and a typing error can merge into main.

A printed line changes nothing, so its command can continue. `emrys map
queue` continues too: it writes only the map, and no setting decides what
it writes. A default for a question to git is safe only when the answer
decides nothing.

emrys asks git before it commits the last status of a planning. A stop
after that commit would leave half of a decision.

## Consequences
A team adds a new setting only when each person has an emrys that knows
it. A new question to git that a decision needs gives an error, and not a
default. Git is asked the same questions two times at a landing.

After main is merged into the branch, git can still fail. Main does not
change then, but the branch keeps that merge.
