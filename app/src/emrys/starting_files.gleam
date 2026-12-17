//// The texts that emrys init writes into a new root. Written by node
//// tools/starting-files from templates/ (engine record 0030): do not change this file, change the files and run the tool.

/// docs/feature-map.yml, with no feature.
pub const map =
  "# The Feature Map: what we build, and in which order. Each feature has an id, a name, an
# outcome, a horizon (now, next, later, shipped, built or dropped), and the ids of the
# features that it comes after. emrys map check says what is wrong.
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
- Architecture: <yes or no. Yes when the change needs a new record of a stack, in docs/records/<stack>, or changes the architecture model (`model_folder` in `emrys.toml`). A change of the model needs a record too: the reason of the change. Write that record now, as proposed: the architect accepts it before \"specified\".>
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

/// templates/discovery.md
pub const discovery =
  "# Discovery: <the request, in a few words>

Opened: <YYYY-MM-DD>
Asked by: <the person who asked, and where>
Expires: when each candidate has an ending. This note is not a
requirement: a candidate is not one before it is a feature of the map
with a brief. A person decides each candidate.

## The request
<The request, in the words of the person who asked. With no table of candidates below, this note is an inbox item: nobody has worked it yet.>

## Candidates
<!-- One row for each candidate. A candidate has a name and no id: it can split, merge or change its name with an edit of this note. The Ending is \"feature <id>\" when it entered the map, \"dropped: <reason>\", or empty while it waits. emrys check reads the first and the last cell. -->

| Candidate | Outcome | Source | Open questions | Ending |
|-----------|---------|--------|----------------|--------|
"

/// templates/foundation-stack.md
pub const foundation_stack =
  "# Foundation: the standards of the stack <stack>

The tasks of the foundation that each project of this stack completes
before its first brief. This checklist is not a requirement of a
feature: a person supplies the foundation, and the architect owns it.
`emrys ready` reads the ending of each item.

## Items
<!-- One row for each item. Change the items to the standards of your team, and delete an item that this stack does not have. The Ending is \"record <level> <number>\" when a record holds the decision, \"done: <where>\", \"not needed: <reason>\", \"later: <reason>\", or empty while it is to do. -->

| Item | Ending |
|------|--------|
| Authentication and authorization | |
| Secrets and configuration | |
| Input validation and error handling | |
| Logging, metrics and tracing | |
| Performance budget | |
| Dependencies: pinned and scanned | |
| Build and deployment | |
"

/// templates/foundation-project.md
pub const foundation_project =
  "# Foundation: the layers of the project

The tasks of the foundation that this project completes before its
first brief: what the project needs, whatever its stacks. This
checklist is not a requirement of a feature: a person supplies the
foundation, and the architect owns it. `emrys ready` reads the ending
of each item.

## Items
<!-- One row for each item. Delete an item that this project does not have. The Ending is \"record <level> <number>\" when a record holds the decision, \"done: <where>\", \"not needed: <reason>\", \"later: <reason>\", or empty while it is to do. -->

| Item | Ending |
|------|--------|
| Personal and regulated data | |
| Compliance and legal requirements | |
| People and their roles | |
| Environments, and who deploys to each | |
| Availability, backup and recovery | |
| Expected load | |
| Systems outside the project | |
| Accessibility and supported devices | |
"

/// templates/report.html
pub const report =
  "<!DOCTYPE html>
