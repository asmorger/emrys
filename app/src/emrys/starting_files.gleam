//// The texts that emrys init writes into a new root. Written by node
//// tools/starting-files from templates/ and tools/settings.env (engine record
//// 0030): do not change this file, change the files and run the tool.

/// docs/feature-map.yml, with no feature.
pub const map =
  "# The Feature Map: what we build, and in which order. Each feature has an id, a name, an
# outcome, a horizon (now, next, later or shipped), and the ids of the features that it comes
# after. emrys map check says what is wrong.
features: []
"

/// templates/brief.md
pub const brief =
  "# Brief: <short name of the change>

Status: draft
Feature: <id from docs/feature-map.yml, or none>
Opened: <YYYY-MM-DD>

<!-- PART 1: INTENT. Owner: Product Owner. Anybody may propose a change at any status. Write it only with the Product Owner's words or agreement, with source and date. -->

## Why
<One or two sentences. The problem, and why now.>

## Done when
<One sentence that a person can check and that is true only when the work is complete.>

## Goals
- <What this change does. Write no ending here: the skill emrys-close adds it.>

## Non-goals
- <What this change does not do. At least one item. Write no ending here: the skill emrys-close adds it.>

## Examples from the domain
<Real input and expected output, as rows. Give the source of each row. If the agent suggested a result at the Product Owner's request, the source says so: \"suggested by the agent, accepted by <name>, <date>\". Do not write Given / When / Then here. Write no ending here: the skill emrys-close adds it at the end of the expected result.>

| Source | Input | Expected result |
|--------|-------|-----------------|

## Open questions
- <Only questions that can wait and that do not change the approach. Delete this section if there are none. Write no ending here: the skill emrys-close adds it, with the answer of the Product Owner.>

<!-- PART 2: PLAN. Owner: developer. It follows each change to Part 1. -->

## Verified facts
<Each fact that the plan depends on. Run a command or read a file for each one, in this step. Quote the command, or the file and lines.>

| Fact | How it was checked | Result |
|------|--------------------|--------|

## Stacks
- Engine: <yes or no. Which specifications change.>
- Contract: <yes or no. Which endpoints or types change.>
- Client: <yes or no. Which specifications change.>

## Review triggers
<A yes calls the architect into the review. `emrys brief check` compares these lines with the table and the records.>
- Architecture: <yes or no. Yes when the change needs a new record of a stack, in docs/records/<stack>, or changes the architecture model (`MODEL_DIR` in `tools/settings.env`). A change of the model needs a record too: the reason of the change. Write that record now, as proposed: the architect accepts it before \"specified\".>
- Breaking: <yes or no. Yes when a row of \"Contract changes\" is breaking: a remove, a rename, a retype, or a new request field that cannot be absent on an endpoint that exists.>

## Contract changes
<Owner: architect. One row for each change that you expect to the API that the line \"Contract\" of \"## Stacks\" names. No rows when \"Contract\" is no. The columns are explained in the skill emrys-plan.>

| Change | Kind | Endpoint | Name | Type | From |
|--------|------|----------|------|------|------|

## Decisions
- <Decision and its reason, in one line. Write no ending here: the skill emrys-close adds it.>

## Risks
- <Risk> -> <control>
"

/// templates/record.md
pub const record =
  "# 0000. <title: the decision or the non-goal, in a few words>

Status: proposed
Date: <YYYY-MM-DD>
Level: <product, a stack such as engine or client, area, or feature>
Feature: <feature id. Only for a record at the feature level.>
Area: <area id. Only for a record at the area level.>
Superseded by:

## Decision or non-goal
<One decision, or one thing that the product or the feature does not do. Two or three sentences.>

## Reason
<Why. What was the situation, and which alternatives did the team reject?>

## Consequences
<What is now easier, and what is now harder.>
"

/// templates/finding.md
pub const finding =
  "# Finding: <what happened, in a few words>

Date: <YYYY-MM-DD>
Found by: <person or agent, and the harness>
During: <increment and step, for example: increment 1, skill emrys-plan>
About: <one of: command, skill, template, rule, guidance, test tool, other>
Status: open

