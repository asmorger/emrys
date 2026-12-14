# 0042. A former name of a command is a row of the table, and it refuses with the new name

Status: accepted
Date: 2026-12-13
Level: engine
Superseded by:

## Decision or non-goal
The table of the commands (engine record 0018) also holds the former
names: for each one, its words and the form that replaced it. The words
of a former name refuse with exit code 2, and the refusal names the new
form. A former name is not in the list of `emrys help`, in the help of a
group, or in the OpenCLI document, and it is never the nearest command.
The labels of the architecture model change to the new forms in the
same change. This record adds to engine records 0017 and 0018.

## Reason
The brief one-meaning-for-each-command-name, Andrew Morger, 2026-12-13:
an old name must "refuse and name the new one". Ten forms change at one
time, and people and agents have the old ones in their hands, in the
skills that they installed, and in their own files. The refusal of an
unknown word names the nearest command by its letters: `emrys install`
is not near `emrys skills install`, so it would name nothing, or a wrong
command. Rejected:
- An old name that still works: two names for one command is the fault
  that the brief corrects, and an agent never learns the new one.
- A separate list of old names in the edge: a second home for the forms,
  against record 0018.
- No row, and a note in the release: an agent in a terminal does not
  read a release note before it types a command.
The gate of the model compares each label with `emrys help` (record
0017), so a label with a former name fails the gate: the model follows
the names, and its structure does not change.

## Consequences
A later rename is one more row, and the refusal follows. A former name
stays a reserved word: a new command cannot take it while its row
exists. `install` at the top level is reserved in this way. A person
removes a row in a later change, when no installed skill names it. The
table has two kinds of rows, and each function that reads all commands
must choose which kind it reads.
