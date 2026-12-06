# 0010. The core gives git its words, through one function

Status: accepted
Date: 2026-12-02
Level: engine
Superseded by:

## Decision or non-goal
`Files` gets two functions. `git` starts git with these words, from the
root and with no shell. It gives what git printed, or the text of git
when git ends with a fault. `remove` deletes one file that git does not
have. The core decides the words, and the edge starts the program. Only
two commands of emrys change git: `brief close` stages the deletion of a
brief, and `brief advance` makes a branch, a commit and a local merge.
emrys does not push, and does not change the history that exists: no
force, no reset, no rebase.

## Reason
`advance` writes to git, and emrys did not write to it before. With one
function, the rules of the order (which branch, which commit, when to
stop) are in the core, and a test gives the answers of git with no
repository. Alternatives: one function for each action (the core cannot
see the fault of a step, and each step is a change of `Files`); keep
`run` of engine record 0009 for git (it gives no text of a fault, and
git is not an adapter that the settings name); leave `advance` to the
script (it needs bash, so not on Windows). Checked on 2026-12-02:
shellout with no option gives the output and the error stream of a
program together, on JavaScript, so the core must not read a list of
paths from a command that can print a warning.

## Consequences
`changed` and `on_main` stay as they are. The tests of the order are
core tests, and a few tests run git. A command that reads a list from git
must ignore a line that is not a path. A person reads the text of git in
a fault of `advance`.