## What happened
<What you tried, and what occurred. Give the command and its output if there is one.>

## What you expected
<What the guidance or the tool said would occur.>

## What you did then
<Stopped, used an alternative, or corrected the process. If you changed a skill, a template or a rule, name the file.>

## Proposed change to the design
<The change to a command, a skill, a template, or a rule that would prevent this. Write \"none\" if this is only an observation.>
"

/// tools/settings.env, with each setting and no value.
pub const settings =
  "# Settings of the emrys commands. The team changes these values; the commands read them.

# The largest number of features that can have the horizon \"now\".
# NOW_LIMIT=

# The Product Owner's load of a brief: its example rows, non-goals, and open questions. Above
# this number, \"emrys brief check\" warns and the agent proposes a split.
# PO_LOAD_LIMIT=

# \"yes\" when each brief must have a line \"Ticket: AB#<number>\" from the status \"proposed\".
# REQUIRE_TICKET=

# The names of the trackers of the briefs, separated by spaces, for example 'ado beads'. With no
# value, a brief has no tracker. A tracker <name> gives the command of its adapter in
# <NAME>_TRACKER, in capitals, \"_\" for \"-\", with the rules of an adapter below. From the status
# \"proposed\", a brief has one line \"Tracker <name>: <link>\" for each tracker. emrys adds
# \"check <link>\" to the command when it checks the brief, and \"done <link>\" when it closes it, and
# reads only whether the command ends with a fault. emrys writes nothing to a tracker.
# TRACKERS=

# The names of the stacks, separated by spaces. With no value, they are engine and client. A
# stack <name> gives its settings with its name in capitals, \"_\" for \"-\": <NAME>_DIR,
# <NAME>_SPEC_FILES, <NAME>_FEATURE_ID and <NAME>_ADAPTER. Its records are in
# docs/records/<name>, and a brief has a Stacks line for it.
# STACKS='engine client'
# The stack whose adapter gives the page of the tests. With no value, the first stack.
# TESTS_STACK=engine

# The folder of each stack, from the repository root.
# ENGINE_DIR=
# CLIENT_DIR=

# The file name pattern of a specification file in each stack. \"emrys check\" confirms that
# each one carries a feature id of the map, and \"emrys context\" lists them by feature.
# ENGINE_SPEC_FILES=
# CLIENT_SPEC_FILES=

# The form of the feature id in a specification file of each stack, with the mark {id} for the
# id. With no {id}, the id follows the form. With no value, the form is feature(\"{id}\".
# \"emrys check\" and \"emrys context\" read it. A \"(test: <name>)\" ending of a brief is checked
# against the full page of the feature, from the engine adapter.
# ENGINE_FEATURE_ID=
# CLIENT_FEATURE_ID=

# The command of the test adapter of each stack. emrys adds \"results <feature>\" or
# \"render <feature> pending|all\" to it, and starts it from the repository root with no shell.
# A word cannot have a space in it.
# ENGINE_ADAPTER=
# CLIENT_ADAPTER=

# The command of the gate, for \"emrys ready\". The rules of the adapters apply.
# GATE=

# \"yes\" when the briefs have a line \"Contract\" and a table \"Contract changes\". emrys does not
# compare the table with the code yet (feature contract): with \"yes\", \"emrys brief close\" stops.
# CONTRACT_COMPARE=

# \"no\": \"emrys brief advance\" merges the planning branch and the implementation branch into main,
# because the word of the person is the approval. \"yes\": it stops and names the pull request to open.
# PULL_REQUESTS=

# A folder of branches for the briefs of this root, for a repository with more than one root of
# emrys: with 'samples/demo', \"emrys brief advance\" names the branches samples/demo/plan/<name>
# and samples/demo/impl/<name>. A \"/\" at its end is ignored. With no value, plan/<name> and
# impl/<name>. It is a folder: no branch can have its name.
# BRANCH_PREFIX=

# The folder of the architecture model. \"emrys brief close\" asks for \"Architecture: yes\"
# when a change modifies a file there.
# MODEL_DIR=
"
