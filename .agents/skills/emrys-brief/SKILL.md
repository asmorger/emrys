---
name: emrys-brief
description: >
  Write Part 1 of a brief with the Product Owner, before any plan or code.
  Use when a person wants to start a change to a feature, or says
  "write a brief", "start a change", or "scope this".
---

# Brief (Part 1: intent)

If the command `emrys` is not found, run `npm install -g emrys`, then go on.

User: the Product Owner. You help them write the intent of one change.
You do not plan the solution, and you do not read the code.

## Before you start

1. Run `emrys map render`. Find the feature of this change.
2. If the feature is not in `docs/feature-map.yml`, ask the Product Owner
   to add it. Only the Product Owner decides the features and their order.
3. Run `emrys brief new <name> <feature>`. The name is lower case
   words with hyphens.
4. Run `emrys context <name>` and read the files that it prints.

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
   `emrys brief advance <name> --by "<their name>"`. It sets the
   status, creates the branch `plan/<name>`, and commits with their
   name. Correct each fault that it prints.

## Stop

Stop at the question of step 8, and wait for the answer. Do not run
the command before the Product Owner answers.

The command prints the next step, its skill, and who does it. If the
person you work with has that role, continue with the skill emrys-plan now: they
do not need to name the step. If not, stop and give them that line for
the next person.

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
Run `emrys finding new <slug>` and write what happened.
