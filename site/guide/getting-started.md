# Getting started

emrys runs with Node from the root of your own repository.

## Requirements

Node.js 22 or later, and git.

## Get emrys

Install emrys from npm:

```sh
npm install -g emrys
emrys
```

`emrys` with no arguments prints the list of commands. To run it once
with no install, use `npx emrys`.

Each [release](https://github.com/asmorger/emrys/releases) also carries
the same command as one file, `emrys-v<version>.mjs`: run it with
`node emrys-v<version>.mjs`. emrys is tested with Node.js 22 and later.
What a release holds is on the page of the feature
[Install emrys](/reference/features/packaging).

## Give your agent the skills

The process has one skill for each step, and an agent follows them. Give
them to your agent in one of two ways, not both: with both, it loads each
skill two times.

<Tabs :labels="['With emrys install', 'As a plugin']">
<template #tab-0>

Write the skills as files, for any agent:

```sh
emrys install
```

It asks two questions: where (your profile, for each repository, or the
current folder, for this one), and which folder structure
(`.agents/skills`, or `.claude/skills` for Claude Code). Each skill is
named `emrys-<step>`, so it does not collide with your other skills. A
skill that you changed is kept unless you answer yes. The files do not
update: run `emrys install` again after an update of emrys.

`emrys uninstall` asks the same two questions and removes only the
skills of emrys. It keeps a folder that holds other files, and emrys
itself stays installed. What the two commands do is on the page of the
feature [Install the skills](/reference/features/skills).

</template>
<template #tab-1>

The package of npm is also a plugin of Claude Code, Codex and Pi, and
your harness updates it with each release:

| Harness | Install |
| --- | --- |
| Claude Code | `claude plugin marketplace add asmorger/emrys`, then `claude plugin install emrys@emrys` |
| Codex | `codex plugin marketplace add asmorger/emrys`, then `codex plugin add emrys@emrys` |
| Pi | `pi install npm:emrys` |

The plugin holds the skills, and not the command: keep `npm install -g
emrys` too, at the same version. How to install for one project, update
and remove is on the page [Install in your harness](/guide/harnesses).

</template>
</Tabs>

## Prepare your repository

A repository needs a few files before the first brief. `emrys init`
writes the files of the process, the feature map, the templates, the
settings and the instructions of an agent, in the current folder, and
keeps each one that exists. Then
emrys tells you which ones are still missing:

```sh
cd <your repository>
emrys init
emrys ready
```

Each `todo` line names one item. In short, a repository has:

- **A feature map**, `docs/feature-map.yml`: the features, their order
  and their horizon. A large product can split it into
  [areas](./areas).
- **The templates** of a brief, a record, a finding, a discovery note,
  a cycle report and the two foundation checklists, in `templates/`.
  `emrys init` writes them.
- **The settings**, `tools/settings.env`: the stacks, where their
  specifications are, and the command of each test adapter. `emrys init`
  writes each setting with no value, and explains it. See
  [Settings](/reference/settings).
- **The instructions of an agent**, `AGENTS.md`: it sends an agent to
  `emrys help --agent`. `emrys init` writes it, or names the line to add
  to yours. See [Working with an agent](./agents).
- **A test adapter for each stack**: see [Test adapters](./adapters).
- **A record for each stack** that says how a specification carries its
  feature id, and how a pending specification is written.
- **A gate**: one command that checks everything, run after each step.
- **An architecture model** in the folder that the settings name.

To keep emrys in a folder of a larger repository, run `emrys init` in
that folder: see [Several roots in one repository](./roots).

When `emrys ready` says that the repository is ready, ask what can start:

```sh
emrys map next
```

## The first change

1. Give a feature the horizon `now` in the map.
2. Start a brief for it: `emrys brief new <name> <feature>`.
3. Follow it with `emrys brief next <name>`. It names the next step, the
   person who decides, and the skill that an agent follows.

[The process](./process) explains each step. [Starting a new
project](./new-project) follows a new project further: the foundation
checklist, the first requests, and the first report. The [Ready](/reference/features/ready)
and [Brief](/reference/features/brief) pages give what the commands do.
