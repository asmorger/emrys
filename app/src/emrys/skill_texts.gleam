//// The texts of the skills of emrys, by name, in the order of the work.
//// Written by node tools/skills from .agents/skills/<name>/SKILL.md (engine
//// record 0024): do not change this file, change the skill and run the tool.

pub const all = [
  #(
    "emrys-brief",
    "---
name: emrys-brief
description: >
  Write Part 1 of a brief with the Product Owner, before any plan or code.
  Use when a person wants to start a change to a feature, or says
  \"write a brief\", \"start a change\", or \"scope this\".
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

1. Write a draft of \"Why\", \"Done when\", the goals, and the non-goals in
   one pass. Use what you have: the request of the Product Owner, the
   outcome of the feature in the map, and the specifications and records
   that `emrys context` printed. Show the draft, and say which
   lines are your assumptions.
2. Ask the Product Owner to correct or approve the draft. Write a line
   in the brief only after they agree with it. If you cannot draft a
   line from what you have, ask one question for it. Do not guess.
3. \"Done when\" is one sentence that a person can check. If it has \"and\"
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
     each one. One \"yes\" for the whole table is not an answer: an easy
     approval is the risk of a suggested result.
   - Write the source of the row as \"suggested by the agent, accepted
     by <name>, <date>\".
7. Run `emrys brief check <name>` and tell the Product Owner the
   load that it prints: the example rows, the non-goals, and the open
   questions. These are the decisions that they must judge now and
   again at the page of pending specifications. If it warns, propose a
   split.
8. Ask the Product Owner one question: \"Is Part 1 complete? Do you
   propose this brief?\" \"Proposed\" is their decision. On their word, run
   `emrys brief advance <name> --by \"<their name>\"`. Correct each
   fault that it prints. Then tell the Product Owner one plain sentence.
   When the command pushed the brief, say:
   \"The brief is proposed, and the developers can see it.\"
   When it did not push, say:
   \"The brief is proposed and saved on this computer. A developer writes the plan next.\"

## The queue of a feature

Run `emrys map next`. If the feature has another brief in work, the
briefs of the feature need an order. Do this before \"proposed\":

1. Propose the order of the briefs of the feature, with one reason for
   each place: a brief that the others build on, a brief that removes
   the most risk, a brief that is small.
2. Ask the Product Owner: \"Is this the order?\" The order is their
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
`emrys brief drop <name> --by \"<their name>\" --reason \"<their words>\"`.
It deletes the brief, and its commit keeps the person and the reason.
Then do each thing that it names, such as the ticket to close.

A brief with the status \"draft\" has no decision: delete its file. When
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
",
  ),
  #(
    "emrys-plan",
    "---
name: emrys-plan
description: >
  Write Part 2 of a brief: verified facts, stacks, contract changes,
  review triggers, decisions, and risks. Use when a brief has the status \"proposed\" and a developer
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

1. Run `emrys brief next <name>`. The status must be \"proposed\".
2. Run `emrys context <name>` and read the files that it prints.
   Read them now, in this step, also if you remember them from earlier
   work. The list includes the specifications of each feature that
   this feature comes after in the map.

## Steps

1. List each fact that the plan depends on: what exists in the code,
   what a tool can do, what the data contains. For each fact, run a
   command or read a file in this step. Record the command or the file
   and line, and the result, in \"Verified facts\". A fact is something
   that you checked now. It is not something that is probably true,
   and it is not something that you remember. Write \"Read\" only for a
   file that you opened.
   If a fact that the plan needs is the format of a test tool's files,
   its report, or its folder layout, stop and ask the Product Owner
   whether the change belongs to the product or to the engineering
   practice of the team. emrys reads the tests only through an adapter
   (engine records 0009, 0011 and 0019).
