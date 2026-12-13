# Finding: no skill takes a folder of requirements and a glossary as its input

Date: 2026-12-12
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: the onsite of a team, 2026-12-09 and 2026-12-10, where emrys was set up on four repositories of the team. Noted offline, written here on 2026-12-11
About: skill
Status: open

## What happened
A team spent three months mining requirements from a large system that
is more than 20 years old. The requirements are documents in its
repository, with a glossary. The team wants to ask an agent, for
example: "Examine the requirements for 'printing a title' and suggest
one or more briefs and an implementation order."

No skill takes a folder of documents as its input. emrys-discover takes
one request, which the agent writes into a discovery note, and makes
candidates for the map. Its step 2 looks for a feature of the map with
the same outcome. It does not read a folder of requirements, and no
skill reads a glossary.

## What you expected
The agent reads the requirements on one topic and uses the words of the
glossary. It proposes candidates and an order. The Product Owner then
chooses which candidates enter the map.

## What you did then
Nothing in the code.

## Proposed change to the design
1. First, test whether emrys-discover does this already when the
   request names the folder and the glossary. If it does, a line in the
   skill and a guide page can be enough.
2. If not, extend emrys-discover with an input: a folder of sources and
   a glossary, named in `tools/settings.env`. Each candidate names the
   documents that it comes from, in its source. The order is proposed
   as the `after` of each candidate.
3. To decide: whether the glossary is a file that emrys knows in all
   steps, so that `emrys context` lists it for each brief. The finding
   `the-skills-do-not-write-simplified-technical-english` needs the
   same file.
