# Agent instructions

This repository makes **emrys**, a command-line tool for a development
process where agents type and people approve. emrys runs the process of
this same repository. Two things are true at the same time:

1. You follow the process below when you do the work.
2. The process can be wrong. Its commands, skills, templates, and rules
   can be wrong. When one of them is wrong, unclear, or in your way, you
   **record a finding** (`emrys finding new <name>`, in `docs/findings`).
   You do not go around it without a record.

## This repository

This repository builds **emrys**: a command-line tool, written in Gleam,
that runs the process of this same repository. In this text and in the
skills, `emrys` means `node app/bin/emrys.mjs`, at the root of the
repository.
The process names two stacks, "engine" and "client". Here they mean:

| Stack | In this repository | Where |
| --- | --- | --- |
| Engine | The core of emrys: its rules, as Gleam functions | Code in `app/src`. Specifications in `specs/test/core`. |
| Client | The command line, as a person runs it on Node | `app/bin/emrys.mjs`. Specifications in `specs/test/command`. |
| Contract | Not used. Write "Contract: no" in a brief. | `CONTRACT_COMPARE=no` in `tools/settings.env` |

- `app/` is the Gleam package `emrys`. Its target is JavaScript, and it
  must also compile to Erlang (engine record 0002).
- `specs/` is a second Gleam project, on Erlang, with the specifications
  in Gleam: `describe` and `it` of dream_test, with the shared matchers
  in `specs/test/support` (engine record 0003). No Gherkin files. Run them with `(cd specs && gleam test)`. Build the
  command first: `(cd app && gleam build --target javascript)`.
- A specification file gives its feature id with `feature("usage",
  [...])`. A stub is `pending("<sentence>")` (engine record 0001, client
  record 0001). The Product Owner reads only the name of a
  specification, so write it as a full sentence with its values.
- A new file `<name>_test.gleam` with a function `tests()` needs no
  registration: the runner finds it.
- All specifications of the command line are in one `describe`, in
  `specs/test/command/command_line_test.gleam`, so that they run at the
  same time. The name of each one starts with its command.
- Before you write or change Gleam, read `.claude/skills/gleam/SKILL.md`.
  It is a skill of this repository, not of emrys, and says how the
  domain is kept in types (engine record 0028).
- Specifications are roughly 5 to 10 percent of the tests. This is
  guidance and not a limit. The other tests are
  in `specs/test/unit`, and the recorded cases, snapshots of what emrys
  answers, are in `specs/fixtures` (engine record 0021).

## The process in one paragraph

A Product Owner states the intent of each change in a short brief.
Developers and agents make the brief into executable specifications,
and then into code. Five permanent records hold what is true, and a
machine checks each one. All other documents are temporary. People make
the decisions, and agents do the work between the decisions.

## The artifacts

| Artifact | Where | Life | Owner |
| --- | --- | --- | --- |
| Feature Map: what we build, in which order | `docs/feature-map.yml` | Permanent | Product Owner |
| Brief: one change, in two parts | `docs/briefs/<name>.md` | Deleted when the change merges | Product Owner (Part 1), developer (Part 2) |
| Executable specifications: what the system does | In `specs/test/core` and `specs/test/command` | Permanent | Developer |
| Records of reasons, at three levels | `docs/records/product`, `engine`, `client`, `features/<id>` | Permanent | Product Owner, architect |
| Architecture model, in LikeC4, and its gate | `docs/architecture/` (engine record 0015) | Permanent | Architect |
| Findings: where the process or a command did not work | `docs/findings/` | Permanent, with a status | Anybody records; a person decides the change |
| Documentation site: written pages, and reference pages generated from emrys | `site/` (engine record 0022) | Permanent. The reference pages are generated when the site is built, and not committed | Architect (the frame), Product Owner (each written page) |
| Foundation checklists: the tasks of the foundation, the standards of each stack and the layers of the project | `docs/foundation/<stack>.md` and `docs/foundation/project.md` (engine record 0033) | Permanent. Optional | Architect |
| Cycle reports: one page of HTML for people outside git | `docs/reports/cycle/<date>.html` (engine records 0034 and 0038) | Permanent, one file for each cycle. A person reads it, then commits it | Anybody makes it |
| Discovery notes: a request, and its candidates before they are features | `docs/discovery/<name>.md` (engine record 0032) | Temporary. Deleted when it expires. Not a requirement. | Anybody; the Product Owner decides which candidates enter the map |

## The states of a brief

`draft` -> `proposed` -> `accepted` -> `specified` -> closed (deleted)

- A change has two pull requests. The **planning** pull request holds
  the brief, both parts, and the specifications as stubs. When Part 2
  says "Architecture: yes", it also holds the new engine or client
  record, and the architect accepts that record before `specified`: the
  code is built on it. A record of an area in the planning is accepted
  before `specified` too, by the owner of the area, or by the Product
  Owner when the area has none. It merges after the Product Owner sets
  `specified`. The **implementation** pull request holds the code and
  the feature records, and it deletes the brief.
