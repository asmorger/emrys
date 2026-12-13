# 0001. The limit of a sentence is a constant of ASD-STE100, not a setting

Status: accepted
Date: 2026-12-12
Level: feature
Feature: plain-skills
Superseded by:

## Decision or non-goal
The limit of a sentence in Part 1 of a brief is 25 words. It is a constant
of the core, from ASD-STE100 Issue 9, and not a setting of
`tools/settings.env`.

## Reason
Brief skills-write-simplified-english, Andrew Morger, 2026-12-12. The limit
is the limit of ASD-STE100 for a description, and Andrew Morger confirmed it
in Issue 9. The check gives a warning and stops no command, so a team that
does not write in ASD-STE100 loses nothing. The team rejected a setting: no
team asked for another limit, and each setting is one more thing to read.

## Consequences
A team that wants another limit needs a new brief, which adds the setting.
A new issue of ASD-STE100 with another limit changes one constant.
