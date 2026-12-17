---
name: emrys-fast-forward
description: >
  Draft Part 1, Part 2 and the pending specifications of a new brief in
  one run, for one review by the Product Owner, who gives one word for
  proposed, accepted and specified. Use when the Product Owner says
  "fast-forward", or wants the agent to suggest the whole change and
  judge it once.
---

# Fast-forward (one review for the planning)

If the command `emrys` is not found, install it, then go on: on macOS or Linux, `curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh`; on Windows, in PowerShell, `irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex`; with Node, `npm install -g emrys`. The script names where it put `emrys`: run it from there until a new terminal window opens.

Before your first command of emrys, run `emrys help --agent` and read it. Do not guess a command or an option: each one is in that list.

User: the Product Owner. You draft the whole planning of one change.
They read it in one review, and give one word for the three statuses
proposed, accepted and specified.

The route step by step (emrys-brief, emrys-plan, emrys-specify) stays
the default. Use this route only when the Product Owner asks for it.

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

1. Run `emrys map list`. Find the feature of this change. If it is
   not in `docs/feature-map.yml`, ask the Product Owner to add it.
2. Run `emrys brief new <name> <feature>`. A fast-forward starts from
   a new brief with the status "draft".
3. Run `emrys context <name>` and read the files that it prints.

Start on the main branch, or on the branch that a harness made for its
worktree. Do not commit the brief there, and do not create a branch:
`emrys brief advance` creates the planning branch and makes the commit.

## Steps

1. Write Part 1 as the skill emrys-brief says, in one pass: "Why",
   "Done when", the goals, the non-goals, and the rows of examples
   with the expected result of each. On this route you write each
   expected result: the Product Owner judges the table as a whole in
   the review. The source of a row that you suggested is "suggested by
   the agent, accepted in a fast-forward by <name>, <date>". A row
   that the Product Owner gave keeps their words as its source.
2. Write Part 2 as the skill emrys-plan says: the verified facts, each
   with a command that you run now, the stacks, the review triggers,
   the decisions and the risks. With "Architecture: yes", write the
   record now, with the status proposed.
3. Write the pending specifications as the skill emrys-specify says.
   Change each sentence that this change makes wrong.
4. Run `tools/precommit`. Correct each fault.
5. Run `emrys brief check <name>`. It warns "Part 2 has text at
   draft". On this route that warning is expected: say so.
6. Run `emrys brief sync <name>` last, after each change of a stub.
   It writes the pending specifications into the brief, where the
   fast-forward of a Product Owner with no tool of a stack finds them
   (engine record 0035). For a Product Owner it refuses: a developer
   runs it.
7. Show the review, in one answer, in this order:
   - Part 1. Mark each line that is your assumption.
   - The rows, each with its expected result and its source.
   - The review triggers, and the record when "Architecture" is yes.
   - The load that `emrys brief check` printed.
   - The pending specifications that `emrys spec list <feature> --pending`
     prints, as a list, and each sentence that you changed, with the
     old and the new words.

   - For a feature that has another brief in work: the order of its
     briefs that you propose, with one reason for each place, as the
     skill emrys-brief says in "The queue of a feature".

   Say that one word covers the three statuses.

## Stop

End with one question for the Product Owner: "This change asks you to
judge <n> decisions, and it <calls / does not call> the architect. Do
you take this change to specified?"

If they correct a line, change it, then Part 2 and the specifications
that it touches. Show the changed parts, and ask again.

On their word, for a feature with another brief in work, first run
`emrys map queue <feature> <name>...` on the main branch, and commit
only the map, with their name in the message. Do this before the
advance: the command refuses on a planning branch.

On their word, run
`emrys brief advance <name> --by "<their name>" --fast-forward`.
It checks every status before it changes anything. With a fault, it
changes nothing: correct the fault, show the Product Owner what changed,
and ask again. When it ends at "specified", tell the Product Owner one
plain sentence. When the command pushed the brief, say:
"The brief is specified, and the developers can see it."
When it did not push, say:
"The brief is specified and saved on this computer. A developer writes the code next."

With "Architecture: yes" and a proposed record, or with a proposed
record of an area, the command stops at "accepted" and names the record
and who accepts it: the architect for a record of a stack, the owner of
the area for a record of an area, or the Product Owner when the area has
no owner. Stop, and give that line to that person. After they accept
the record, "specified" is again
the word of the Product Owner, with the usual
`emrys brief advance <name> --by "<their name>"`.

The command prints the next step, its skill, and who does it. If the
person you work with has that role, continue with the skill
emrys-implement now. If not, stop and give them that line.

## Do not

- Do not run the command before the Product Owner answers the question
  of the review. An agent does not decide a status.
- Do not use this route to accept a record: one word of the Product
  Owner does not accept a record of the architect or of the owner of an
  area.
- Do not fast-forward a brief that has a status after "draft": use the
  route step by step.
- Do not start a second agent for a part of this work.

## If a step does not work

The process can be wrong. If a command, this skill, or the template is
wrong or unclear, run `emrys finding new <name>` and write what
happened.
