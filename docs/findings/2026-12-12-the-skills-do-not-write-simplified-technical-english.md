# Finding: no skill tells the agent to write in Simplified Technical English

Date: 2026-12-12
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: the onsite of a team, 2026-12-09 and 2026-12-10, where emrys was set up on four repositories of the team. Noted offline, written here on 2026-12-11
About: skill
Status: done

## What happened
The team asked that emrys-brief writes in ASD-STE100, Simplified
Technical English. The texts of this repository are written close to
it: short sentences, one instruction in a sentence, the active voice,
and one meaning for each word. But no skill tells the agent to write
that way. The text that an agent writes, in a brief, a record, a
finding, a discovery note or an answer, follows the style of the agent.

## What you expected
Each text that a skill makes the agent write follows ASD-STE100.
Andrew Morger, 2026-12-11: "Let's enforce it across all skills".

## What you did then
Nothing in the code.

On 2026-12-12, the brief skills-write-simplified-english added the section
"Write in Simplified Technical English" to each of the seven skills. It
names ASD-STE100 Issue 9 and five rules: at most 20 words in a sentence of
a procedure and 25 in a description, one instruction in a sentence, the
active voice, one topic in a paragraph, and one meaning for each word.
Andrew Morger confirmed the limits in Issue 9. `emrys brief check` warns
about each sentence of Part 1 with more than 25 words, and stops nothing.
The limit is a constant, not a setting (feature record plain-skills/0001).
The merge was approved by Andrew Morger on 2026-12-12. Not done: emrys does
not check the words of the dictionary, and there is no glossary file of the
project (finding `no-skill-reads-a-folder-of-requirements`).

## Proposed change to the design
- One shared section in each skill, written from one source with the
  texts of the skills (`node tools/skills`, engine record 0024). It
  names the rules that an agent can follow without the dictionary of
  ASD-STE100: a sentence of at most 20 words in a procedure and 25 in a
  description, one instruction in a sentence, the active voice, one
  topic in a paragraph, and one meaning for each word.
- A technical name that the project defines is allowed by ASD-STE100.
  The glossary of the project is where those names are (see the finding
  `no-skill-reads-a-folder-of-requirements`).
- To decide in the record: which part a machine checks. `emrys brief
  check` can measure the length of a sentence. The rest stays with the
  agent and the reader.
- Read the current text of ASD-STE100 before the skills name its rules,
  and give the issue that they follow.
