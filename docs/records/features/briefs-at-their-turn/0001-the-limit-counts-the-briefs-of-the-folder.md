# 0001. The limit counts the briefs of the folder, and not of the branches

Status: accepted
Date: 2026-12-16
Level: feature
Feature: briefs-at-their-turn
Superseded by:

## Decision or non-goal
The limit of the briefs counts the files of the folder of the briefs,
as the folder has them now. emrys does not count a brief that is only
on another branch, or in another worktree.

## Reason
The check reads files, and asks git nothing about other branches. A
count of each branch would be slow, and would include branches that
nobody works on.

The count of the folder is sufficient, because a brief gets a status
only through a landing. A planning joins with main before it lands,
and the checks run on the joined files. So two plannings can each pass
on their own branch, and the second one stops at its landing.

A draft with no commit, in another folder, is not seen. It is not a
part of the backlog yet: it has no status, and no person decided it.
Andrew Morger agreed to this non-goal in the review of the brief
limit-of-briefs, and to this record at its close (2026-12-16).

## Consequences
A team can be above the limit for a short time, between two plannings
that start on the same day. The second landing reports it. A team that
plans in many worktrees sees the limit at the landing, and not when a
draft is written.
