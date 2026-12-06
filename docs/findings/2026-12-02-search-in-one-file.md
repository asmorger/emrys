# Finding: "flow spec search" gives no file name when there is one specification file

Date: 2026-12-02
Found by: agent (Claude Code, Opus 5.5)
During: brief spec-search, Implement skill
About: command
Status: done

## What happened
With one specification file, the lines have the form `2:an apple`. With
two or more, they have the form `file:2:an apple`. grep names the file
only when it gets several.

## What you expected
file:line:text, as the comment of the script says.

## What you did then
stet always gives the file. The row is in Part 1 of the brief, and the
script was not changed.

## Proposed change to the design
Add `-H` to the grep in `cmd_spec_search` in the kit.

## Why it is done
stet always gives the file. The process runs on stet (Andrew Morger, 2026-12-02).
