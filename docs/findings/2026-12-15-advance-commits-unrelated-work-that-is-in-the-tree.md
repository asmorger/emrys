# Finding: emrys brief advance commits unrelated work that is in the tree

Date: 2026-12-15
Found by: Claude Code, in the session of the repository arete_cipher_cli, on the request of Andrew Morger. Written here by Claude Code (Fable 5.2)
During: the plan to adopt emrys in arete_cipher_cli. Tests of emrys 0.9.0 in scratch git repositories, 2026-12-15
About: command
Status: done

## What happened
The root held an untracked file that was not a part of the brief:
`20-applications/unrelated.txt`. Then, from the status draft:

```
$ emrys brief advance try --by "<person>"
```

The commit "Brief try: proposed" holds the brief and
`unrelated.txt`. The output says only "2 file(s)".

This is what the code says: `commit_all` in
`app/src/emrys/git.gleam` runs `git add -A -- .` (line 73, read on
2026-12-15). It is not the same as the finding
`2026-12-07-advance-commits-outside-the-root`: here the file is in the
root. The test was not run again in this repository.

## What you expected
The commit of a decision holds only the files of that step of the
brief. Or the command names each other file before it commits.

With more than one agent in one tree, the commit of a decision of one
brief can hold the work of another agent.

## What you did then
Nothing in the code. The finding is recorded only.

## Proposed change to the design
Not decided. Suggested by the reporter: `advance` refuses when the
tree holds a file that is not a part of the step of the brief. As a
minimum, it prints the name of each such file.

## Why it is done
Andrew Morger closed this finding on 2026-12-16. One part of it is
done: the commit of a decision leaves out the brief of another change,
and the answer names that brief. The brief another-brief-stays-out made
the change (Andrew Morger, 2026-12-16).

Two parts are not done. A file of another change that is not a brief
still enters the commit: emrys cannot know whose file a note or a test
is. The names of the other files of a commit are not printed: the
answer gives their number, as before. The command does not refuse.
