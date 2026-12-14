# Install in your harness

An agent follows the skills of emrys, one for each step of the process.
There are two ways to give them to it:

- **As a plugin of your harness**: Claude Code, Codex or Pi. The harness
  installs the skills from the package of npm, and updates them with each
  release.
- **As files**, with `emrys skills install`, for any other agent (see
  [Getting started](/guide/getting-started#give-your-agent-the-skills)).
  The files do not update: run `emrys skills sync` after an update of
  emrys. It asks no question, and replaces each skill that differs.

Use one of the two, not both: with both, the harness loads each skill two
times. If you ran `emrys skills install` before, run `emrys skills remove` first.

## First, the command

The plugin holds the skills, and not the command `emrys`, which the
skills run. Install it as the page [Getting started](./getting-started)
says: with one line in a terminal, or with `npm install -g emrys`.

Keep the command and the plugin at the same version: update both after a
release. If an agent does not find the command, the skills tell it to
install it in the same way, and your harness asks you before it runs the
line.

## Claude Code

Add the marketplace of emrys, then install the plugin:

```sh
claude plugin marketplace add asmorger/emrys
claude plugin install emrys@emrys
```

With npm 12, the install can fail with `EALLOWREMOTE`: npm 12 refuses by
default a package that it fetches by its address. Allow it for this one
command:

```sh
npm_config_allow_remote=all claude plugin install emrys@emrys
```

In a session, the same is `/plugin marketplace add asmorger/emrys`, then
`/plugin install emrys@emrys`. The plugin is installed for you, in each
of your projects. To share it with a team in one repository, install it
with `--scope project`: Claude Code records it in
`.claude/settings.json`, which you commit.

The skills are `/emrys:emrys-brief`, `/emrys:emrys-plan`,
`/emrys:emrys-specify`, `/emrys:emrys-implement`, `/emrys:emrys-close`
and `/emrys:emrys-fast-forward`. Claude Code puts the name of the plugin
before the name of each skill.

| To | Run |
| --- | --- |
| Update after a release | `claude plugin update emrys@emrys` |
| Update by itself | `/plugin`, then **Marketplaces**, and turn on the automatic update of `emrys`. It is off by default for a marketplace that is not of Anthropic |
| Remove | `claude plugin uninstall emrys@emrys`, then `claude plugin marketplace remove emrys` |

## Codex

Add the marketplace of emrys, then install the plugin:

```sh
codex plugin marketplace add asmorger/emrys
codex plugin add emrys@emrys
```

Codex installs it for you, in each of your projects, and records it in
`~/.codex/config.toml`.

The skills are `emrys:emrys-brief`, `emrys:emrys-plan`,
`emrys:emrys-specify`, `emrys:emrys-implement`, `emrys:emrys-close` and
`emrys:emrys-fast-forward`. Codex puts the name of the plugin before the
name of each skill.

| To | Run |
| --- | --- |
| Update after a release | `codex plugin marketplace upgrade emrys`, then `codex plugin add emrys@emrys` |
| Remove | `codex plugin remove emrys@emrys`, then `codex plugin marketplace remove emrys` |

Codex also reads skills with no plugin, in `.agents/skills` of a
project and in `~/.agents/skills`: `emrys skills install` writes there.

## Pi

Install the package of npm:

```sh
pi install npm:emrys
```

Pi installs it for you, in each of your projects, and records it in
`~/.pi/agent/settings.json`. For one project, add `-l`: Pi records it in
`.pi/settings.json`, which you commit, and loads it once you trust the
project.

The skills are `emrys-brief`, `emrys-plan`, `emrys-specify`,
`emrys-implement`, `emrys-close`, `emrys-fast-forward`,
`emrys-discover`, `emrys-survey` and `emrys-recover`. Call one with
`/skill:emrys-brief`, or let the agent choose it.

| To | Run |
| --- | --- |
| Update after a release | `pi update npm:emrys` |
| Keep one version | `pi install npm:emrys@<version>`. An update skips it |
| Remove | `pi remove npm:emrys`, with `-l` for a project |

Pi also reads skills with no package, in `.agents/skills` of a trusted
project and in `~/.agents/skills`: `emrys skills install` writes there.

## Another agent

Run `emrys skills install`, and choose the folder that your agent reads:
`.agents/skills`, the folder of the open standard of skills, or
`.claude/skills`. What it writes is on the page of the feature
[Install the skills](/reference/features/skills).
