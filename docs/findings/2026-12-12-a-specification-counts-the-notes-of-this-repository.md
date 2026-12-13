# Finding: a specification counts the discovery notes of this repository, so each new note fails the gate

Date: 2026-12-12
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: the discovery note `patterns-of-the-onsite-findings`, on main, after the intake of the findings of the onsite
About: test tool
Status: done

## What happened
A specification of the command line ran `emrys check` in this
repository, and expected exactly the line "ok    checked 4 discovery
notes" (`specs/test/command/command_line_test.gleam`). Its sentence:
"emrys check, in this repository: says \"ok    checked 4 discovery
notes\" for the four notes of docs/discovery, which have no table
\"Candidates\"". The brief `intake-funnel` wrote it on 2026-12-09.

Two times on 2026-12-11 a new note made `tools/precommit` fail at step
7: first an untracked note of Andrew Morger, then the note
`patterns-of-the-onsite-findings`.

```
Expected: #(["ok    checked 4 discovery notes"], 0)
Actual:   #(["ok    checked 5 discovery notes"], 0)
```

## What you expected
A new discovery note is a normal change of this repository, and the gate
passes with it. A specification of the content of this repository does
not fix a number that changes with the work.

## What you did then
On the word of Andrew Morger, 2026-12-11, changed the specification to
count the notes of `docs/discovery` itself. The new sentence: "emrys
check, in this repository: says \"ok    checked <n> discovery notes\",
with n the number of notes in docs/discovery, and exit code 0". It still
fails when a note of the repository has a fault.

## Proposed change to the design
None beyond the change above. When a specification runs a command in
this repository, it compares with what the repository holds, and not
with a number of the day.
