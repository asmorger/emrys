# Finding: emrys brief advance cannot merge from a git worktree

Date: 2026-12-15
Found by: Claude Code, in the session of the repository arete_cipher_cli, on the request of Andrew Morger. Written here by Claude Code (Fable 5.2)
During: the plan to adopt emrys in arete_cipher_cli. Tests of emrys 0.9.0 in scratch git repositories, 2026-12-15
About: command
Status: done

## What happened
The branch main was checked out in the first worktree. A second
worktree was made for the planning:

```
$ git worktree add -b plan/try ../wt main
```

In `../wt`, a correct brief and one pending stub were written. Then:

```
$ emrys brief advance try --by "<person>" --fast-forward
```

The command made the three commits of the statuses, and then stopped
with exit code 1:

```
The merge of plan/try into main failed. Resolve it by hand, then run this command again.
fatal: 'main' is already used by worktree at ...
```

The branch main did not change. Only the merge of the planning was
tested, and not the merge of the implementation. The test was not run
again in this repository.

## What you expected
The merge works. Or the command refuses before it makes a commit.

This stops a team where each agent has its own worktree, and where
more than one agent works at the same time.

## What you did then
Nothing in the code. The finding is recorded only.

## Proposed change to the design
Not decided. Two possible changes:

- Before the first commit, `advance` finds that main is checked out in
  another worktree, and refuses with a line that says so.
- `advance` makes the merge in the worktree that holds main.

## More evidence, 2026-12-15
Written by Claude Code (Fable 5.2), in a session of this repository,
with Andrew Morger. The test was run again here, with the source build
of main at the commit 4cbb31b, in a scratch repository with two
worktrees.

- The failure is the same: the status "specified" is committed on
  `plan/try`, and then "fatal: 'main' is already used by worktree at
  ...", with exit code 1.
- The same command, run again, fails the same way each time. The brief
  cannot land from that worktree.
- After the failure, `emrys brief next try` says "Open the planning
  pull request for this branch." The repository has no setting for
  pull requests, so that line is wrong there.
- The merge works by hand in the worktree that holds main:
  `git -C <that worktree> merge --no-ff plan/try`. After it, the same
  `emrys brief advance` in the second worktree creates `impl/try`, with
  exit code 0.
- A draft in a worktree on a branch with another name, `agent/one`,
  cannot start: "The planning of this brief belongs on the branch
  plan/one. You are on "agent/one"." From main, the command makes the
  branch. A harness that makes a worktree for each agent gives the
  branch a name of its own.

The merge of the implementation from a worktree was not tested.

On 2026-12-15 Andrew Morger took the request to the map. The merge is
a change of the feature `advance`, and the branch name is the feature
`worktree-branches`.

## Why it is done
When another worktree holds main, the advance makes the merge in that
worktree, for the planning and for the implementation, and names it.
The next step names a pull request only in a repository with pull
requests. The brief worktree-merge made the change (Andrew Morger,
2026-12-15). Both merges were run with real git in two worktrees. The
branch with another name is not done: it is the feature
`worktree-branches` of the map.
