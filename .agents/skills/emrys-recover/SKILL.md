---
name: emrys-recover
description: >
  Recover the features and the specifications of one part of a codebase
  that exists, such as an aggregate, a page or a module. The agent reads
  its code and tests, proposes them in a discovery note, and people
  approve. Use when a team adopts emrys in a codebase that has features
  and no specifications.
---

# Recover (the features of one part of the code)

If the command `emrys` is not found, install it, then go on: on macOS or Linux, `curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh`; on Windows, in PowerShell, `irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex`; with Node, `npm install -g emrys`. The script names where it put `emrys`: run it from there until a new terminal window opens.

Before your first command of emrys, run `emrys help --agent` and read it. Do not guess a command or an option: each one is in that list.

User: a developer, with the Product Owner for each decision. A recovery
states the behavior that exists. It changes no code and writes no brief.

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

1. Ask the person which part of the code to recover: an aggregate, a
   page, a module, or another part that they name.
2. If the person names no part, propose the parts of the code, with
   their folders. Ask which one first. Write no note before the answer.
3. Run `emrys map list`, and read `docs/feature-map.yml`: its areas,
   and the features that exist.
4. Read the stack records of the stack of the part. They give the form of
   a specification and of its feature id.

## Steps

1. Run `emrys discovery new recover-<part>`. Write the request: "Recover
   the features of <part>", with the name of the person and the date.
2. Read the code and the tests of the part, and only of the part.
3. Write a candidate in the table "## Candidates" for each feature of the
   part. The source of a candidate is its files. Leave the ending empty.
4. For each candidate, look for a feature of the map with the same
   outcome. If one exists, name that feature in the open questions of
   the candidate. Write no second feature.
5. Below the table, write a section "## Sentences", with a heading for
   each candidate. Under it, write each specification sentence that
   the code does now, in the words of the domain, with its values.
6. Give each sentence its evidence: the test that checks it now, or
   "no test". Name the file and the line of the code.
7. If the note has more sentences than `PO_LOAD_LIMIT` in
   `tools/settings.env`, propose a smaller part to the person.
8. Run `emrys check`. Correct each fault of the note.

## Stop

When the note is written, stop. Ask the Product Owner one question:
"Which candidates enter the map, and is each sentence what the code must do?"

An agent does not decide it. A candidate that waits keeps no ending.

## On the word of the Product Owner

For each candidate that the Product Owner lets enter:

1. Propose an id, lower case words with hyphens, and an area of the map.
   Wait for the agreement of the Product Owner.
2. Write the feature in `docs/feature-map.yml`: the id, a name, the
   outcome of the candidate, the area, and the horizon `built`.
3. Write the ending `feature <id>` in the row of the candidate.
4. Run `emrys map check`. Correct each fault.
5. Commit the map and the note, with the name of the Product Owner in
   the message.

For a candidate that the Product Owner drops, write the ending
`dropped: <their reason>`.

For a sentence that the Product Owner says shows a defect: it becomes
no specification. Mark it "defect: <reason>" in the note. Tell the
person to put it in the tracker of the team.
emrys keeps no defect.

## The specifications

For the approved sentences of each feature that entered:

1. Write each sentence as a specification with the feature id, in the
   form of the stack records. It must pass on the code as it is.
2. Run it. If it fails, the sentence or the specification is wrong: do not change the code.
   Ask the Product Owner again about that sentence.
3. Before the commit, change the expected value of each specification. See it fail, and put the value back.
   A specification that passes on its first run must show that it checks
   the behavior.
4. Run `tools/precommit`. Correct each fault.
5. Show the specifications to a developer. A developer approves them
   before the commit, and you name them in the message.

When each approved sentence of a built feature passes, ask the Product Owner whether the feature is shipped.
Do not set the horizon: "shipped" is their decision.

When each candidate has an ending and its specifications are committed,
delete the note in its own commit. The map, the specifications and the
history of git keep what it decided.

## Do not

- Do not change the code, also for a defect.
- Do not write a brief. A recovery changes no behavior.
- Do not read a part that the person did not name.
- Do not give a feature the horizon `built` for new work. `built` is for
  the code that existed before emrys.
- Do not give a candidate an id before it enters the map.

## If a step does not work

The process can be wrong. If a command or this skill
is wrong or unclear, run `emrys finding new <name>` and write what
happened.
