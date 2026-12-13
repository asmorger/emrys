# Finding: the skill emrys-brief talks to the Product Owner as to a developer

Date: 2026-12-12
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: the onsite of a team, 2026-12-09 and 2026-12-10, where emrys was set up on four repositories of the team. Noted offline, written here on 2026-12-11
About: skill
Status: done

## What happened
Product Owners ran the skill emrys-brief. The skill says "User: the
Product Owner", but its steps are written for a person who knows the
tools. It names commands and files to the agent, and the agent passes
them on: `docs/feature-map.yml`, `emrys brief check`, and in step 8
"It sets the status, creates the branch `plan/<name>`, and commits with
their name". The agent showed the draft of the brief as the raw markdown
of the file, and not as a text for reading.

## What you expected
The skill assumes that the person is a Product Owner who knows no git
and no code. The agent shows each part of the brief formatted for
reading: the headings, the goals as a list, the examples as a table.
It runs the commands itself and says the result in one plain sentence.
It does not name a file path, a command or a word of git, unless the
person asks.

## What you did then
Nothing in the code.

On 2026-12-12, the brief skills-speak-plainly changed the skills
emrys-brief, emrys-fast-forward and emrys-discover. Each has the section
"Talk to the Product Owner". The agent shows a brief or a discovery note
formatted for reading. It runs each command itself and says the result in
one plain sentence. It names no file path, command or word of git, unless
the person asks. The section holds for each person, whatever their role.
At the decision, emrys-brief says "The brief is proposed and saved. A
developer writes the plan next." The merge was approved by Andrew Morger on
2026-12-12. The hand-off of a brief to the developers stays with the finding
`a-product-owner-cannot-hand-off-a-brief` and the feature hand-off.

## Proposed change to the design
A section in emrys-brief, and in each skill whose user is the Product
Owner (emrys-fast-forward and emrys-discover), on how to talk to the
Product Owner: show the draft formatted, keep the tools out of what the
agent says, and say an outcome instead of a command. Do it together with
the findings `the-skills-do-not-write-simplified-technical-english` and
`a-product-owner-cannot-hand-off-a-brief`, which change the same texts.
