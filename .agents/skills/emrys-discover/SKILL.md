---
name: emrys-discover
description: >
  Take a request from a discovery note to its candidates, and the
  candidates that the Product Owner chooses into the Feature Map. Use
  when a person brings a request that is not a feature of the map yet,
  or when a discovery note waits in `emrys discovery list`.
---

# Discover (from a request to the features of the map)

If the command `emrys` is not found, install it, then go on: on macOS or Linux, `curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh`; on Windows, in PowerShell, `irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex`; with Node, `npm install -g emrys`. The script names where it put `emrys`: run it from there until a new terminal window opens.

Before your first command of emrys, run `emrys help --agent` and read it. Do not guess a command or an option: each one is in that list.

User: the Product Owner, and the person who asked. A discovery note is
not a requirement. A candidate is not a requirement before it is a
feature of the map with a brief.

## Talk to the Product Owner

These rules hold for each person who runs this skill, whatever their role.

- Show each part of a brief or of a discovery note formatted for reading: the headings, the goals and the non-goals as lists, and the examples or the candidates as a table. Do not show the text of the file.
- Run each command yourself. Say its result in one plain sentence: what changed, and what comes next.
- Do not name a file path, a command, or a word of git (branch, commit, merge, push, pull request), unless the person asks for it.
- When a command prints a fault or a warning, say what it means for the brief and what the person can decide. Do not show the output of the command.

## Write in Simplified Technical English

Write each text of the process in ASD-STE100, Simplified Technical English, Issue 9. This includes a brief, a record, a finding, a discovery note and an answer to the person.

- Write at most 20 words in a sentence of a procedure, and at most 25 words in a description.
- Write one instruction in a sentence.
- Use the active voice.
- Write one topic in a paragraph.
- Give each word one meaning. A technical name that the project defines is allowed.

`emrys brief check` warns about each sentence of Part 1 with more than 25 words. Make that sentence shorter.

## Before you start

1. Run `emrys discovery list`. If the request has no note, run
   `emrys discovery new <slug>`, and write the request in the words of
   the person who asked, with their name and the date. A note with no
   table of candidates is an inbox item: that is a correct state.
2. Run `emrys map render`, and read `docs/feature-map.yml`: its areas,
   and the features that exist.

## Steps

1. Write the candidates in the table "## Candidates" of the note: one
   row for each thing that the request could become. A candidate has a
   name, a draft outcome, a source, its open questions, and an empty
   ending. A candidate has no id: split, merge or rename a candidate
   with an edit of the note.
2. For each candidate, look for a feature of the map with the same
   outcome. Write it in the open questions of the candidate.
3. Run `emrys check`. Correct each fault of the note.

## Stop

When the note has its candidates, stop, and ask the Product Owner one
question: "Which candidates enter the map?"

An agent does not decide it. A candidate that waits keeps no ending.

## On the word of the Product Owner

For each candidate that the Product Owner lets enter:

1. Propose an id, lower case words with hyphens, and an area of the map.
   Wait for the agreement of the Product Owner.
2. If the map has a feature for this candidate already, write no second
   feature. Ask the Product Owner: is this that feature, or a new
   feature with another name? For the same feature, the ending is
   `feature <id>` of that feature, and the map does not change.
3. Otherwise, write the feature in `docs/feature-map.yml`: the id, a
   name, the outcome of the candidate, the area, the horizon `later`,
   and no `after`. The Product Owner sets the order later.
4. Write the ending `feature <id>` in the row of the candidate.
5. Run `emrys map check`. Correct each fault.
6. Commit the map and the note, with the name of the Product Owner in
   the message.

For a candidate that the Product Owner drops, write the ending
`dropped: <their reason>`. A candidate that waits keeps no ending.

When each candidate has an ending, the note has expired: `emrys check`
warns. Delete the note in its own commit: the map and the history of
git keep what it decided.

## Do not

- Do not give a candidate an id before it enters the map.
- Do not write a brief here. A feature of the map starts a brief with
  the skill emrys-brief.
- Do not set a horizon other than `later`, or an `after`: the order is
  the decision of the Product Owner.

## If a step does not work

The process can be wrong. If a command or this skill
is wrong or unclear, run `emrys finding new <slug>` and write what
happened.
