# Getting started

The setup has two parts. Each person does the first part one time, on
their computer. One person does the second part one time, for the
repository.

| Part | Steps | Who |
| --- | --- | --- |
| [Your computer](#your-computer) | Install emrys, and give your agent the skills | Each person |
| [Your repository](#your-repository) | `emrys init`, `emrys stack new`, `emrys ready` | One person |

Does your team use emrys in the repository already? Do only the first
part, then run `emrys map next`.

## Your computer

You need git. You do not need Node.

### 1. Install emrys

<Tabs :labels="['macOS or Linux', 'Windows']">
<template #tab-0>

```sh
curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh
```

</template>
<template #tab-1>

In PowerShell:

```powershell
irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex
```

</template>
</Tabs>

Open a new terminal window, and run `emrys`. It prints the list of
commands.

### 2. Give your agent the skills

An agent follows one skill for each step of the process. Choose your
harness:

<Tabs :labels="['Claude Code', 'Codex', 'Pi', 'Another agent']">
<template #tab-0>

```sh
claude plugin marketplace add asmorger/emrys
claude plugin install emrys@emrys
```

</template>
<template #tab-1>

```sh
codex plugin marketplace add asmorger/emrys
codex plugin add emrys@emrys
```

</template>
<template #tab-2>

```sh
pi install npm:emrys
```

</template>
<template #tab-3>

```sh
emrys skills install
```

It asks where to write the skills, and in which folder structure.

</template>
</Tabs>

[Install in your harness](./harnesses) says how to update the skills,
remove them, or share them with a team.

### 3. Say your role, if you are a Product Owner

```sh
emrys role product-owner
```

You decide what the team builds, and you read sentences, not code. So your
computer needs git, emrys and your agent, and **none of the tools of a
developer**: no compiler, no test tool, no database.

With this role, emrys skips them too. `emrys ready` does not run the tests
or the gate, so it never asks you to install something that only a developer
needs. You still write briefs, read the specifications before the code
exists, and make each decision ([For Product Owners](/roles/product-owner)).

Developers skip this step: with no role, you are a developer.

## Your repository

### 1. Write the files of emrys

```sh
cd <your repository>
emrys init
```

It writes the feature map, the templates, the settings `emrys.toml` and
the instructions of an agent, `AGENTS.md`. It keeps each file that
exists. If you have an `AGENTS.md` already, run `emrys agents sync` too:
it adds the section of emrys.

To keep emrys in a folder of a larger repository, run `emrys init` in
that folder ([Several roots in one repository](./roots)).

### 2. Add each stack

A stack is a part of your code with its own test tool, such as an API or
a web client. Give it a name, and the template of its test tool:

```sh
emrys stack new api bobcat
```

| Template | Test tool |
| --- | --- |
| `bobcat` | Bobcat on xUnit v3, for .NET |
| `serenity-js` | Serenity/JS on Playwright Test |
| `dream_test` | dream_test, for Gleam |

When your tests have a folder already, add `--folder <folder>`. The
command writes a prompt, `tools/adapters/<name>.md`. Give it to your
agent, which creates the project of the specifications. For another test
tool, write [a test adapter](./adapters).

### 3. Ask what is missing

```sh
emrys ready
```

Each `todo` line names one thing to do, and how. Some need a decision of
your architect, such as the architecture model and the gate:
[Starting a new project](./new-project) explains them. Run `emrys ready`
again until it says that the repository is ready. Then commit the files.

## The first change

1. Write a feature in `docs/feature-map.yml`, with the horizon `now`.
2. Tell your agent what you want, for example "start a brief for the late
   fees". It follows the skill `emrys-brief`.
3. Answer its questions. At each step, it stops and asks for one decision.

With no agent, run `emrys brief new <name> <feature>`, then
`emrys brief next <name>`. It names each next step, and who decides.

Read next: [the process](./process), and
[Working with an agent](./agents).

## More about the install

- **Update.** Run the line of the install again. Then
  [update the skills](./harnesses#after-each-update-of-emrys).
- **Where it goes.** On macOS and Linux, `emrys` is in `~/.local/bin`.
  When that folder is not on your path, the script adds one line to the
  start file of your shell, and names the file. On Windows, `emrys.exe` is
  in `%LOCALAPPDATA%\Programs\emrys`, and the script adds that folder to
  your PATH. Neither needs an administrator.
- **Use the script, not a browser.** macOS and Windows block a program of
  emrys that a browser downloads, because it is not signed with a paid
  certificate.
- **With Node.** With Node.js 22 or later, `npm install -g emrys` is
  another way, and `npx emrys` runs it once. Keep one install: when both
  are on your path, the script says which one comes first. Each
  [release](https://github.com/asmorger/emrys/releases) also has the
  command as one file for Node.
- **With GitHub Issues.** When your team lets emrys create the issues, you
  also need `gh` ([GitHub and GitHub Issues](./github#set-it-up)).
