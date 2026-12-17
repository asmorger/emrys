# Glossary

Each word of emrys has one meaning. This page gives that meaning in one
or two sentences. [Concepts](./concepts) and [The process](./process)
explain the ideas, and the [commands](/reference/commands) give each form.

A team reads this page to learn the language. A person who adds a command
to emrys reads it first, and takes a word from it before a new one.

## The things

The first word of most commands is one of these nouns.

| Word | Meaning |
| --- | --- |
| Feature Map, map | The list of what the team builds, in order, in `docs/feature-map.yml`. |
| Feature | One thing that the product does for a person. It has an id, a name, an outcome and a horizon. |
| Area | A part of a large product that one team owns. A feature can name its area. |
| Brief | One change to a feature, in two parts. It is temporary: the close deletes it. |
| Part 1, the intent | Why, "done when", the goals, the non-goals and the examples. The Product Owner owns it. |
| Part 2, the plan | The facts, the stacks that change, the review triggers, the decisions and the risks. A developer owns it. |
| Specification, spec | A test whose name is a full sentence with its values. The Product Owner reads the sentence. "Spec" is always an executable specification, and never a document. |
| Stub | A specification with a sentence and no code yet. |
| Pending | The state of a stub: it waits for its code. |
| Test | A check that is not a specification. Its name is for a developer. |
| Recorded case | A snapshot of what the system answers for one input. |
| Record | One decision or one non-goal, and its reason. It is permanent. |
| Level | The scope of a record: product, a stack, an area, or a feature. |
| Finding | A note that the process, a command, a skill or a template did not work, with a proposed change. |
| Discovery note | A request, and its candidates, before they are features. It is temporary. |
| Candidate | A possible feature in a discovery note. It ends as a feature of the map, or as dropped. |
| Stack | One part of the system with its own specifications and test tool. |
| Test adapter | The part that reads the results of the test tool of a stack. |
| Foundation | What a person supplies before the first brief: the specifications, the adapters, the stack records and the gate. |
| Foundation checklist | The open tasks of the foundation, for the project or for one stack. |
| Skill | The instructions for an agent for one step of the process. |
| Section of emrys | The lines of `AGENTS.md` between the two marks of emrys. emrys owns them, and no other line. |
| Report | One page for a person. The word after `report` is its kind: `cycle` or `tests`. |
| Cycle | The time between two cycle reports. |
| Root | A folder with a map, or with the settings file `emrys.toml`. emrys works in the nearest root. |
| Settings | The values that a team gives to the commands, in one file: `emrys.toml` at the root, or `tools/settings.env`. |
| Folders of emrys | The three folders that hold the files of emrys: `docs`, `templates` and `tools`. They are at the root, or where the table `[paths]` of `emrys.toml` puts them. |
| Gate | The checks that a change must pass before a person approves it. |

## The verbs

The second word of a command is a verb. A verb means the same act in
each group.

| Verb | Meaning | Changes files? |
| --- | --- | --- |
| `list` | Print the items of one kind. | No |
| `next` | Print what can start now, or the next step. | No |
| `search` | Print the specifications that have a word. | No |
| `check` | Read files, and report each fault. | No |
| `verify` | Compare the results of the specifications of a feature with the map. | No |
| `new` | Create a file, or a stack, from a template. A person or an agent fills it. | Yes |
| `sync` | Write again a part of a file that emrys owns, from its source. | Yes |
| `migrate` | Write a file of emrys again in its new format, and delete the old file. | Yes |
| `queue` | Write the order of the briefs of a feature in the map. | Yes |
| `prune` | Delete the branches of closed briefs that the main branch has in full. It changes no file: the commits stay in the main branch. | No |
| `advance` | Do the bookkeeping of a decision of a person: the status, the commit, the branch. | Yes |
| `drop` | Delete a brief in its planning, on the decision that the change does not continue. The commit keeps the person and the reason. | Yes |
| `close` | Check the endings of a brief, and delete it. | Yes |
| `install` | Put tools or skills on this computer or in this repository. | Yes |
| `remove` | Take away what `install` wrote. | Yes |

Some commands have no group, because they are about the repository as a
whole: `ready`, `check`, `context`, `init`, `role`, `help` and `version`.

## The words of a form

| Word | Meaning |
| --- | --- |
| `<name>` | The file name of an artifact, with no ending: lower case words with hyphens. |
| `<feature>` | The id of a feature of the map. |
| `<text>` | Words of a person, in quotes: the reason of a decision. |
| `[area]` | The id of an area of the map. |
| `<stack>` | A stack of the settings. `foundation new` also takes `project`. |
| `<level>` | The level of a record: `product`, a stack, `area` or `feature`. |
| `[id]` | The id of the feature or of the area of a record. It comes before the name. |
| `<person>` | The name of the person who decided. An agent never writes its own name here. |
| Former name | A name that a command had before. It refuses, and names the new form. |

