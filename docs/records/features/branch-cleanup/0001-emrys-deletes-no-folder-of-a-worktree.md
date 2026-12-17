# 0001. emrys deletes no folder of a worktree

Status: accepted
Date: 2026-12-16
Level: feature
Feature: branch-cleanup
Superseded by:

## Decision or non-goal
emrys does not delete or change a folder of a worktree. When a worktree
holds a branch of a merged change, the branch stays. emrys names the
folder and the command of git that removes it, and a person runs that
command.

## Reason
The outcome of the feature in the map says that no worktree of a merged
change remains. A branch that main has in full is safe to delete: its
commits stay in main, and the line of the deletion gives its commit. A
folder is not the same. It can hold files that are not committed, and
files that git ignores, such as a build or a secret. emrys cannot know
that a person does not need them. A harness can also own the folder,
and remove it itself.

Andrew Morger agreed to this limit in the review of the brief
merged-branches (2026-12-16), and to this record at its close.

## Consequences
A deletion by emrys loses no work. A person has one more step for each
worktree: the command of git, then `emrys branch prune`. A brief that
removes a folder needs a rule for files that are not committed.
