---
name: emrys-brief
description: >
  Write Part 1 of a brief with the Product Owner, before any plan or code.
  Use when a person wants to start a change to a feature, or says
  "write a brief", "start a change", or "scope this".
---

# Brief (Part 1: intent)

If the command `emrys` is not found, install it, then go on: on macOS or Linux, `curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh`; on Windows, in PowerShell, `irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex`; with Node, `npm install -g emrys`. The script names where it put `emrys`: run it from there until a new terminal window opens.

Before your first command of emrys, run `emrys help --agent` and read it. Do not guess a command or an option: each one is in that list.

User: the Product Owner. You help them write the intent of one change.
You do not plan the solution, and you do not read the code.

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

1. Run `emrys map list`. Find the feature of this change.
2. If the feature is not in `docs/feature-map.yml`, ask the Product Owner
   to add it. Only the Product Owner decides the features and their order.
3. Run `emrys brief new <name> <feature>`. The name is lower case
   words with hyphens.
4. Run `emrys context <name>` and read the files that it prints.

Start on the main branch, or on the branch that a harness made for its
worktree. Do not commit the brief there, and do not create a branch:
`emrys brief advance` creates the planning branch and makes the commit.

## Steps

The Product Owner approves the intent. They do not need to compose it.
Propose, then ask.

1. Write a draft of "Why", "Done when", the goals, and the non-goals in
   one pass. Use what you have: the request of the Product Owner, the
   outcome of the feature in the map, and the specifications and records
   that `emrys context` printed. Show the draft, and say which
   lines are your assumptions.
2. Ask the Product Owner to correct or approve the draft. Write a line
   in the brief only after they agree with it. If you cannot draft a
   line from what you have, ask one question for it. Do not guess.
3. "Done when" is one sentence that a person can check. If it has "and"
   two times, the change is probably two changes: propose the split.
4. Propose at least one non-goal. A good non-goal is something that a
   reader would expect this change to do.
5. Propose the input of each example: the situations that the goals and
   the non-goals name, and the edges between them. The Product Owner
   gives the expected result of each row. You may recommend a rule, a
   word that a person sees, or a name. Write each row with its source.
   If the Product Owner cannot give a result, write that as an open
   question.
6. Suggest an expected result only when the Product Owner asks for it.
   Then:
   - Say the result in words: what is refused, what is kept, what a
     person sees. A calculated number comes from the Product Owner or
     from a source that they name, never from you.
   - Show the rows one at a time, and ask for a yes or a correction on
     each one. One "yes" for the whole table is not an answer: an easy
     approval is the risk of a suggested result.
   - Write the source of the row as "suggested by the agent, accepted
     by <name>, <date>".
7. Run `emrys brief check <name>` and tell the Product Owner the
   load that it prints: the example rows, the non-goals, and the open
   questions. These are the decisions that they must judge now and
   again at the page of pending specifications. If it warns, propose a
   split.
8. Ask the Product Owner one question: "Is Part 1 complete? Do you
   propose this brief?" "Proposed" is their decision. On their word, run
   `emrys brief advance <name> --by "<their name>"`. Correct each
   fault that it prints. Then tell the Product Owner one plain sentence.
   When the command pushed the brief, say:
   "The brief is proposed, and the developers can see it."
   When it did not push, say:
   "The brief is proposed and saved on this computer. A developer writes the plan next."

## The queue of a feature

Run `emrys map next`. If the feature has another brief in work, the
briefs of the feature need an order. Do this before "proposed":

1. Propose the order of the briefs of the feature, with one reason for
   each place: a brief that the others build on, a brief that removes
   the most risk, a brief that is small.
2. Ask the Product Owner: "Is this the order?" The order is their
   decision.
3. On their word, run `emrys map queue <feature> <name>...` on the main
   branch, with the name of each brief in order. Commit only the map,
   with the name of the Product Owner in the message.

The command refuses on a planning branch: two planning branches that
change the order collide in the map.

## Stop

Stop at the question of step 8, and wait for the answer. Do not run
the command before the Product Owner answers.

The command prints the next step, its skill, and who does it. If the
person you work with has that role, continue with the skill emrys-plan now: they
do not need to name the step. If not, stop and give them that line for
the next person.

## When the Product Owner says no

The Product Owner can decide that this change does not continue. That is
a decision, as each status is. Ask for the reason in one sentence. On
their word, run
`emrys brief drop <name> --by "<their name>" --reason "<their words>"`.
It deletes the brief, and its commit keeps the person and the reason.
Then do each thing that it names, such as the ticket to close.

A brief with the status "draft" has no decision: delete its file. When
the planning is merged, the command refuses, and names the work to do.

## Do not

- Do not write Given / When / Then. Rows of examples only.
- Do not describe a solution, a screen layout, or a data structure.
- Do not write the expected result of an example without the Product
  Owner's request. You may propose its input.
- Do not ask the Product Owner to compose a line that you can draft.
- Do not write a line of your draft into the brief before the Product
  Owner agrees with it.
- Do not read an old or deleted brief as a requirement.
- Do not write Part 2 in this step. It is written with the skill emrys-plan.
  A brief can change later, at any status (`AGENTS.md`).

## If a step does not work

The process can be wrong. If a command, this skill, or
the template is wrong or unclear, do not go around it without a record.
Run `emrys finding new <name>` and write what happened.
