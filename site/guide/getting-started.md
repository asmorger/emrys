# Getting started

emrys is not packaged yet. You build it from its repository, and run it
with Node from the root of your own repository.

## Requirements

- To run emrys: Node.js 22 or later, and git.
- To build it: Gleam 1.19 or later, and Erlang/OTP 27 or later.

## Build emrys

```sh
git clone <the emrys repository> emrys
cd emrys
(cd app && gleam build --target javascript)
node app/bin/emrys.mjs
```

The last command prints the list of commands. In the pages of this site,
`emrys` means `node <path to emrys>/app/bin/emrys.mjs`.

## Prepare your repository

A repository needs a few files before the first brief. emrys tells you
which ones are missing:

```sh
cd <your repository>
emrys ready
```

Each `todo` line names one item. In short, a repository has:

- **A feature map**, `docs/feature-map.yml`: the features, their order
  and their horizon.
- **The templates** of a brief, a record and a finding, in `templates/`.
  Start from the ones in the emrys repository.
- **The settings**, `tools/settings.env`: the stacks, where their
  specifications are, and the command of each test adapter. See
  [Settings](/reference/settings).
- **A test adapter for each stack**: see [Test adapters](./adapters).
- **A record for each stack** that says how a specification carries its
  feature id, and how a pending specification is written.
- **A gate**: one command that checks everything, run after each step.
- **An architecture model** in the folder that the settings name.

When `emrys ready` says that the repository is ready, ask what can start:

```sh
emrys map next
```

## The first change

1. Give a feature the horizon `now` in the map.
2. Start a brief for it: `emrys brief new <name> <feature>`.
3. Follow it with `emrys brief next <name>`. It names the next step, the
   person who decides, and the skill that an agent follows.

[The process](./process) explains each step. The [Ready](/reference/features/ready)
and [Brief](/reference/features/brief) pages give what the commands do.
