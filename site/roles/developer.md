# For developers

You turn the intent of the Product Owner into specifications, and the
specifications into code, with an agent. Most of this site is written
for you: this page is the map of it.

## The idea

- The Product Owner states the intent of a change in **Part 1** of a
  brief.
- You write **Part 2**, the plan: the facts it depends on, each checked
  now with a command; the stacks that change; the review triggers; the
  decisions and the risks.
- You write the **specifications** as stubs, the Product Owner approves
  their sentences, and you write the code until each one passes.
- At the close, each line of the brief gets an ending, and the brief is
  deleted. Behavior lives in the specifications, reasons in the records.

[Why emrys](/guide/) and [Philosophy](/guide/philosophy) give the
reasons, and [Concepts](/guide/concepts) gives each kind of file.

## Set up

1. [Getting started](/guide/getting-started): install emrys, give your
   agent the skills, and run `emrys init` and `emrys ready`.
2. [Install in your harness](/guide/harnesses): Claude Code, Codex, Pi
   or another agent.
3. [Test adapters](/guide/adapters), and the
   [tutorials](/tutorials/adapters/) for C#, Gleam, Go and TypeScript:
   connect your test tool.
4. In a monorepo, or with more than one process in one repository:
   [Several roots in one repository](/guide/roots).

## Each change

[The process](/guide/process) gives the five steps and their decisions.
Day to day, a few commands answer the questions you have:

| Question | Command |
| --- | --- |
| What can start now? | `emrys map next` |
| What comes next for this brief? | `emrys brief next <name>` |
| Which files do I read? | `emrys context <brief or feature>` |
| What will the Product Owner read? | `emrys spec list <feature> --pending` |
| Is everything correct? | `emrys check`, and your gate |
| A person decided: record it | `emrys brief advance <name> --by "<person>"` |
| End a change | `emrys brief close <name>` |
| The Product Owner says no in the planning | `emrys brief drop <name> --by "<person>" --reason "<text>"` |
| The process did not work | `emrys finding new <name>` |

[Working with an agent](/guide/agents) shows how a session goes, and
which skill the agent follows at each step.

## Rules worth knowing early

- **One home for each fact.** Behavior is in the specifications, reasons
  in the records, order in the map. Do not write a second document that
  describes behavior.
- **Specifications are a small share of the tests.** An edge is a test
  with its own name, not a specification. [What emrys is not: how many
  tests are enough](/guide/not#how-many-tests-are-enough).
- **Do not go around a gate.** When a command, a skill or a template is
  wrong, correct it and record a
  [finding](/guide/concepts#findings).
- **The agent never decides.** It stops at each decision and asks the
  person who owns it.
- **Name the ticket in each commit.** For a brief with a line `Ticket`,
  write "Refs #12" for GitHub Issues, or "AB#12" for Azure Boards, and
  no closing keyword. When a step names a pull request, open it or mark
  it, with the words that the step gives.
  [Tickets and boards](/guide/tickets#what-emrys-does-with-a-ticket).

## Reference

- [Commands](/reference/commands): each command, generated from emrys.
- [Features](/reference/features/): what each feature does, from its
  specifications.
- [Settings](/reference/settings): what each setting does.
- [Large products: areas](/guide/areas) and
  [Tickets and boards](/guide/tickets).
