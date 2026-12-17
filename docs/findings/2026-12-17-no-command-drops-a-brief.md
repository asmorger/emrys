# Finding: no command drops a brief, and its issue stays open

Date: 2026-12-17
Found by: Claude Code (Fable 5.2), in a session of this repository, with Andrew Morger
During: a review of the features of the map, before emrys starts in a repository at work
About: command
Status: done

## What happened
A Product Owner can decide that a change does not continue, after the
brief has a status. No command types that decision.

- The one text about it is in `app/src/emrys/brief_status.gleam`, in the
  answer to a status that is not valid: "To drop a brief, delete the
  file and give the reason in the commit message." No skill and no guide
  page says it (a search for "drop" and "abandon" in `.agents/skills`
  and `site/guide`).
- `app/src/emrys/gh.gleam` creates an issue and sets its first status.
  Nothing closes the issue of a brief that was dropped, and no line
  names it.
- The trailers of a decision have no event for it (`trailers.gleam`). A
  program that reads them sees a brief that was proposed and never
  ended.
- `emrys branch prune` deletes a branch that main has in full. The
  planning branch of a dropped brief is not one of them.

## What you expected
The decision "no" has the same bookkeeping as the decision "yes": a
commit that names the person, and the next step.

## What you did then
Nothing in the code.

## Proposed change to the design
A command `emrys brief drop <name>`, with the person and the reason. It
deletes the brief in a commit with the trailers, and names the issue to
close. Andrew Morger asked for a brief on 2026-12-17.

## Why it is done
`emrys brief drop` deletes a brief in its planning, with the person, the
reason and the event "dropped", and names the ticket to close. The brief
drop-a-brief made the change (Andrew Morger, 2026-12-17; feature record
`advance/0010`). A brief whose planning is merged is not done: the
command refuses, and names the work by hand.
