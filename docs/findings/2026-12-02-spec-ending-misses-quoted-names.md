# Finding: the ending (spec: <name>) does not find a name with quotes

Date: 2026-12-02
Found by: agent (Claude Code, Opus 5.5)
During: brief check-map, Close skill
About: command
Status: done

## What happened
`flow brief close` searches the specification files for the name as
text. In a Gleam file, a quote in a name is written \". So a name with
"now" in it is not found.

## What you expected
The exact name of a specification is found.

## What you did then
Read the specification, and wrote the part of the name before the quote.

## Proposed change to the design
In stet, the names come from the report of the run.

## Why it is done
stet finds a name with a quote in a Gleam file. The names still come from the text of the files, and not from the report of the run. The process runs on stet (Andrew Morger, 2026-12-02).
