# Finding: "flow brief status" changes each line that starts with "Status:", also in the text

Date: 2026-12-02
Found by: agent (Claude Code, Opus 5.5)
During: brief brief-status, Brief skill
About: command
Status: done

## What happened
A brief with a line "Status: in text" below its Part 1 got "Status:
proposed" in that line too. For a brief with the status "specified", the
command says that the next status is "".

## What you expected
Only the status of the brief changes.

## What you did then
stet changes the first line only, and says that "specified" is the last
status. The script was not changed.

## Proposed change to the design
Replace only the first match in `cmd_brief_status`, and name the last
status.

## Why it is done
stet changes the first line only, and names the last status. The process runs on stet (Andrew Morger, 2026-12-02).