- **Agents type, people approve.** The Product Owner decides
  `proposed`, `specified`, each non-goal, and `shipped`. The architect
  decides the status `accepted` of a record of a stack, and the owner
  of an area of a record of that area. An agent types the change
  only on the explicit word of that person, and names them in the
  commit message. An agent never decides one of these.
- **A fast-forward is one review for three decisions.** On the
  request of the Product Owner, the agent drafts Part 1, Part 2 and the
  stubs in one run, and the Product Owner reads them in one review. Their
  one word covers `proposed`, `accepted` and `specified`:
  `emrys brief advance <name> --by "<person>" --fast-forward` makes one
  commit for each status, and each says "fast-forward". It does not
  accept a record: the architect, or the owner of the area, still does
  that.
- **A brief is collaborative, and it can change at any status** until
  it closes. Anybody may propose a change to any part. A change to Part 1
  is written only with the Product Owner's words or agreement, and
  carries its source and date. When Part 1 changes after Part 2 or the
  stubs exist, update them in the same step.
- The architect or the lead developer approves the implementation.
- After the merge, the Product Owner accepts the result and decides the
  horizon of the feature.

## The commands

Run `emrys` with no arguments for the full list. Build it first, after a
change of branch or of the code: `(cd app && gleam build --target
javascript)`.

| Question | Command |
| --- | --- |
| What can start now? | `emrys map next` |
| What comes next for this brief? | `emrys brief next <name>` |
| Which files do I read? | `emrys context <brief name or feature id>` |
| What will the Product Owner read before the code exists? | `emrys spec list <feature> --pending` |
| What does a feature do now? | `emrys spec list <feature>` |
| Which tests and recorded cases does a feature have? | `emrys spec list <feature> --all` |
| Is everything correct? | `tools/precommit` |
| Can it merge? | `tools/premerge` |
| How does the documentation site look? | `npm run site:dev` (a local site of `site/`) |
| What are the parts, and how does a change flow? | `npm run architecture` (a local site of `docs/architecture/`) |
| A person made a decision: do the bookkeeping | `emrys brief advance <name> --by "<person>"` |
| Keep a reason | `emrys record new <level> [id] <name>` |
| End a change | `emrys brief close <name>` |
| A request that is not a feature of the map yet | `emrys discovery new <name>`, then the skill emrys-discover |
| Which discovery notes wait? | `emrys discovery list` |
| Which tasks of the foundation are open? | `emrys foundation list` |
| What shipped, what is in work, what waits, for people outside git? | `emrys report cycle` |
| Something in the process did not work | `emrys finding new <name>` |
| Is the repository ready? | `emrys ready` |

Run `tools/precommit` after each small step and before you give work
back to a person. If it fails, correct the fault. Do not continue with
a failed check. Before you ask a person to approve a merge into the main
branch, run `tools/premerge`: it runs `tools/precommit`, then builds the
documentation site from emrys, and fails on a dead link (engine record
0022).

## The words of the commands

The glossary, `site/guide/glossary.md`, gives the one meaning of each
word of emrys. Read it before you name a command, an option, a
placeholder, or a word that a person sees. Feature record `usage/0002`
and engine record 0042 give the reasons.

**The principle of least surprise.** A command does what a person who
knows the other commands expects from its name, and no more. When two
names are possible, take the one that a person or an agent guesses
first. When a rule below gives no answer, this principle decides.

- **A group is a noun, and the word after it is a verb.** Two exceptions
  are decided: the word after `report` is the kind of the report, and
  the group `feature` keeps one command, `feature verify`.
- **Take the verb of the glossary for the same act.** `list` prints,
  `check` reads files and reports faults, `new` creates a file from a
  template. Use a new verb only for a new act.
- **A verb that only prints in one group does not write in another.**
  The description of a command starts with its act: "Print", "Check",
  "Create", "Write".
- **A placeholder names the thing, and not its form.** Write `<name>`
  for the file name of an artifact, and `<feature>` for an id of the
  map. An id comes before a name.
- **An option changes how much a command does, and not its act.**
- **A name that changes leaves a former name.** Add it to `formers` in
  `app/src/emrys/commands.gleam`: it refuses, and names the new form.
- **A new word goes into the glossary in the same change.** A word with
  a second meaning is a fault: record a finding.

## The two repositories

| Remote | Repository | Visibility | What it holds |
| --- | --- | --- | --- |
| `origin` | `github.com/asmorger/emrys-src` | Private | The full history: each branch, each commit |
| `public` | `github.com/asmorger/emrys` | Public | A clean history: one commit for each publish |

Push branches and main to `origin` only. Publish to `public` only with
`tools/publish "<message>"`, on the word of Andrew Morger: it runs
`tools/premerge`, then adds one commit with the tree of main on top of
the last published commit. The remote `public` has no push URL, so a
plain `git push public` fails.

A release is a publish with a tag, also on the word of Andrew Morger:
first change the version in `app/gleam.toml` on main, then run
`tools/publish --release v<version> "<message>"`. The workflow
`.github/workflows/release.yml` of the public repository makes the
GitHub release, with the public commits since the last tag as its notes.

