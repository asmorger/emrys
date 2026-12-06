# Finding: "flow record new" counts the files for the number, and can overwrite a record

Date: 2026-12-02
Found by: agent (Claude Code, Opus 5.5)
During: brief record-new, Brief skill
About: command
Status: done

## What happened
With 0001-a.md and 0003-four.md, `flow record new engine four` gave the
number 0003 and replaced the text of 0003-four.md with the template. It
said "ok". With a different slug, two records have the same number.

## What you expected
A number that is not in use, and no change to a record that exists.

## What you did then
stet takes the highest number and one. The script was not changed.

## Proposed change to the design
In `cmd_record_new`, take the highest number and one, and stop when the
file exists.

## Why it is done
stet takes the highest number and one. The process runs on stet (Andrew Morger, 2026-12-02).
