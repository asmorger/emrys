# Finding: the branches and the worktrees of a merged change stay, and nothing removes them

Date: 2026-12-16
Found by: Claude Code (Fable 5.2), in a session of this repository, with Andrew Morger
During: after the close of the brief changed-since-the-plan, the last of five briefs of the worktree model
About: command
Status: done

## What happened
`emrys brief advance` creates `plan/<name>` and `impl/<name>` for each
brief, and merges them into main. No command deletes them after the
merge.

```
$ git branch --merged main | grep -c "plan/\|impl/"
48
```

This repository has 48 such branches. Each one is fully merged, and its
brief is closed.

With one folder, the branches are only noise. With worktrees, they are
in the way:

- A worktree of a merged change stays on the disk, on its branch. A
  person or an agent can work in it by mistake.
- git refuses to check out a branch that another worktree holds, so an
  old worktree stops a new one of the same name.
- A person with several worktrees cannot see which ones are work.

## What you expected
After the merge of a change, no branch of that change remains, or one
command removes each of them.

## What you did then
Nothing was removed. Andrew Morger decided a feature of the map for it,
`branch-cleanup` (2026-12-16), and asked for a first brief as a
fast-forward.

## Proposed change to the design
`emrys brief advance` deletes the two branches of a change when it
merges the implementation. A new command deletes the merged branches of
closed briefs that remain. emrys names a worktree that holds such a
branch, with the command of git that removes it, and deletes no folder.

## Why it is done
`emrys brief advance` deletes the two branches of a change after it
merges the implementation, and `emrys branch prune` deletes the merged
branches of closed briefs that remain. The brief merged-branches made
the change (Andrew Morger, 2026-12-16). One run of the new command
deleted the 48 branches of this repository. The folder of a worktree is
not done: emrys names it, and a person removes it (feature record
`branch-cleanup/0001`).