## The answers of a command

| Word | Meaning | Exit code |
| --- | --- | --- |
| Answer | The command did what it says. | 0 |
| Report with faults | The command ran, and found at least one fault. | 1 |
| Refusal | The command or its form is wrong. Nothing changed. | 2 |
| Fault | Something that is wrong, and that stops the gate. | |
| Warning | Something that a person must look at. It does not stop the gate. | |

## The words of a brief

| Word | Meaning |
| --- | --- |
| Status | Where a brief is: `draft`, `proposed`, `accepted`, `specified`. A closed brief is deleted. |
| `proposed` | The Product Owner says that Part 1 is complete. |
| `accepted` | The Product Owner agrees with the plan of Part 2. |
| `specified` | The Product Owner agrees with each sentence of the pending specifications. |
| Done when | One sentence that a person can check when the change is complete. |
| Non-goal | Something that a reader expects from the change, and that the change does not do. |
| Example | A row of input and expected result. |
| Open question | A question that only the Product Owner can answer. |
| Load | The count of what the Product Owner must judge: the example rows, the non-goals and the open questions. |
| Review trigger | A line of Part 2 that calls the architect when its answer is yes. |
| Ending | Where a line of a brief lives after the close: a specification, a test, a record, or "expires". |
| Fast-forward | One review of the Product Owner for the three statuses. |
| Planning, implementation | The two merges of a change: first the brief and the stubs, then the code and the records. |
| Collision | A branch of a brief and the main branch changed the same lines of a file. `advance` finds it before the merge, names each file, and changes nothing on main. A person corrects it on the branch of the brief. |
| Harness | A tool that runs an agent, and makes a worktree for it on a branch with a name of its own. `advance` starts a planning from that branch: it creates the planning branch there, when the branch has no commit that main does not have. |
| Worktree | A second folder of one git repository, with its own branch: the word of git. When another worktree holds main, `advance` makes the merge in that worktree, and names it. |
| Trailer | A line for a program, in the last paragraph of the message of a commit that `advance` makes: `Emrys-Event`, `Emrys-Decided-By` and `Emrys-Format`. |
| Event | What a commit of `advance` records: a status, `planning-merged`, `implementation-merged`, `implementation-approved` or `dropped`. With pull requests, emrys records `implementation-approved` on the branch, because a person makes the merge. In a fast-forward, the word `fast-forward` comes after it. |

## The words of the map

| Word | Meaning |
| --- | --- |
| Horizon | When a feature is in work: `now`, `next` or `later`. Or how it ended: `shipped`, `built` or `dropped`. |
| `shipped` | The Product Owner accepted the result. |
| `built` | The feature worked before the team used emrys, and has no specification yet. |
| `dropped` | The team does not build the feature. The event `dropped` is about one brief, and does not change the horizon of its feature. |
| After | The features that a feature waits for. |
| Join | The merge of the main branch into a planning branch or an implementation branch, before that branch lands. `advance` makes it when main has commits that the branch does not have. Then it runs the checks on the joined files of a planning, and the gate on the joined files of an implementation. |
| Queue | The names of the briefs of one feature, in the order of their work: the line `queue` of the feature. A person decides it, and `emrys map queue` writes it. A feature with one brief needs none. |
| Turn | The place of a brief at the start of its queue. `advance` creates the implementation branch of a brief only at its turn: it is the first open brief of the queue, and no other brief of the feature has an implementation branch. When a brief merges, `advance` starts the next one. |
| Outcome | What a person can do when the feature exists. |
| Ticket | The card of a board for a feature or for a brief, in the form of the ticket system of the settings, `AB#<number>` for Azure Boards or `#<number>` for GitHub Issues: the line `ticket` of a feature of the map, and the line `Ticket` of a brief. A person makes the card. With `CREATE_TICKETS=yes`, emrys creates the issue of a brief and of its feature for GitHub Issues, and writes each line. emrys changes no card. |

## The people

| Word | Meaning |
| --- | --- |
| Product Owner | The person who decides the intent, each status of a brief, each non-goal, and `shipped`. |
| Architect | The person who accepts the records of a stack, and approves an implementation. |
| Developer | The person who writes Part 2, the specifications and the code, with an agent. |
| Agent | The program that types the work between the decisions. It decides nothing. |
| Owner of an area | The person who accepts the records of that area. |
