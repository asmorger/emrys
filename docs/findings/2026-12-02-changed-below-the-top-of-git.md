# Finding: "flow check --changed" makes a fault a warning below the top of a git repository

Date: 2026-12-02
Found by: agent (Claude Code, Opus 5.5)
During: brief check-all, Plan skill
About: command
Status: done

## What happened
With the process in a folder of a git repository, a changed record with
faults gave warnings and exit code 0. `git diff --name-only` gives paths
from the top of the repository, and the script compares them with paths
from its own root.

## What you expected
A fault of a changed file stops the check.

## What you did then
stet uses `--relative`. The script was not changed: here the two roots
are the same folder.

The same fault is in `flow brief next`, found in the brief brief-next: it
says to open the planning pull request for a brief that is on main,
because `git cat-file -e main:<path>` reads the path from the top.
`flow brief advance` was not checked for it.

## Proposed change to the design
Add `--relative` to `changed_files` in the kit, and use `main:./<path>`
in `cmd_brief_next`.

## Why it is done
stet uses paths from its own root, in `check --changed`, `brief next`, `brief close` and `brief advance`. The process runs on stet (Andrew Morger, 2026-12-02).
