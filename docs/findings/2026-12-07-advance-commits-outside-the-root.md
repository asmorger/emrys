# Finding: emrys brief advance commits files outside the root, when the root is a folder of a larger repository

Date: 2026-12-07
Found by: Claude Code (Opus 5.5)
During: a question of Andrew Morger: a folder `samples/` with example projects, each one with its own map and settings
About: command
Status: open

## What happened
The root of emrys is the nearest folder, from the current one upward,
that holds `docs/feature-map.yml` (feature record check/0003). It does
not have to be the top folder of the git repository. git runs at the
root, but three of its actions in `app/src/emrys/git.gleam` act on the
whole repository:

- `commit_all` runs `git add -A` with no path, which stages each change
  of the repository, also outside the root.
- `is_clean` runs `git status --porcelain` with no path, so a change
  outside the root stops a step that needs a clean tree.
- The branches `plan/<name>` and `impl/<name>`, and the branch `main`,
  are names of the whole repository. Two roots in one repository with
  a brief of the same name share one branch, and a local merge goes
  into the one `main`.

Reproduced in a scratch repository: a file `outer.txt` at the top, and
a root in `samples/demo` with a copy of the map, the settings and the
templates. With `outer.txt` changed, in `samples/demo`:

```
$ emrys brief advance try-it --by "Tester"
...
$ git log --stat --oneline -1
6fcd451 Brief try-it: proposed (decided by Tester, owner Andrew Morger)
 outer.txt                          | 2 +-
 samples/demo/docs/briefs/try-it.md | 7 ++++++-
```

The commit of the decision holds a change outside the root, and the
branch `plan/try-it` is a branch of the whole repository.

## What you expected
That emrys, which finds its root in a folder below the top of the
repository, also keeps its commits and its checks of a clean tree in
that folder, and keeps the branches of each root apart.

## What you did then
Nothing in the code. Andrew Morger asked for briefs: one for the git
actions in the root, one for a prefix of the branch names in the
settings, and one for a command that starts a new root (`emrys init`).

## Proposed change to the design
The git actions of emrys name the root as their path (`-- .`), and a
setting gives a prefix of the names of the branches, so that more than
one root can live in one repository. The briefs carry the change.