## The skills

One skill for each step. Read the skill before you do the step. Each
skill ends at a point where a person decides: stop there, and ask the
one question of that decision.

| Step | Skill | Starts from | Stops at |
| --- | --- | --- | --- |
| Brief | `.agents/skills/emrys-brief/SKILL.md` | A request from the Product Owner | Status `proposed` |
| Plan | `.agents/skills/emrys-plan/SKILL.md` | Status `proposed` | The plan and its review triggers, for the Product Owner |
| Specify | `.agents/skills/emrys-specify/SKILL.md` | Status `accepted` | The reports, for the Product Owner |
| Implement | `.agents/skills/emrys-implement/SKILL.md` | Status `specified`, on the main branch | It does not stop: it continues with Close |
| Close | `.agents/skills/emrys-close/SKILL.md` | All specifications pass | The approval of the implementation |
| Fast-forward | `.agents/skills/emrys-fast-forward/SKILL.md` | A request from the Product Owner, who asks for this route | One review of Part 1, Part 2 and the pending specifications, for the Product Owner |
| Discover | `.agents/skills/emrys-discover/SKILL.md` | A request that is not a feature of the map | The question "Which candidates enter the map?", for the Product Owner |
| Survey | `.agents/skills/emrys-survey/SKILL.md` | An upstream source of requirements that has a structure | The question "Is this survey correct?", for the person who knows the source |
| Recover | `.agents/skills/emrys-recover/SKILL.md` | One part of a codebase that existed before emrys, such as an aggregate or a page | The question "Which candidates enter the map, and is each sentence what the code must do?", for the Product Owner |

## From one step to the next

A person types decisions, not step names and not git commands.

1. A skill ends with one question for the person who decides.
2. On their word, run `emrys brief advance <name> --by "<person>"`.
   It sets the next status, commits with the name of the person, and
   keeps the branches: `plan/<name>` for the planning, then
   `impl/<name>` for the implementation.
3. The command prints the next step, its skill, and who does it. If the
   person you work with has that role, continue with that skill. If
   not, stop and give them that line for the next person.
4. In a new session, a person can say only "continue <name>". Run
   `emrys brief next <name>` and do what it says. With no name,
   run `emrys map next`.

`PULL_REQUESTS` in `tools/settings.env` says who merges. With "no",
`advance` merges into the main branch, because the word of the person
is the approval. With "yes", it names the pull request to open, and a
person merges it.

## Rules

- **One home for each fact.** Behavior is in the specifications.
  Reasons are in the records. Order is in the map. Do not write a
  second document that describes behavior. The documentation site keeps
  this rule: its reference pages are generated from emrys, and a written
  page in `site/` explains why and how, and links them (engine record
  0022).
- **One home for each behavior.** A calculation, a rule result, or a
  reason code is specified in the engine. The client specifies what a
  user sees and can do.
- **One brief in work for each feature**, and one change to the
  contract in work.
- **Small steps.** A brief has no size. `emrys brief check` counts the Product Owner's load: the example rows, the non-goals, and the open questions that they must judge. Prefer a small load, and propose a split above the limit in `tools/settings.env`. A yes in "Review triggers" calls the architect.
- **Read only your context, and read it now.** `emrys context`
  gives the files. Read them in this step: do not work from what you
  remember of an earlier step or session. Start a new session for each
  brief. Do not read a deleted brief or a discovery note as a
  requirement.
- **Each specification belongs to a feature.** Each specification file
  carries a feature id of the map. `emrys check` fails for a file
  with no id.
- **A discovery note expires.** A note with candidates expires when
  each candidate has an ending, `feature <id>` or `dropped: <reason>`:
  `emrys check` warns. A note with no candidates expires when its last
  increment merges. Delete an expired note. The version history keeps
  it.
- **No orchestration.** Do one step. Do not start a second agent to do
  work, write files, or make decisions. A read-only helper is allowed:
  one that only fetches or searches documentation, when you have no
  other way to read it. Name what each helper read, in the brief or in
  your answer to the person.
- **Do not go around a gate.** If a gate is incorrect, correct the gate
  and record a finding.
- **Verify, do not assume.** Read the current documentation of a tool
  before you use it. Record what you verified in the brief.

## Before the first task

Run `emrys ready`. It checks that a person has supplied the technical
foundation: the specifications, the adapters, the stack records, and the
gate. If one fails, stop and tell the person which items are not
complete.

## What this process does not cover

The technical foundation, defects, and engineering hygiene are outside
the brief process. A person supplies the foundation first.
Do not build or change the foundation unless a person in the architect
role asks for that. A team can list the tasks of its foundation in
`docs/foundation` (`emrys foundation new <stack>`): `emrys ready` names
each checklist with an item that has no ending. emrys reads the ending
of an item, and does not check that the item is true.

A rename of the product, or another change that crosses all features
with no new intent, is a change by the architect on the explicit word of
the Product Owner, on its own branch, with a finding. List each
specification sentence that it changes for the Product Owner, and a
person approves the merge.