2. List each word of the domain that this change gives a new meaning
   (for example \"complete\", when items can stop counting). Search all
   specification files for each word: `emrys spec search \"<word>\"`.
   It reads only specification files, not build output. Each specification that
   uses the old meaning goes in \"Verified facts\", and in the Stacks
   line of its stack. A sentence can go wrong while its rows still
   pass: no gate finds that. The Specify step changes the sentence and
   adds an example that fails under the old meaning.
3. Fill \"Stacks\": one line for each table `[[stacks]]` of
   `emrys.toml`, or Engine and Client when it names none
   (engine record 0020). Each line starts with yes or no, and says which
   specifications of that stack change. `AGENTS.md` and the stack records
   say what each stack is here.
   - Contract: the API between the engine and the client, when the brief
     has this line. Write \"no\" when `contract_compare` in
     `emrys.toml` is not `true`.
4. If \"Contract\" is yes, fill \"Contract changes\": one row for each
   change that you expect to the API. The architect owns this table.

   | Column | What to write |
   | --- | --- |
   | Change | `add`, `remove`, `rename`, or `retype` |
   | Kind | `endpoint`, `request-field`, `response-field`, or `code` (a reason code that the engine returns) |
   | Endpoint | A method and a path: `POST /api/checklists/{id}/items`. For a field or a code, the endpoint that carries it. |
   | Name | Endpoint: `-`. Field: a JSON path, `items[].isTicked`. The name of a list ends in `[]`, also a list of strings: `items[]`, type `string[]`. Code: `checklist.no-items`. |
   | Type | Endpoint: its status codes, `204, 409`. Field: `string`, `number`, `integer`, `boolean` or `object`, with `[]` for a list and `?` for a value that can be absent. Code: its status, `409`. A `remove` row can have `-`. |
   | From | `rename`: the old name. `retype`: the old type. `add` and `remove`: `-`. |

   Count the rows by kind, for example \"3 change(s): 2 add, 1 remove\":
   emrys does not check this table yet (feature contract). A row is **breaking** when it is a remove, a rename or a retype, or
   when it adds a request field that cannot be absent to an endpoint
   that exists. A field of an endpoint that the same table adds breaks
   no client. A breaking row is a review trigger (step 5). If the code needs a change that is not in the
   table, change the table first: it is what the architect approved.
   `emrys brief close` compares the table with the code, also
   when \"Contract\" is no. A row of the kind `code` is not compared:
   the engine specifications assert each reason code.
5. Fill \"Review triggers\". Each line starts with yes or no. A yes
   calls the architect into the review. A brief has no size: these two
   lines say who must look, and the load (step 8) says how much the
   Product Owner must judge.
   - Architecture: yes when the change needs a new record in
     `docs/records/engine` or `docs/records/client`, or changes the
     architecture model (`model_folder` in `emrys.toml`, by
     default `docs/architecture/`). A change of the model needs a
     record too, with the reason of the change: the record is where
     the architect says yes. With yes, write that record now, in the
     planning branch (`emrys record new <engine|client> <name>`),
     with the status proposed. The architect accepts it before
     \"specified\": `emrys brief advance` refuses \"specified\" while
     it is proposed, or while it does not exist. `emrys brief
     close` compares this line with the records that the change
     added, and with the files of the model that it changed.
   - Breaking: yes when \"Contract changes\" has a breaking row.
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
Product Owner: \"This change asks you to judge <n> decisions, and it
<calls / does not call> the architect. Do you accept the plan?\" If you
proposed a split, the Product Owner decides: split, reduce the scope,
or continue.

On their word, run `emrys brief advance <name> --by \"<their name>\"`.
It sets \"accepted\" and commits with their name. Correct each fault.

The command prints the next step, its skill, and who does it. If the
person you work with has that role, continue with the skill emrys-specify now: they
do not need to name the step. If not, stop and give them that line for
the next person.

## When the Product Owner says no

The Product Owner can decide that this change does not continue. That is
a decision, as each status is. Ask for the reason in one sentence. On
their word, run
`emrys brief drop <name> --by \"<their name>\" --reason \"<their words>\"`.
It deletes the brief, and its commit keeps the person and the reason.
Then do each thing that it names, such as the ticket to close.

A brief with the status \"draft\" has no decision: delete its file. When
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
",
  ),
  #(
    "emrys-specify",
    "---
name: emrys-specify
description: >
  Write the executable specifications of a change as stubs, before the
  code, so that the Product Owner can read them. Use when a brief has
  the status \"accepted\".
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

1. Run `emrys brief next <name>`. The status must be \"accepted\".
2. Run `emrys context <name>` and read the files that it prints.
3. Read the stack records for the test tools. They say how this
   repository writes a pending specification in each stack.

## Steps

1. For each stack with \"yes\" in Part 2, write the specifications of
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
   tests, as guidance and not as a limit (engine record 0012). Each row that becomes a test gets its ending at the close, `(test: <name>)`: give the test a name in the form \"condition: result\".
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
   \"## Pending specifications\" of the brief, which the planning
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
specifications: \"Do these specifications say what you want? Is the
brief specified?\" \"Specified\" is their decision, after they read the
stubs.

