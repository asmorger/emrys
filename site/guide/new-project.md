# Starting a new project

[Getting started](./getting-started) installs emrys and prepares a
repository. This page follows a new project further: from an empty
repository to its first change, and to the first report for the people
outside git. Each step names the person who does it.

## 1. The files of the process

Do the part [Your repository](./getting-started#your-repository) of
Getting started: `emrys init`, `emrys stack new` and `emrys ready`. Then
`emrys ready` lists each item that is still to do, one `todo` line for
each.

## 2. The foundation that emrys needs

The architect, or a developer in that role, supplies what emrys cannot
write for you. A person builds it, outside the brief process:

- **The stacks** of the project in `emrys.toml`: where the
  specifications of each stack are, and the command of its test adapter.
  See [Settings](/reference/settings).
- **A test adapter for each stack**, a small script that tells emrys
  which specifications pass. `emrys stack new` writes it from a template.
  For another test tool, see [Test adapters](./adapters), and the
  [tutorials](/tutorials/adapters/) for C#, Gleam, Go and TypeScript.
- **A record for each stack** that says how a specification carries its
  feature id, and how a pending specification is written.
- **A gate**: one command that checks everything, run after each step.
- **An architecture model** in the folder that the settings name. See
  [Concepts: the architecture model](./concepts#the-architecture-model).

Run `emrys ready` again after each part. When it says that the
repository is ready, the frame is complete.

## 3. The foundation checklist

`emrys ready` checks the frame of the foundation: the adapters, the
records, the model and the gate. It does not know what your project
needs underneath, such as a plan for secrets, a budget for performance,
or the rules for personal data. A new project finds a missing one late,
often in the middle of a feature.

A foundation checklist names those tasks before the first brief, at two
levels:

| Level | What it holds | Where it comes from |
| --- | --- | --- |
| A stack, such as `engine` | The standards of the team for that stack: authentication, secrets, logging, the budget for performance | A team keeps one in a repository of its own, and copies it into each new project |
| The project | The layers of this project: its data, its compliance, its people, its environments, its load | Written for this project |

```sh
emrys foundation new project
emrys foundation new engine
```

Each command copies its template from `templates/` into
`docs/foundation`. Change the items to your standards, and delete an
item that this project does not have. Then give each item an **ending**:

| Ending | When |
| --- | --- |
| `record <level> <number>` | A record holds the decision, such as `record engine 0004` |
| `done: <where>` | The work is done, and the ending says where |
| `not needed: <reason>` | The project does not need it |
| `later: <reason>` | It waits, and the reason says for what |

`emrys foundation list` shows each item with its ending. An item with no
ending keeps `emrys ready` from saying that the repository is ready, and
an item for later is a warning. emrys reads the ending, and does not
check that the item is true: the review of the commit does. The
architect owns the checklists. A repository with no checklist is ready
as before. The exact rules are on the page of the feature
[See what the foundation still needs](/reference/features/foundation).

## 4. The first requests

Requests arrive before they are features: a mail from a client, a note
from a meeting, an idea. Keep each one in a **discovery note**, in the
words of the person who asked:

```sh
emrys discovery new client-kickoff
```

A note with only the request is an inbox item, and that is a correct
state. An agent with the skill `emrys-discover` works it into
**candidates**: the things that the request could become, each with a
draft outcome. Then it stops, and asks the Product Owner one question:
"Which candidates enter the map?"

A candidate that enters becomes a feature of the map, with the horizon
`later`. A candidate that the Product Owner drops gets the reason. A
candidate that waits keeps no ending. `emrys discovery list` shows each
note and how many candidates wait.

A discovery note is not a requirement, and it expires: when each
candidate has an ending, delete it. The map and the history of git keep
what it decided. The exact rules are on the page of the feature
[Take a request to the map](/reference/features/discovery).

## 5. The order of the map

The Product Owner gives the features their order and their horizon in
`docs/feature-map.yml`: `now` for what the team builds, `next` for what
comes after. A large product can split the map into
[areas](./areas). Then:

```sh
emrys map next
```

It names what can start now.

## 6. The first change

1. Start a brief for a feature that is `now`:
   `emrys brief new <name> <feature>`.
2. Follow it with `emrys brief next <name>`. It names the next step, the
   person who decides, and the skill that an agent follows.

[The process](./process) explains each step, and
[Working with an agent](./agents) shows the words that move it on.

## 7. The end of the first cycle

At the end of a cycle, the people outside git need to know what
shipped, what is in work, and which decisions wait for them:

```sh
emrys report cycle
```

It writes one page of HTML in `docs/reports/cycle`. A person reads it, then
commits it, and the next cycle starts there. See
[the cycle report](./reports/cycle).

## In short

| Step | Who | Command |
| --- | --- | --- |
| The files of the process | Anybody | `emrys init`, then `emrys stack new <name> <template>` |
| The foundation that emrys needs | Architect | `emrys ready` |
| The foundation checklist | Architect | `emrys foundation new <stack>` |
| The first requests | Anybody, then the Product Owner | `emrys discovery new <name>` |
| The order of the map | Product Owner | `emrys map next` |
| The first change | Product Owner, then the team | `emrys brief new <name> <feature>` |
| The end of the first cycle | Anybody | `emrys report cycle` |
