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

If the command `emrys` is not found, run `npm install -g emrys`, then go on.

User: the Product Owner. You draft the whole planning of one change.
They read it in one review, and give one word for the three statuses
proposed, accepted and specified.

The route step by step (emrys-brief, emrys-plan, emrys-specify) stays
the default. Use this route only when the Product Owner asks for it.

## Before you start

1. Run `emrys map render`. Find the feature of this change. If it is
   not in `docs/feature-map.yml`, ask the Product Owner to add it.
2. Run `emrys brief new <name> <feature>`. A fast-forward starts from
   a new brief with the status "draft".
3. Run `emrys context <name>` and read the files that it prints.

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
6. Show the review, in one answer, in this order:
   - Part 1. Mark each line that is your assumption.
   - The rows, each with its expected result and its source.
   - The review triggers, and the record when "Architecture" is yes.
   - The load that `emrys brief check` printed.
   - The whole output of `emrys feature pending <feature>`, and each
     sentence that you changed, with the old and the new words.

   Say that one word covers the three statuses, and that each commit
   says "fast-forward".

## Stop

End with one question for the Product Owner: "This change asks you to
judge <n> decisions, and it <calls / does not call> the architect. Do
you take this change to specified?"

If they correct a line, change it, then Part 2 and the specifications
that it touches. Show the changed parts, and ask again.

On their word, run
`emrys brief advance <name> --by "<their name>" --fast-forward`.
It checks every status before it changes anything. With a fault, it
changes nothing: correct the fault, show the Product Owner what changed,
and ask again.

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
wrong or unclear, run `emrys finding new <slug>` and write what
happened.