On their explicit word, run
`emrys brief advance <name> --by \"<their name>\"`. It sets
\"specified\" and commits with their name. Then, with `pull_requests = false`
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
`emrys brief drop <name> --by \"<their name>\" --reason \"<their words>\"`.
It deletes the brief, and its commit keeps the person and the reason.
Then do each thing that it names, such as the ticket to close.

A brief with the status \"draft\" has no decision: delete its file. When
the planning is merged, the command refuses, and names the work to do.

## Do not

- Do not add an example that is not in the brief. If an example is
  missing, ask the Product Owner to add it to Part 1.
- Do not change an expected result to make a specification easier.
- Do not write the same behavior in the two stacks.
- Do not give a client specification a name that its setup does not
  build. If the engine refuses a task that the page does not offer,
  the name says how a person reaches it, for example \"on a stale page\".

## If a step does not work

The process can be wrong. If a command, this skill, or
a test tool does not do what this skill says, run
`emrys finding new <name>` and write what happened.
",
  ),
  #(
    "emrys-implement",
    "---
name: emrys-implement
description: >
  Write the code of a change until its specifications pass. Use when a
  brief with the status \"specified\" is on the main branch.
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
   it from the main branch after the status \"specified\". If you are not
   on it, run `emrys brief advance <name> --by \"<the person>\"`.
   A team can keep one worktree for each feature. A person makes it,
   on the implementation branch of the first brief of the queue:
   `git worktree add <folder> impl/<name>`. After each approval in that
   folder, the command starts the next brief of the queue there, and
   deletes the branches of the brief that merged. Do not make the
   worktree yourself, and do not start an agent in it.
3. Run `emrys context <name>` and read the files that it prints.
   Read them now, also if you remember them from the planning.
4. Verify each row of \"Verified facts\" again against the current main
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
the table \"Contract changes\" of the brief, stop and tell the person:
the architect approved the table, and the architect approves each new
row.

## If a specification must change

A specification can change during the implementation. The team expects
this. But the Product Owner read the sentences and the tables. If you
change a sentence, a table row, or an expected result:

- Make the change small and say why in the commit message.
- When the brief has a line \"Ticket\", write that ticket in the message
  of each commit: \"AB#12\" for Azure Boards, and \"Refs #12\" for GitHub
  Issues. The card of the ticket then shows the commit. Do not write a
  closing keyword, such as \"Closes\", in a commit.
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
",
  ),
  #(
    "emrys-close",
    "---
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
     example: \"an item that does not apply still counts toward the
     limit\". That is behavior, and behavior lives in a specification.
     Find the specification that states it, with an example that fails
     if the behavior changes. End the line with
     `(spec: <name of the specification>)`. The name is the full
     sentence of the specification.
   - **Does a test state it, and no specification?** An edge is a test,
     not a specification. End the line with `(test: <name>)`: the name
     as `emrys spec list <feature> --all` shows it, a test or a
     recorded case. The test must carry the feature id of the brief. If
     the name of the test does not say the condition and the result,
     rename it first, in the form \"condition: result\", and say only what
     the test asserts. If a line about behavior has neither, write the
     specification now.
   - **Would a later brief for this feature be incorrect without the
     reason in this line?** Write a record: `emrys record new
     <level> [id] <name>`. The level is product, a stack such as
     engine or client, area, or feature; the id is the area or the
     feature. End the line with `(record: <path>)`.
   - **If not one of these,** end the line with `(expires)`.
   Do not let a line expire because \"a specification already states
   it\". That is the `spec` ending, and the command checks the name.
   Open the specification, the test or the record, and find the line in
   it, before you write its name: do not name it from memory. An item
   with two statements is two lines, each with its ending.
   A row ends in its last cell, the expected result. A row with the
   source \"difference\" ends the same way.
   An ending can name a sentence that has parentheses: the ending is the
   \"( ... )\" that closes at the end of the line.
2. A record holds one decision or one non-goal, and its reason. It does
   not describe behavior: the specifications do that. It has no status
   of work and no tasks.
3. A non-goal of the Product Owner is their decision. Ask the Product
   Owner before you let one expire or make one a product record.
   An open question is theirs too. Before step 4, ask the Product Owner
   each line of \"Open questions\", one at a time. Write their answer in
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
   compares the table \"Contract changes\" with the code, and deletes the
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

Stop and ask one question: \"Does the architect or the lead developer
approve this implementation?\" On their word, run
`emrys brief advance <name> --by \"<their name>\"`. With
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
record, and commits. It does not change words such as \"engine record
0001\": it warns with the file and the line. Read each such line, and
correct it when it names the record that got the new number.

