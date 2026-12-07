---
name: emrys-specify
description: >
  Write the executable specifications of a change as stubs, before the
  code, so that the Product Owner can read them. Use when a brief has
  the status "accepted".
---

# Specify (stubs that a person can read)

If the command `emrys` is not found, run `npm install -g emrys`, then go on.

User: a developer. You write the behavior as sentences, with
no implementation. The Product Owner reads the result before any code
exists.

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
7. Run `emrys feature pending <feature>` and give its whole
   output to the Product Owner: the names are all that they read.
   Below it, list each sentence of a passing specification that you
   changed in step 5, with the old and the new words.

If the Product Owner clarifies or changes an example while they read
the stubs, write the change in Part 1 with its source and date (their
words), then update Part 2 if it is affected, then the stubs. Show the
changed stubs again.

## Stop

Stop here. Do not write production code.

End with one question for the Product Owner, below the page of pending
specifications: "Do these specifications say what you want? Is the
brief specified?" "Specified" is their decision, after they read the
stubs.

On their explicit word, run
`emrys brief advance <name> --by "<their name>"`. It sets
"specified" and commits with their name. Then, with `PULL_REQUESTS=no`
in `tools/settings.env`, it merges the planning into the main branch and
creates the branch `impl/<name>`. With `PULL_REQUESTS=yes`, it names the
pull request to open, and a person merges it.

The command prints the next step, its skill, and who does it. If the
person you work with has that role, continue with the skill emrys-implement now: they
do not need to name the step. If not, stop and give them that line for
the next person.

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
`emrys finding new <slug>` and write what happened.