<html lang=\"en\">
<head>
<meta charset=\"utf-8\">
<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">
<title><!-- emrys:title --></title>
<!-- emrys:commit -->
<style>
  :root {
    --purple: #5B4BB7;
    --gold: #C8902E;
    --ink: #1d1b26;
    --muted: #666277;
    --line: #e3e0ee;
    --paper: #ffffff;
    --wash: #f6f5fb;
    --warn-wash: #fbf4e6;
  }
  @media (prefers-color-scheme: dark) {
    :root {
      --purple: #a99cf0;
      --gold: #e0b060;
      --ink: #ecebf3;
      --muted: #a09cb3;
      --line: #35324a;
      --paper: #17161f;
      --wash: #201e2c;
      --warn-wash: #2b2518;
    }
  }
  * { box-sizing: border-box; }
  body {
    margin: 0;
    background: var(--paper);
    color: var(--ink);
    font: 16px/1.55 system-ui, -apple-system, \"Segoe UI\", Roboto, sans-serif;
  }
  main { max-width: 860px; margin: 0 auto; padding: 40px 24px 64px; }
  header { border-bottom: 3px solid var(--purple); padding-bottom: 16px; margin-bottom: 8px; }
  .eyebrow { color: var(--gold); font-size: 13px; font-weight: 700; letter-spacing: .08em; text-transform: uppercase; }
  h1 { font-size: 30px; line-height: 1.2; margin: 6px 0 6px; }
  .meta { color: var(--muted); font-size: 14px; margin: 0; }
  h2 { font-size: 19px; margin: 36px 0 10px; color: var(--purple); }
  h2 .n { color: var(--gold); margin-right: 6px; }
  p { margin: 10px 0; }
  ul { margin: 8px 0; padding-left: 22px; }
  li { margin: 3px 0; }
  code { font: 14px ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; background: var(--wash); padding: 1px 5px; border-radius: 4px; }
  table { width: 100%; border-collapse: collapse; margin: 10px 0; font-size: 15px; }
  th, td { text-align: left; padding: 9px 12px; border-bottom: 1px solid var(--line); vertical-align: top; }
  th { font-size: 12px; letter-spacing: .06em; text-transform: uppercase; color: var(--muted); font-weight: 600; }
  td.num, th.num { text-align: right; white-space: nowrap; font-variant-numeric: tabular-nums; }
  .since { white-space: nowrap; color: var(--muted); }


  .waiting { background: var(--warn-wash); border-left: 4px solid var(--gold); border-radius: 0 10px 10px 0; padding: 4px 18px 12px; margin-top: 28px; }
  .waiting h2 { margin-top: 16px; color: var(--ink); }
  .waiting td, .waiting th { border-bottom-color: color-mix(in srgb, var(--gold) 30%, transparent); }
  .note { color: var(--muted); font-size: 14px; }

  .pill { display: inline-block; font-size: 12px; font-weight: 600; padding: 2px 9px; border-radius: 999px; background: color-mix(in srgb, var(--purple) 14%, transparent); color: var(--purple); white-space: nowrap; }

  .cols { display: grid; grid-template-columns: 1fr 1fr; gap: 4px 28px; }
  .cols ul { margin: 0; }


  footer { margin-top: 44px; padding-top: 14px; border-top: 1px solid var(--line); color: var(--muted); font-size: 13px; }

  @media (max-width: 640px) {
    .cols { grid-template-columns: 1fr; }
    h1 { font-size: 24px; }
  }
  @media print {
    main { padding: 0; max-width: none; }
    h2, table, .waiting { break-inside: avoid; }
  }
</style>
</head>
<body>
<!-- The frame of a cycle report. emrys report cycle puts each section in place of its
     mark, \"emrys:<section>\" in a comment. Change the style as you like. Remove a section
     with its mark to leave it out. -->
<main>
  <header>
    <div class=\"eyebrow\">Cycle report</div>
    <h1><!-- emrys:title --></h1>
    <p class=\"meta\"><!-- emrys:period --></p>
  </header>

  <section class=\"waiting\">
    <h2>Waiting for a person</h2>
    <!-- emrys:waiting -->
  </section>

  <section>
    <h2>Shipped</h2>
    <!-- emrys:shipped -->
  </section>

  <section>
    <h2>Decisions of the Product Owner</h2>
    <!-- emrys:decisions -->
  </section>

  <section>
    <h2>In work</h2>
    <!-- emrys:in-work -->
  </section>

  <section>
    <h2>Next</h2>
    <!-- emrys:next -->
  </section>

  <footer>Made by emrys from the history of git and the files of the repository.</footer>
</main>
</body>
</html>
"

/// emrys.toml, with each setting and no value.
pub const settings =
  "# The settings of emrys. The team changes these values, and the commands read them.
#
# To give a setting a value, remove the \"#\" before its name, and write the value after \"=\". A
# text is in quotes, a number is not, and a setting for yes or no is true or false. Keep each
# setting above the first table \"[[...]]\": a line below a table belongs to that table.

# A number: the largest number of features that can have the horizon \"now\".
# now_limit =