After the merge, the Product Owner compares the running result with
the \"Done when\" sentence and updates the horizon of the feature in
`docs/feature-map.yml`. Before you ask for \"shipped\", show the output of
`emrys spec list <feature> --all`, with its tests. \"Shipped\" is their decision: type it only on
their explicit word, and name them in the commit.

## Do not

- Do not copy the text of the brief into a record.
- Do not edit a record that has the status \"accepted\". Write a new
  record, and set the old one to \"superseded\" with the path of the new
  one.
- Do not keep the brief \"for reference\". The version history keeps it.

## If a step does not work

The process can be wrong. If a command or this skill
is wrong or unclear, run `emrys finding new <name>` and write what
happened.
",
  ),
  #(
    "emrys-fast-forward",
    "---
name: emrys-fast-forward
description: >
  Draft Part 1, Part 2 and the pending specifications of a new brief in
  one run, for one review by the Product Owner, who gives one word for
  proposed, accepted and specified. Use when the Product Owner says
  \"fast-forward\", or wants the agent to suggest the whole change and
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
   a new brief with the status \"draft\".
3. Run `emrys context <name>` and read the files that it prints.

Start on the main branch, or on the branch that a harness made for its
worktree. Do not commit the brief there, and do not create a branch:
`emrys brief advance` creates the planning branch and makes the commit.

## Steps

1. Write Part 1 as the skill emrys-brief says, in one pass: \"Why\",
   \"Done when\", the goals, the non-goals, and the rows of examples
   with the expected result of each. On this route you write each
   expected result: the Product Owner judges the table as a whole in
   the review. The source of a row that you suggested is \"suggested by
   the agent, accepted in a fast-forward by <name>, <date>\". A row
   that the Product Owner gave keeps their words as its source.
2. Write Part 2 as the skill emrys-plan says: the verified facts, each
   with a command that you run now, the stacks, the review triggers,
   the decisions and the risks. With \"Architecture: yes\", write the
   record now, with the status proposed.
3. Write the pending specifications as the skill emrys-specify says.
   Change each sentence that this change makes wrong.
4. Run `tools/precommit`. Correct each fault.
5. Run `emrys brief check <name>`. It warns \"Part 2 has text at
   draft\". On this route that warning is expected: say so.
6. Run `emrys brief sync <name>` last, after each change of a stub.
   It writes the pending specifications into the brief, where the
   fast-forward of a Product Owner with no tool of a stack finds them
   (engine record 0035). For a Product Owner it refuses: a developer
   runs it.
7. Show the review, in one answer, in this order:
   - Part 1. Mark each line that is your assumption.
   - The rows, each with its expected result and its source.
   - The review triggers, and the record when \"Architecture\" is yes.
   - The load that `emrys brief check` printed.
   - The pending specifications that `emrys spec list <feature> --pending`
     prints, as a list, and each sentence that you changed, with the
     old and the new words.

   - For a feature that has another brief in work: the order of its
     briefs that you propose, with one reason for each place, as the
     skill emrys-brief says in \"The queue of a feature\".

   Say that one word covers the three statuses.

## Stop

End with one question for the Product Owner: \"This change asks you to
judge <n> decisions, and it <calls / does not call> the architect. Do
you take this change to specified?\"

If they correct a line, change it, then Part 2 and the specifications
that it touches. Show the changed parts, and ask again.

On their word, for a feature with another brief in work, first run
`emrys map queue <feature> <name>...` on the main branch, and commit
only the map, with their name in the message. Do this before the
advance: the command refuses on a planning branch.

On their word, run
`emrys brief advance <name> --by \"<their name>\" --fast-forward`.
It checks every status before it changes anything. With a fault, it
changes nothing: correct the fault, show the Product Owner what changed,
and ask again. When it ends at \"specified\", tell the Product Owner one
plain sentence. When the command pushed the brief, say:
\"The brief is specified, and the developers can see it.\"
When it did not push, say:
\"The brief is specified and saved on this computer. A developer writes the code next.\"

With \"Architecture: yes\" and a proposed record, or with a proposed
record of an area, the command stops at \"accepted\" and names the record
and who accepts it: the architect for a record of a stack, the owner of
the area for a record of an area, or the Product Owner when the area has
no owner. Stop, and give that line to that person. After they accept
the record, \"specified\" is again
the word of the Product Owner, with the usual
`emrys brief advance <name> --by \"<their name>\"`.

