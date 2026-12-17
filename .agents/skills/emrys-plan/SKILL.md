---
name: emrys-plan
description: >
  Write Part 2 of a brief: verified facts, stacks, contract changes,
  review triggers, decisions, and risks. Use when a brief has the status "proposed" and a developer
  wants to plan it.
---

# Plan (Part 2: proof that the change is possible)

If the command `emrys` is not found, install it, then go on: on macOS or Linux, `curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh`; on Windows, in PowerShell, `irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex`; with Node, `npm install -g emrys`. The script names where it put `emrys`: run it from there until a new terminal window opens.

Before your first command of emrys, run `emrys help --agent` and read it. Do not guess a command or an option: each one is in that list.

User: a developer or an architect. Part 1 belongs to the Product Owner.
If Part 1 has a problem or a gap, tell the Product Owner and propose a
change. Write it in Part 1 only with their words or agreement, with the
source and date. Then continue.

## Write in Simplified Technical English

Write each text of the process in ASD-STE100, Simplified Technical English, Issue 9. This includes a brief, a record, a finding, a discovery note and an answer to the person.

- Write at most 20 words in a sentence of a procedure, and at most 25 words in a description.
- Write one instruction in a sentence.
- Use the active voice.
- Write one topic in a paragraph.
- Give each word one meaning. A technical name that the project defines is allowed.

`emrys brief check` warns about each sentence of Part 1 with more than 25 words. Make that sentence shorter.

## Before you start

1. Run `emrys brief next <name>`. The status must be "proposed".
2. Run `emrys context <name>` and read the files that it prints.
   Read them now, in this step, also if you remember them from earlier
   work. The list includes the specifications of each feature that
   this feature comes after in the map.

## Steps

1. List each fact that the plan depends on: what exists in the code,
   what a tool can do, what the data contains. For each fact, run a
   command or read a file in this step. Record the command or the file
   and line, and the result, in "Verified facts". A fact is something
   that you checked now. It is not something that is probably true,
   and it is not something that you remember. Write "Read" only for a
   file that you opened.
   If a fact that the plan needs is the format of a test tool's files,
   its report, or its folder layout, stop and ask the Product Owner
   whether the change belongs to the product or to the engineering
   practice of the team. emrys reads the tests only through an adapter
   (engine records 0009, 0011 and 0019).
2. List each word of the domain that this change gives a new meaning
   (for example "complete", when items can stop counting). Search all
   specification files for each word: `emrys spec search "<word>"`.
   It reads only specification files, not build output. Each specification that
   uses the old meaning goes in "Verified facts", and in the Stacks
   line of its stack. A sentence can go wrong while its rows still
   pass: no gate finds that. The Specify step changes the sentence and
   adds an example that fails under the old meaning.
3. Fill "Stacks": one line for each stack that `STACKS` in
   `tools/settings.env` names, or Engine and Client when it names none
   (engine record 0020). Each line starts with yes or no, and says which
   specifications of that stack change. `AGENTS.md` and the stack records
   say what each stack is here.
   - Contract: the API between the engine and the client, when the brief
     has this line. Write "no" when `CONTRACT_COMPARE` in
     `tools/settings.env` is "no".
4. If "Contract" is yes, fill "Contract changes": one row for each
   change that you expect to the API. The architect owns this table.

   | Column | What to write |
   | --- | --- |
   | Change | `add`, `remove`, `rename`, or `retype` |
   | Kind | `endpoint`, `request-field`, `response-field`, or `code` (a reason code that the engine returns) |
   | Endpoint | A method and a path: `POST /api/checklists/{id}/items`. For a field or a code, the endpoint that carries it. |
   | Name | Endpoint: `-`. Field: a JSON path, `items[].isTicked`. The name of a list ends in `[]`, also a list of strings: `items[]`, type `string[]`. Code: `checklist.no-items`. |
   | Type | Endpoint: its status codes, `204, 409`. Field: `string`, `number`, `integer`, `boolean` or `object`, with `[]` for a list and `?` for a value that can be absent. Code: its status, `409`. A `remove` row can have `-`. |
   | From | `rename`: the old name. `retype`: the old type. `add` and `remove`: `-`. |

   Count the rows by kind, for example "3 change(s): 2 add, 1 remove":
   emrys does not check this table yet (feature contract). A row is **breaking** when it is a remove, a rename or a retype, or
   when it adds a request field that cannot be absent to an endpoint
   that exists. A field of an endpoint that the same table adds breaks
   no client. A breaking row is a review trigger (step 5). If the code needs a change that is not in the
   table, change the table first: it is what the architect approved.
   `emrys brief close` compares the table with the code, also
   when "Contract" is no. A row of the kind `code` is not compared:
   the engine specifications assert each reason code.
5. Fill "Review triggers". Each line starts with yes or no. A yes
   calls the architect into the review. A brief has no size: these two
   lines say who must look, and the load (step 8) says how much the
   Product Owner must judge.
   - Architecture: yes when the change needs a new record in
     `docs/records/engine` or `docs/records/client`, or changes the
     architecture model (`MODEL_DIR` in `tools/settings.env`, by
     default `docs/architecture/`). A change of the model needs a
     record too, with the reason of the change: the record is where
     the architect says yes. With yes, write that record now, in the
     planning branch (`emrys record new <engine|client> <name>`),
     with the status proposed. The architect accepts it before
     "specified": `emrys brief advance` refuses "specified" while
     it is proposed, or while it does not exist. `emrys brief
     close` compares this line with the records that the change
     added, and with the files of the model that it changed.
   - Breaking: yes when "Contract changes" has a breaking row.
     `emrys brief check` compares this line with the table.
6. Write each decision in one line, with its reason. Write no ending:
   the skill emrys-close adds it.
7. Write each risk with its control.
8. Run `emrys brief check <name>`. It prints the Product Owner's
   load: the example rows, the non-goals, and the open questions that
   they must judge. If it warns that the load is above the limit, or if
   the plan shows that the brief holds more than one change, propose a
   split.

## Stop

Stop and show Part 2 to the person. End with one question for the
Product Owner: "This change asks you to judge <n> decisions, and it
<calls / does not call> the architect. Do you accept the plan?" If you
proposed a split, the Product Owner decides: split, reduce the scope,
or continue.

On their word, run `emrys brief advance <name> --by "<their name>"`.
It sets "accepted" and commits with their name. Correct each fault.

The command prints the next step, its skill, and who does it. If the
person you work with has that role, continue with the skill emrys-specify now: they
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

- Do not write code or specifications in this step.
- Do not record a fact without a command or a file reference.
- Do not write a list of tasks in the brief.
- Do not change Part 1 without the Product Owner's words or agreement.

## If a step does not work

The process can be wrong. If a command, this skill, or
the template is wrong or unclear, run `emrys finding new <name>`
and write what happened.
