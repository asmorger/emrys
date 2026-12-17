---
name: emrys-close
description: >
  Close a change: keep the context that must stay as records, then
  delete the brief. Use when all specifications of a change pass.
---

# Close (records, then delete the brief)

If the command `emrys` is not found, install it, then go on: on macOS or Linux, `curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh`; on Windows, in PowerShell, `irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex`; with Node, `npm install -g emrys`. The script names where it put `emrys`: run it from there until a new terminal window opens.

Before your first command of emrys, run `emrys help --agent` and read it. Do not guess a command or an option: each one is in that list.

User: a developer. The brief is temporary. Before it is deleted, each
goal, non-goal, example row, open question and decision in it gets an
ending: a specification or a test states it, a record keeps it, or it
expires.

## Write in Simplified Technical English

Write each text of the process in ASD-STE100, Simplified Technical English, Issue 9. This includes a brief, a record, a finding, a discovery note and an answer to the person.

- Write at most 20 words in a sentence of a procedure, and at most 25 words in a description.
- Write one instruction in a sentence.
- Use the active voice.
- Write one topic in a paragraph.
- Give each word one meaning. A technical name that the project defines is allowed.

`emrys brief check` warns about each sentence of Part 1 with more than 25 words. Make that sentence shorter.

## Before you start

1. All specifications of the change pass, and `tools/precommit` passes.
2. Run `emrys context <name>` and read the records that exist
   already. Do not write a record that repeats one of them.

## Steps

1. Give each line of the brief one ending: each goal, non-goal, example
   row, open question and decision. Each line takes the same four
   endings. Ask these questions in this order, for every line:
   - **Does the line say what the system does or refuses?** For
     example: "an item that does not apply still counts toward the
     limit". That is behavior, and behavior lives in a specification.
     Find the specification that states it, with an example that fails
     if the behavior changes. End the line with
     `(spec: <name of the specification>)`. The name is the full
     sentence of the specification.
   - **Does a test state it, and no specification?** An edge is a test,
     not a specification. End the line with `(test: <name>)`: the name
     as `emrys spec list <feature> --all` shows it, a test or a
     recorded case. The test must carry the feature id of the brief. If
     the name of the test does not say the condition and the result,
     rename it first, in the form "condition: result", and say only what
     the test asserts. If a line about behavior has neither, write the
     specification now.
   - **Would a later brief for this feature be incorrect without the
     reason in this line?** Write a record: `emrys record new
     <level> [id] <name>`. The level is product, a stack such as
     engine or client, area, or feature; the id is the area or the
     feature. End the line with `(record: <path>)`.
   - **If not one of these,** end the line with `(expires)`.
   Do not let a line expire because "a specification already states
   it". That is the `spec` ending, and the command checks the name.
   Open the specification, the test or the record, and find the line in
   it, before you write its name: do not name it from memory. An item
   with two statements is two lines, each with its ending.
   A row ends in its last cell, the expected result. A row with the
   source "difference" ends the same way.
   An ending can name a sentence that has parentheses: the ending is the
   "( ... )" that closes at the end of the line.
2. A record holds one decision or one non-goal, and its reason. It does
   not describe behavior: the specifications do that. It has no status
   of work and no tasks.
3. A non-goal of the Product Owner is their decision. Ask the Product
   Owner before you let one expire or make one a product record.
   An open question is theirs too. Before step 4, ask the Product Owner
   each line of "Open questions", one at a time. Write their answer in
   the line, with its source and date, and give the line an ending, as
   in step 1: a spec or a test for an answer that changed the code in
   this change, a record for a reason that a later brief needs, or
   `(expires)` for a question that they leave open or whose answer
   changes nothing now.
   An answer that needs new behavior is a new brief: write that in the
   line, and end it with `(expires)`. `emrys brief close` refuses an
   open question with no ending.
4. Commit the brief with its endings and the new records, so that the
   version history keeps them. Then run `emrys brief close <name>`. It confirms each line,
   compares the table "Contract changes" with the code, and deletes the
   brief. Correct each fault that it prints. If the code changes the
   contract in a way that the table does not have, do not add the row
   yourself: the architect approves it.
5. Run `tools/premerge`: `tools/precommit`, and the build of the
   documentation site. Commit the close.
6. List each specification sentence, table row, or expected result
   that changed after the Product Owner read it. Then list each line
   that ended with `(test: <name>)`, with the name: the
   Product Owner did not read these as sentences, and a reader of the
   specifications alone does not find them. Give both lists to the
   person, and put them in the description of the pull request if there
   is one.

## Stop

Stop and ask one question: "Does the architect or the lead developer
approve this implementation?" On their word, run
`emrys brief advance <name> --by "<their name>"`. With
`pull_requests = false` or no value, it merges `impl/<name>` into the main branch. With
`pull_requests = true`, it records the approval in a commit on
`impl/<name>`, and names the pull request to open. That commit must be
on the host before a person merges. Push the branch when the command
says so.

When the line of the pull request names a base, the branch builds on
the branch of the brief before it, which main does not have yet. Give
the person that line: they open the pull request with that base. The
pull requests of such a stack merge from the lowest one, each with a
merge commit. After a change of the branch below, merge it into this
branch.

After the merge, the command deletes `plan/<name>` and `impl/<name>`:
the main branch has their commits. A branch that a worktree holds
stays, and the command names the folder. Do not delete a folder of a
worktree: give that line to the person. `emrys branch prune` deletes
the merged branches of closed briefs that remain.

When the main branch has commits that this branch does not have, the
command merges them into this branch and runs the gate, before the
merge into main. It can stop: for a collision, or for a gate that
fails. Then the main branch did not change. Correct it on this branch,
run the gate, and commit. Show the person what you changed, and ask
the question again.

At that join, the command gives a new number to a new record of this
branch whose number a record of main has. It changes each path to the
record, and commits. It does not change words such as "engine record
0001": it warns with the file and the line. Read each such line, and
correct it when it names the record that got the new number.

After the merge, the Product Owner compares the running result with
the "Done when" sentence and updates the horizon of the feature in
`docs/feature-map.yml`. Before you ask for "shipped", show the output of
`emrys spec list <feature> --all`, with its tests. "Shipped" is their decision: type it only on
their explicit word, and name them in the commit.

## Do not

- Do not copy the text of the brief into a record.
- Do not edit a record that has the status "accepted". Write a new
  record, and set the old one to "superseded" with the path of the new
  one.
- Do not keep the brief "for reference". The version history keeps it.

## If a step does not work

The process can be wrong. If a command or this skill
is wrong or unclear, run `emrys finding new <name>` and write what
happened.