The command prints the next step, its skill, and who does it. If the
person you work with has that role, continue with the skill
emrys-implement now. If not, stop and give them that line.

## Do not

- Do not run the command before the Product Owner answers the question
  of the review. An agent does not decide a status.
- Do not use this route to accept a record: one word of the Product
  Owner does not accept a record of the architect or of the owner of an
  area.
- Do not fast-forward a brief that has a status after \"draft\": use the
  route step by step.
- Do not start a second agent for a part of this work.

## If a step does not work

The process can be wrong. If a command, this skill, or the template is
wrong or unclear, run `emrys finding new <name>` and write what
happened.
",
  ),
  #(
    "emrys-discover",
    "---
name: emrys-discover
description: >
  Take a request from a discovery note to its candidates, and the
  candidates that the Product Owner chooses into the Feature Map. Use
  when a person brings a request that is not a feature of the map yet,
  or when a discovery note waits in `emrys discovery list`.
---

# Discover (from a request to the features of the map)

If the command `emrys` is not found, install it, then go on: on macOS or Linux, `curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh`; on Windows, in PowerShell, `irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex`; with Node, `npm install -g emrys`. The script names where it put `emrys`: run it from there until a new terminal window opens.

Before your first command of emrys, run `emrys help --agent` and read it. Do not guess a command or an option: each one is in that list.

User: the Product Owner, and the person who asked. A discovery note is
not a requirement. A candidate is not a requirement before it is a
feature of the map with a brief.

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

1. Run `emrys discovery list`. If the request has no note, run
   `emrys discovery new <name>`, and write the request in the words of
   the person who asked, with their name and the date. A note with no
   table of candidates is an inbox item: that is a correct state.
2. Run `emrys map list`, and read `docs/feature-map.yml`: its areas,
   and the features that exist.

## Steps

1. Write the candidates in the table \"## Candidates\" of the note: one
   row for each thing that the request could become. A candidate has a
   name, a draft outcome, a source, its open questions, and an empty
   ending. A candidate has no id: split, merge or rename a candidate
   with an edit of the note.
2. For each candidate, look for a feature of the map with the same
   outcome. Write it in the open questions of the candidate.
3. Run `emrys check`. Correct each fault of the note.

## Stop

When the note has its candidates, stop, and ask the Product Owner one
question: \"Which candidates enter the map?\"

An agent does not decide it. A candidate that waits keeps no ending.

## On the word of the Product Owner

For each candidate that the Product Owner lets enter:

1. Propose an id, lower case words with hyphens, and an area of the map.
   Wait for the agreement of the Product Owner.
2. If the map has a feature for this candidate already, write no second
   feature. Ask the Product Owner: is this that feature, or a new
   feature with another name? For the same feature, the ending is
   `feature <id>` of that feature, and the map does not change.
3. Otherwise, write the feature in `docs/feature-map.yml`: the id, a
   name, the outcome of the candidate, the area, the horizon `later`,
   and no `after`. The Product Owner sets the order later.
4. Write the ending `feature <id>` in the row of the candidate.
5. Run `emrys map check`. Correct each fault.
6. Commit the map and the note, with the name of the Product Owner in
   the message.

For a candidate that the Product Owner drops, write the ending
`dropped: <their reason>`. A candidate that waits keeps no ending.

When each candidate has an ending, the note has expired: `emrys check`
warns. Delete the note in its own commit: the map and the history of
git keep what it decided.

## Do not

- Do not give a candidate an id before it enters the map.
- Do not write a brief here. A feature of the map starts a brief with
  the skill emrys-brief.
- Do not set a horizon other than `later`, or an `after`: the order is
  the decision of the Product Owner.

## If a step does not work

The process can be wrong. If a command or this skill
is wrong or unclear, run `emrys finding new <name>` and write what
happened.
",
  ),
  #(
    "emrys-survey",
    "---
name: emrys-survey
description: >
  Write the survey of an upstream source: its shape, and what in it can
  serve as a statement, an identifier, a group and a mark. Use when a
  team has a source of requirements with a structure, such as JSON
  files, and must plan how to take it in.
---

# Survey (the shape of an upstream source)

If the command `emrys` is not found, install it, then go on: on macOS or Linux, `curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh`; on Windows, in PowerShell, `irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex`; with Node, `npm install -g emrys`. The script names where it put `emrys`: run it from there until a new terminal window opens.

Before your first command of emrys, run `emrys help --agent` and read it. Do not guess a command or an option: each one is in that list.

