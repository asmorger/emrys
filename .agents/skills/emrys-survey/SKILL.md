---
name: emrys-survey
description: >
  Write the survey of an upstream source: its shape, and what in it can
  serve as a statement, an identifier, a group and a mark. Use when a
  team has a source of requirements with a structure, such as JSON
  files, and must plan how to take it in.
---

# Survey (the shape of an upstream source)

If the command `emrys` is not found, install it, then go on: on macOS or Linux, `curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh`; on Windows, in PowerShell, `irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex`; with Node, `npm install -g emrys`. The script names where it put `emrys`: run it from there until a new terminal window opens.

Before your first command of emrys, run `emrys help --agent` and read it. Do not guess a command or an option: each one is in that list.

User: the person who knows the source. A survey is not a requirement.
It says what a source holds, so that a team can plan the intake.

## Write in Simplified Technical English

Write each text of the process in ASD-STE100, Simplified Technical English, Issue 9. This includes a brief, a record, a finding, a discovery note and an answer to the person.

- Write at most 20 words in a sentence of a procedure, and at most 25 words in a description.
- Write one instruction in a sentence.
- Use the active voice.
- Write one topic in a paragraph.
- Give each word one meaning. A technical name that the project defines is allowed.

`emrys brief check` warns about each sentence of Part 1 with more than 25 words. Make that sentence shorter.

## Before you start

1. Ask the person where the source is, and what the team uses it for.
2. Read a part of the source, to learn its form: the files, the
   records and the fields.
3. Look for a structure: records with fields, in files such as JSON,
   YAML, XML or CSV.

## A source with no structure

A source with no structure, such as a page of prose, gets no survey.

Write no survey for it. Tell the person that the source has no structure to survey.
A request in prose belongs in a discovery note: run `emrys discovery new <slug>`, then use the skill emrys-discover.

## Count the whole source

A source can be too large for you to read whole. A count must be exact
also then.

Count the whole source with a script. Do not estimate a count from a part of the source.
Write in the survey how you made each count, so that a person can run it again.

## Steps

1. Write the survey in `docs/surveys/<source>.md`. The name is lower
   case words with hyphens.
2. Write the section "## The source": where it is, the date of today,
   its files and their count, and the count of the records.
3. Write the section "## The shape": the nesting of a record, and each
   field with its type and how often it is present.
4. Write the section "## The fields", with the rules below.
5. Write the section "## What the intake can use". Name the field that
   holds a statement, the field that identifies it, the groups of the
   statements, and the marks. Give the reason for each. If you are not
   sure, write it in the section "## Open questions".
6. Write the section "## How each count was made".

## The rules of a field

Show real values where they explain the shape.

- A field with 20 different values or fewer is a closed set. Name each value of the field, with its count.
- For a field of free text, give its type, its shortest length and its longest length. Give three samples: the shortest value, the longest value, and one of a common length.
- For an identifier field, give the form of the identifier, with two samples. Say whether each value is unique. Name each field that refers to it.
- When the keys of an object are data, such as the names of modules, and not names of fields, say so, and give their count. Treat the keys as one field, with the rules of this list.
- For each other field, give its type and two samples.

## Stop

When the survey is written, stop, and ask the person one question: "Is this survey correct?"

The person who answers is the one who knows the source. Correct the
survey with their words, and ask again.

Do not start the ledger of the statements or the adapter of the source. Each one is other work.

A survey is temporary, as a discovery note is. A person deletes it when
the ledger of the statements of that source exists. The version history
keeps it.

## Do not

- Do not copy the whole source into the survey.
- Do not judge the quality of the requirements.
- Do not read the source code of a legacy system for a survey.
- Do not propose a feature or a brief here. A request starts with the
  skill emrys-discover.

## If a step does not work

The process can be wrong. If a command or this skill
is wrong or unclear, run `emrys finding new <slug>` and write what
happened.
