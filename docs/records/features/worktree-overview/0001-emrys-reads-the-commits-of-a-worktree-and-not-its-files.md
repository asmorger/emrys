# 0001. emrys reads the commits of another worktree, and not its files

Status: accepted
Date: 2026-12-16
Level: feature
Feature: worktree-overview
Superseded by:

## Decision or non-goal
emrys does not read the files of another folder. For a brief that
another worktree holds, it reads the commits of the branch of that
worktree. A change that is not committed there is not shown: a draft
of a brief with no commit, or a status that a person typed and did not
commit.

## Reason
The outcome of the feature in the map says that a person sees each
brief in work. A fast-forward draft has no commit until the word of
the Product Owner, so emrys does not see it from another folder.

Two ways were possible. emrys can read the files of the other folder
by its path. Then a command of one folder depends on files that
another person or agent changes at that moment, and the port of the
core to the files has one root. Or emrys reads the commits of the
branch through git, as it does for a brief on a remote. A commit does
not change, and the same question works for a branch with no folder.

A worktree is shown from the status "proposed", because the advance
makes the planning branch and the first commit in one run. Andrew
Morger agreed to this limit in the review of the brief
work-in-each-folder (2026-12-16), and to this record at its close.

## Consequences
The answer of a command does not change with the typing in another
folder. A draft is seen only in its own folder. A brief that shows
drafts needs a second root in the port of the files.