User: the person who knows the source. A survey is not a requirement.
It says what a source holds, so that a team can plan the intake.

## Write in Simplified Technical English

Write each text of the process in ASD-STE100, Simplified Technical English, Issue 9. This includes a brief, a record, a finding, a discovery note and an answer to the person.

- Write at most 20 words in a sentence of a procedure, and at most 25 words in a description.
- Write one instruction in a sentence.
- Use the active voice.
- Write one topic in a paragraph.
- Give each word one meaning. A technical name that the project defines is allowed.

`emrys brief check` warns about each sentence of Part 1 with more than 25 words. Make that sentence shorter.

## Before you start

1. Ask the person where the source is, and what the team uses it for.
2. Read a part of the source, to learn its form: the files, the
   records and the fields.
3. Look for a structure: records with fields, in files such as JSON,
   YAML, XML or CSV.

## A source with no structure

A source with no structure, such as a page of prose, gets no survey.

Write no survey for it. Tell the person that the source has no structure to survey.
A request in prose belongs in a discovery note: run `emrys discovery new <name>`, then use the skill emrys-discover.

## Count the whole source

A source can be too large for you to read whole. A count must be exact
also then.

Count the whole source with a script. Do not estimate a count from a part of the source.
Write in the survey how you made each count, so that a person can run it again.

## Steps

1. Write the survey in `docs/surveys/<source>.md`. The name is lower
   case words with hyphens.
2. Write the section \"## The source\": where it is, the date of today,
   its files and their count, and the count of the records.
3. Write the section \"## The shape\": the nesting of a record, and each
   field with its type and how often it is present.
4. Write the section \"## The fields\", with the rules below.
5. Write the section \"## What the intake can use\". Name the field that
   holds a statement, the field that identifies it, the groups of the
   statements, and the marks. Give the reason for each. If you are not
   sure, write it in the section \"## Open questions\".
6. Write the section \"## How each count was made\".

## The rules of a field

Show real values where they explain the shape.

- A field with 20 different values or fewer is a closed set. Name each value of the field, with its count.
- For a field of free text, give its type, its shortest length and its longest length. Give three samples: the shortest value, the longest value, and one of a common length.
- For an identifier field, give the form of the identifier, with two samples. Say whether each value is unique. Name each field that refers to it.
- When the keys of an object are data, such as the names of modules, and not names of fields, say so, and give their count. Treat the keys as one field, with the rules of this list.
- For each other field, give its type and two samples.

## Stop

When the survey is written, stop, and ask the person one question: \"Is this survey correct?\"

The person who answers is the one who knows the source. Correct the
survey with their words, and ask again.

Do not start the ledger of the statements or the adapter of the source. Each one is other work.

A survey is temporary, as a discovery note is. A person deletes it when
the ledger of the statements of that source exists. The version history
keeps it.

## Do not

- Do not copy the whole source into the survey.
- Do not judge the quality of the requirements.
- Do not read the source code of a legacy system for a survey.
- Do not propose a feature or a brief here. A request starts with the
  skill emrys-discover.

## If a step does not work

The process can be wrong. If a command or this skill
is wrong or unclear, run `emrys finding new <name>` and write what
happened.
",
  ),
  #(
    "emrys-recover",
    "---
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

1. Run `emrys discovery new recover-<part>`. Write the request: \"Recover
   the features of <part>\", with the name of the person and the date.
2. Read the code and the tests of the part, and only of the part.
3. Write a candidate in the table \"## Candidates\" for each feature of the
   part. The source of a candidate is its files. Leave the ending empty.
4. For each candidate, look for a feature of the map with the same
   outcome. If one exists, name that feature in the open questions of
   the candidate. Write no second feature.
5. Below the table, write a section \"## Sentences\", with a heading for
   each candidate. Under it, write each specification sentence that
   the code does now, in the words of the domain, with its values.
6. Give each sentence its evidence: the test that checks it now, or
   \"no test\". Name the file and the line of the code.
7. If the note has more sentences than `po_load_limit` in
   `emrys.toml`, propose a smaller part to the person.
8. Run `emrys check`. Correct each fault of the note.

## Stop

When the note is written, stop. Ask the Product Owner one question:
\"Which candidates enter the map, and is each sentence what the code must do?\"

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
no specification. Mark it \"defect: <reason>\" in the note. Tell the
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
Do not set the horizon: \"shipped\" is their decision.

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
",
  ),
]

/// The names that a version of emrys shipped, and that this version no longer
/// has (engine record 0043).
pub const retired: List(String) = []