# A number: the Product Owner's load of a brief, which is its example rows, non-goals, and open
# questions. Above it, \"emrys brief check\" warns and the agent proposes a split.
# po_load_limit =

# A number: the largest number of briefs in the folder of the briefs. Above it, a brief that is
# not specified cannot get a status. With no value, there is no limit.
# brief_limit =

# true when each brief must have a line \"Ticket: AB#<number>\" from the status \"proposed\".
# require_ticket =

# The ticket system of the team: \"azure-boards\" or \"github-issues\". It gives the form of a
# ticket: \"AB#<number>\" for Azure Boards, and \"#<number>\" for GitHub Issues. With no value, it is
# \"azure-boards\". For GitHub Issues, the step of a planning pull request names the ticket alone,
# the step of an implementation pull request names \"Closes\" and the ticket, and a commit of a
# decision names \"Refs\" and the ticket. In the map, write a ticket of GitHub in quotes:
# ticket: \"#12\".
# ticket_system =

# true, with ticket_system = \"github-issues\": \"emrys brief advance\" creates the issue of a brief
# that has no line \"Ticket\", with the program gh, and writes the line \"Ticket: #<number>\" into the
# brief. When gh fails, the decision stays, and the next decision tries again. \"emrys ready\" then
# checks that gh is installed and signed in. With no value, emrys does not start gh.
# create_tickets =

# A status of an issue of GitHub, such as \"In progress\", with create_tickets = true: emrys sets it
# on each issue that it creates, in the same decision. A new issue of GitHub starts at \"Backlog\".
# When gh does not set it, the decision stays, and emrys names the status to set by hand. The
# status of an issue is a public preview of GitHub. With no value, emrys sets no status.
# first_ticket_status =

# The state that a merge gives the ticket of a brief, for a board of Azure Boards. For GitHub
# Issues, these two settings are not read. With a value,
# the step of a pull request names the words for its description, such as \"Active AB#12\": the
# merge of the pull request then moves the ticket \"Ticket: AB#12\" of the brief to that state.
# With no value, the words are the ticket only. A start: Active and Resolved for the process
# Agile, Committed and Done for the process Scrum.
# planning_ticket_state =
# implementation_ticket_state =

# The command of the gate, for \"emrys ready\". emrys starts it from the repository root with no
# shell. A word cannot have a space in it.
# gate =

# true when the briefs have a line \"Contract\" and a table \"Contract changes\". emrys does not
# compare the table with the code yet (feature contract): with true, \"emrys brief close\" stops.
# contract_compare =

# false: \"emrys brief advance\" merges the planning branch and the implementation branch into main,
# because the word of the person is the approval. true: it stops and names the pull request to open.
# pull_requests =

# true, with pull_requests = true: the step of a decision names a draft pull request when a planning
# starts, and when an implementation has its first commit. At \"specified\" and at the approval, the
# step says to mark the pull request ready for review. emrys opens no pull request: a person or
# their agent does. The branch must be on the host: hand_off pushes it. Not each plan of a host
# has draft pull requests. With no value, the steps name a pull request only at its end.
# draft_pull_requests =

# true: \"emrys brief advance\" pushes each branch that it committed to or merged into, to the remote
# of main (git config branch.main.remote), so that the developers find a brief that a Product Owner
# decided. It never forces a push. A push that fails is a warning, and the decision stays.
# \"emrys brief next\" fetches that remote for a brief that is not in the files of the current branch.
# With no value, emrys pushes nothing.
# hand_off =

# A folder of branches for the briefs of this root, for a repository with more than one root of
# emrys: with \"samples/demo\", \"emrys brief advance\" names the branches samples/demo/plan/<name>
# and samples/demo/impl/<name>. A \"/\" at its end is ignored. With no value, plan/<name> and
# impl/<name>. It is a folder: no branch can have its name.
# branch_prefix =

# The folder of the architecture model. \"emrys brief close\" asks for \"Architecture: yes\"
# when a change modifies a file there.
# model_folder =

# The stack whose adapter gives the page of the tests. With no value, the first stack.
# tests_stack =

# The folders of emrys, when they are not at the root: each one is a path from the root. With no
# value, they are docs, templates and tools.
# [paths]
# docs =
# templates =
# tools =

