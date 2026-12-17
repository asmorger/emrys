---
name: emrys-implement
description: >
  Write the code of a change until its specifications pass. Use when a
  brief with the status "specified" is on the main branch.
---

# Implement (code until the specifications pass)

If the command `emrys` is not found, install it, then go on: on macOS or Linux, `curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh`; on Windows, in PowerShell, `irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex`; with Node, `npm install -g emrys`. The script names where it put `emrys`: run it from there until a new terminal window opens.

Before your first command of emrys, run `emrys help --agent` and read it. Do not guess a command or an option: each one is in that list.

User: a developer.

## Write in Simplified Technical English

Write each text of the process in ASD-STE100, Simplified Technical English, Issue 9. This includes a brief, a record, a finding, a discovery note and an answer to the person.

- Write at most 20 words in a sentence of a procedure, and at most 25 words in a description.
- Write one instruction in a sentence.
- Use the active voice.
- Write one topic in a paragraph.
- Give each word one meaning. A technical name that the project defines is allowed.

`emrys brief check` warns about each sentence of Part 1 with more than 25 words. Make that sentence shorter.

## Before you start

1. Run `emrys brief next <name>`. It must say that the next step
   is to write code. If it says to open or merge the planning pull
   request, stop: the plan is not approved yet.
2. Work on the branch `impl/<name>`. `emrys brief advance` creates
   it from the main branch after the status "specified". If you are not
   on it, run `emrys brief advance <name> --by "<the person>"`.
   A team can keep one worktree for each feature. A person makes it,
   on the implementation branch of the first brief of the queue:
   `git worktree add <folder> impl/<name>`. After each approval in that
   folder, the command starts the next brief of the queue there, and
   deletes the branches of the brief that merged. Do not make the
   worktree yourself, and do not start an agent in it.
3. Run `emrys context <name>` and read the files that it prints.
   Read them now, also if you remember them from the planning.
4. Verify each row of "Verified facts" again against the current main
   branch. Other changes can have merged since the plan. Start with the
   facts that `emrys context` names: each names a file that changed
   since the plan. Then verify each other row. If a fact is now false,
   stop and tell the person.

## Steps

1. Take one pending specification. Give it a body, with the same
   sentence, so that it is no longer pending: the stack record says how.
2. Write the smallest code that makes it pass, and its tests, where the
   stack records put the tests that are not specifications: each rule,
   its edges, and each row of the brief that is not a specification.
   Where the whole text of an answer matters, add a recorded case, as
   the stack records say.
3. Run `tools/precommit`. Correct each fault before the next step.
4. Repeat until no specification of this change is pending.

## If the contract must change

emrys does not compare the contract with the code yet (feature
contract). If your code changes the API in a way that is not a row of
the table "Contract changes" of the brief, stop and tell the person:
the architect approved the table, and the architect approves each new
row.

## If a specification must change

A specification can change during the implementation. The team expects
this. But the Product Owner read the sentences and the tables. If you
change a sentence, a table row, or an expected result:

- Make the change small and say why in the commit message.
- When the brief has a line "Ticket", write that ticket in the message
  of each commit: "AB#12" for Azure Boards, and "Refs #12" for GitHub
  Issues. The card of the ticket then shows the commit. Do not write a
  closing keyword, such as "Closes", in a commit.
- List each such change in the description of the pull request, so the
  approver can tell the Product Owner.
- Never weaken an expected result only to make the code pass.

## Stop

When all specifications of the change pass and `tools/precommit`
passes, tell the person in one line, and continue with the skill emrys-close.
No decision of a person is between the two.

## Do not

- Do not add behavior that the specifications do not describe.
- Do not go around a gate. If a gate is incorrect, correct the gate and
  record a finding.
- Do not start a second agent for a part of this work.
- Do not change the brief alone. A brief can change at any status
  (`AGENTS.md`): a change to Part 1 needs the Product Owner's words or
  agreement. The record endings are written with the skill emrys-close.

## If a step does not work

The process can be wrong. If a command, this skill, or
a test tool does not do what this skill says, run
`emrys finding new <name>` and write what happened.
