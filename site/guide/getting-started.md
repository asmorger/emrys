# Getting started

emrys runs from the root of your own repository.

## Requirements

git. emrys does not install it: install it on your own. Node is not
needed.

## Get emrys

Install emrys with one line in a terminal. It asks no question, and
needs no administrator.

<Tabs :labels="['macOS or Linux', 'Windows']">
<template #tab-0>

```sh
curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh
```

The script puts `emrys` in `~/.local/bin`. When that folder is not on
your path, it adds one line to the start file of your shell, such as
`~/.zshrc`, and names the file.

</template>
<template #tab-1>

In PowerShell:

```powershell
irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex
```

The script puts `emrys.exe` in `%LOCALAPPDATA%\Programs\emrys`, and
adds that folder to your PATH.

</template>
</Tabs>

Then open a new terminal window, and run:

```sh
emrys
```

`emrys` with no arguments prints the list of commands. To get a new
version, run the same line again. Download the programs only with the
scripts: macOS and Windows block a program of emrys that a browser
downloads, because it is not signed with a paid certificate.

With Node.js 22 or later, you can also install emrys from npm, `npm
install -g emrys`, or run it once with `npx emrys`. Each
[release](https://github.com/asmorger/emrys/releases) also carries the
same command as one file for Node, `emrys-v<version>.mjs`. Keep one of
the two installs: when both are on your path, the script says which
`emrys` comes first. What a release holds is on the page of the feature
[Install emrys](/reference/features/packaging).

## Give your agent the skills

The process has one skill for each step, and an agent follows them. Give
them to your agent in one of two ways, not both: with both, it loads each
skill two times.

<Tabs :labels="['With emrys skills install', 'As a plugin']">
<template #tab-0>

Write the skills as files, for any agent:

```sh
emrys skills install
```

It asks two questions: where (your profile, for each repository, or the
current folder, for this one), and which folder structure
(`.agents/skills`, or `.claude/skills` for Claude Code). Each skill is
named `emrys-<step>`, so it does not collide with your other skills. A
skill that you changed is kept unless you answer yes.

The files do not update. After an update of emrys, run `emrys skills
sync`: it asks no question, so an agent or a script can run it. It
writes the skills again in each folder that has them, replaces a skill
that differs, also one that you changed, and removes a skill that emrys
no longer has.

`emrys skills remove` asks the same two questions and removes only the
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

The plugin holds the skills, and not the command: keep the command
installed too, at the same version. How to install for one project, update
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
  `emrys help --agent`, and gives the seven rules of the work with
  emrys. `emrys init` writes it. If you have one already,
  `emrys agents sync` adds the section of emrys to it. See
  [Working with an agent](./agents).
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

### If you are a Product Owner

A Product Owner needs git and emrys, and no tool of a stack. Say so
once, on your own computer:

```sh
emrys role product-owner
```

emrys keeps the role in `~/.config/emrys/role`, and no file of the
repository changes. Then `emrys ready` checks only what your steps
need: git, the feature map, the templates, the settings and your
skills. It does not run the gate or a test adapter.
`emrys spec list <feature> --pending` gives the page that a developer
wrote into the brief with `emrys brief sync <name>`. A command that needs a tool of a
stack, such as `emrys feature verify`, says that a developer runs it.
`emrys role developer` sets the role back: with no role, you are a
developer. See [Work as a Product Owner](/reference/features/product-owner-mode).

When your team lets emrys create the issues of GitHub, you also need
`gh`, the command line of GitHub, signed in: `gh auth login`. `emrys
ready` tells you when it is missing. See
[Tickets and boards](/guide/tickets#what-each-person-needs).

## The first change

1. Give a feature the horizon `now` in the map.
2. Start a brief for it: `emrys brief new <name> <feature>`.
3. Follow it with `emrys brief next <name>`. It names the next step, the
   person who decides, and the skill that an agent follows.

[The process](./process) explains each step. [Starting a new
project](./new-project) follows a new project further: the foundation
checklist, the first requests, and the first report. The [Ready](/reference/features/ready)
and [Brief](/reference/features/brief) pages give what the commands do.