# One table for each stack, in their order. With no table, the stacks are engine and client. The
# records of a stack are in docs/records/<name>, and a brief has a Stacks line for it. \"emrys stack
# new <name> <template>\" writes the table for a known test tool.
#
# folder: the folder of the specification files, from the repository root.
# spec_files: the file name pattern of a specification file. \"emrys check\" confirms that each one
#   carries a feature id of the map, and \"emrys context\" lists them by feature.
# feature_id: the form of the feature id in a specification file, with the mark {id} for the id.
#   With no {id}, the id follows the form. With no value, the form is feature(\"{id}\".
# adapter: the command of the test adapter. emrys adds \"results <feature>\" or \"render <feature>
#   pending|all\" to it, and starts it from the repository root with no shell. A word cannot have a
#   space in it. A \"(test: <name>)\" ending of a brief is checked against its full page.
# install: the command that installs the tools of the stack, with the rules of the adapter.
#   \"emrys stack install <name>\" runs it, and \"emrys ready\" names it when the adapter or the gate
#   fails. A stack can leave it out.
# root: the folder from the repository root where emrys starts the adapter and the install command.
#   With no value, the repository root.
# [[stacks]]
# name =
# folder =
# spec_files =
# feature_id =
# adapter =
# install =
# root =

# One table for each tracker of the briefs, such as beads. With no table, a brief has no tracker.
# From the status \"proposed\", a brief has one line \"Tracker <name>: <link>\" for each tracker. emrys
# adds \"check <link>\" to the command when it checks the brief, and \"done <link>\" when it closes it,
# and reads only whether the command ends with a fault. emrys writes nothing to a tracker.
# [[trackers]]
# name =
# command =
"

/// AGENTS.md, which names the instructions that emrys prints.
pub const agents =
  "# Agent instructions

<!-- emrys:start -->
<!-- emrys writes this section again: run \"emrys agents sync\". Write your own text outside it. -->
## emrys

This repository uses emrys, a process where agents type and people approve.

Before the first command of emrys, run `emrys help --agent`, and read what it prints. Do not guess a command or an option.

- **New or changed behavior starts with a brief, not with code.** Use the skill emrys-brief. Write no code for it before its brief has the status `specified`.
- **A defect, or a change with no new behavior, needs no brief.**
- **To continue work, ask emrys.** Run `emrys brief next <name>`, or `emrys map next` with no name, and do what it prints.
- **Read the skill of a step before you do the step.** Each skill ends with one question for a person. Stop there.
- **A person decides, and you type.** Type a status, a non-goal or an approval only on the explicit word of that person, and name them.
- **Run `emrys check` after each small step.** Do not continue with a failed check.
- **When a command, a skill or a rule is wrong, record a finding** with `emrys finding new <name>`. Do not go around it.
<!-- emrys:end -->
"

/// The section of AGENTS.md that emrys owns, with its two marks (engine record 0044).
pub const agents_section =
  "<!-- emrys:start -->
<!-- emrys writes this section again: run \"emrys agents sync\". Write your own text outside it. -->
## emrys

This repository uses emrys, a process where agents type and people approve.

Before the first command of emrys, run `emrys help --agent`, and read what it prints. Do not guess a command or an option.

- **New or changed behavior starts with a brief, not with code.** Use the skill emrys-brief. Write no code for it before its brief has the status `specified`.
- **A defect, or a change with no new behavior, needs no brief.**
- **To continue work, ask emrys.** Run `emrys brief next <name>`, or `emrys map next` with no name, and do what it prints.
- **Read the skill of a step before you do the step.** Each skill ends with one question for a person. Stop there.
- **A person decides, and you type.** Type a status, a non-goal or an approval only on the explicit word of that person, and name them.
- **Run `emrys check` after each small step.** Do not continue with a failed check.
- **When a command, a skill or a rule is wrong, record a finding** with `emrys finding new <name>`. Do not go around it.
<!-- emrys:end -->
"

/// The AGENTS.md that emrys init wrote before the marks existed.
pub const agents_before_the_marks =
  "# Agent instructions

This repository uses emrys, a process where agents type and people approve.

Before the first command of emrys, run `emrys help --agent`, and read what it prints. Do not guess a command or an option.
"
