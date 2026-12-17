---
name: emrys-specify
description: >
  Write the executable specifications of a change as stubs, before the
  code, so that the Product Owner can read them. Use when a brief has
  the status "accepted".
---

# Specify (stubs that a person can read)

If the command `emrys` is not found, install it, then go on: on macOS or Linux, `curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh`; on Windows, in PowerShell, `irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex`; with Node, `npm install -g emrys`. The script names where it put `emrys`: run it from there until a new terminal window opens.

Before your first command of emrys, run `emrys help --agent` and read it. Do not guess a command or an option: each one is in that list.

User: a developer. You write the behavior as sentences, with
no implementation. The Product Owner reads the result before any code
exists.

## Write in Simplified Technical English

Write each text of the process in ASD-STE100, Simplified Technical English, Issue 9. This includes a brief, a record, a finding, a discovery note and an answer to the person.

- Write at most 20 words in a sentence of a procedure, and at most 25 words in a description.
- Write one instruction in a sentence.
- Use the active voice.
- Write one topic in a paragraph.
- Give each word one meaning. A technical name that the project defines is allowed.

`emrys brief check` warns about each sentence of Part 1 with more than 25 words. Make that sentence shorter.

## Before you start

1. Run `emrys brief next <name>`. The status must be "accepted".
2. Run `emrys context <name>` and read the files that it prints.
3. Read the stack records for the test tools. They say how this
   repository writes a pending specification in each stack.

## Steps

1. For each stack with "yes" in Part 2, write the specifications of
   this change as stubs:
   - A stub is a specification with its sentence and no body, marked as
     pending in the form that the stack record of its stack gives. The
     sentence is in the words of the domain, and holds the values that
     the Product Owner must judge.
   - Put the stubs of this brief into a new file, when the stack
     permits it. Two plans that add a stub at the same place of one
     file collide when the second one lands.
2. Write a pending specification for each behavior that the Product
   Owner must judge. Copy the input and the expected result of its row
   into the sentence exactly. An edge case is a test and not a
   specification: specifications are roughly 5 to 10 percent of the
   tests, as guidance and not as a limit (engine record 0012). Each row that becomes a test gets its ending at the close, `(test: <name>)`: give the test a name in the form "condition: result".
3. Put the feature id on each specification, in the form that the
   stack records give.
4. One behavior has one home. A calculation, a rule result, or a reason
   code is specified in the engine only. The client specifies what a
   user sees and can do. A client specification does not verify a
   calculated value.
5. If Part 2 names a specification whose sentence this change makes
   wrong, change the sentence now, and add an example that fails under
   the old meaning. Confirm that it fails before the code changes, or
   mark it as pending.
6. Run `tools/precommit`. Pending specifications must not fail it.
7. Run `emrys brief sync <name>` last, after each change of a stub.
   It writes the pending specifications into the section
   "## Pending specifications" of the brief, which the planning
   commits: a Product Owner with no tool of a stack reads them there
   (engine record 0035).
8. Run `emrys spec list <feature> --pending` and give its whole
   output to the Product Owner: the names are all that they read.
   Below it, list each sentence of a passing specification that you
   changed in step 5, with the old and the new words.

If the Product Owner clarifies or changes an example while they read
the stubs, write the change in Part 1 with its source and date (their
words), then update Part 2 if it is affected, then the stubs. Run
`emrys brief sync <name>` again, and show the changed stubs again.

## Stop

Stop here. Do not write production code.

End with one question for the Product Owner, below the page of pending
specifications: "Do these specifications say what you want? Is the
brief specified?" "Specified" is their decision, after they read the
stubs.

On their explicit word, run
`emrys brief advance <name> --by "<their name>"`. It sets
"specified" and commits with their name. Then, with `pull_requests = false`
in `emrys.toml`, or with no value, it merges the planning into the main branch and
creates the branch `impl/<name>`. With `pull_requests = true`, it names the
pull request to open, and a person merges it.

The command prints the next step, its skill, and who does it. If the
person you work with has that role, continue with the skill emrys-implement now: they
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

- Do not add an example that is not in the brief. If an example is
  missing, ask the Product Owner to add it to Part 1.
- Do not change an expected result to make a specification easier.
- Do not write the same behavior in the two stacks.
- Do not give a client specification a name that its setup does not
  build. If the engine refuses a task that the page does not offer,
  the name says how a person reaches it, for example "on a stale page".

## If a step does not work

The process can be wrong. If a command, this skill, or
a test tool does not do what this skill says, run
`emrys finding new <name>` and write what happened.
