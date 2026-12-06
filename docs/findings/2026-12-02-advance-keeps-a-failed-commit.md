# Finding: "flow brief advance" keeps the new status when the commit fails

Date: 2026-12-02
Found by: agent (Claude Code, Opus 5.5)
During: brief brief-advance, Brief skill
About: command
Status: done

## What happened
In a scratch repository with a pre-commit hook that fails, the command
said "The commit failed." The brief had the status "proposed", and no
commit names the person. The next run would set "accepted".

## What you expected
A decision that is not committed is not kept.

## What you did then
stet puts the status back and shows what git said. The script was not
changed.

## Proposed change to the design
In `cmd_brief_advance`, put the status back when the commit fails, as it
does when a check fails.

## Why it is done
stet puts the status back when the commit fails. The process runs on stet (Andrew Morger, 2026-12-02).
