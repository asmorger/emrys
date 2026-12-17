# Install in your harness

[Getting started](./getting-started#_2-give-your-agent-the-skills) gives
the install for each harness. This page says what comes after it: how to
update the skills, share them with a team, and remove them.

There are two ways to give an agent the skills. Use one, not both.

| Way | For | Who updates it |
| --- | --- | --- |
| The plugin | Claude Code, Codex and Pi | Your harness |
| Files, with `emrys skills install` | Any agent | You, with `emrys skills sync` |

Both hold the same nine skills ([the list](./agents#the-skills)). Neither
holds the command `emrys`, which the skills run: install it first.

**One copy for each person.** A team can keep the skills in the repository,
or each person installs them. Decide it one time, and tell each person. With
both copies:

| Harness | What happens |
| --- | --- |
| Claude Code | With files, [your copy wins](https://code.claude.com/docs/en/skills) over the one of the repository, also when it is older |
| Codex | [Both can appear](https://learn.chatgpt.com/docs/build-skills) in the list of skills |
| Pi | It warns about the two copies |

To change from files to the plugin, run `emrys skills remove`, then
install the plugin.

## After each update of emrys

Keep the skills at the version of the command:

| You have | Run |
| --- | --- |
| The plugin in Claude Code | `claude plugin update emrys@emrys` |
| The plugin in Codex | `codex plugin marketplace upgrade emrys`, then `codex plugin add emrys@emrys` |
| The package in Pi | `pi update npm:emrys` |
| Files | `emrys skills sync` |

Then start a new session of your agent. In a repository, run
`emrys agents sync` too: it updates the section of emrys in `AGENTS.md`.

## Claude Code

| To | Run |
| --- | --- |
| Install for you, in each project | `claude plugin marketplace add asmorger/emrys`, then `claude plugin install emrys@emrys` |
| Share it in one repository | Add `--scope project` to the install. Commit `.claude/settings.json` |
| Update it with no command | `/plugin`, then **Marketplaces**, and turn on the automatic update of `emrys`. It is off at the start |
| Remove it | `claude plugin uninstall emrys@emrys`, then `claude plugin marketplace remove emrys` |

Call a skill with `/emrys:emrys-brief`, or let the agent choose it.

**The install fails with `EALLOWREMOTE`.** npm 12 refuses a package that
it fetches by its address. Allow it for this one command:

```sh
npm_config_allow_remote=all claude plugin install emrys@emrys
```

## Codex

| To | Run |
| --- | --- |
| Install for you, in each project | `codex plugin marketplace add asmorger/emrys`, then `codex plugin add emrys@emrys` |
| Remove it | `codex plugin remove emrys@emrys`, then `codex plugin marketplace remove emrys` |

The name of a skill is `emrys:emrys-brief`.

## Pi

| To | Run |
| --- | --- |
| Install for you, in each project | `pi install npm:emrys` |
| Share it in one repository | `pi install -l npm:emrys`. Commit `.pi/settings.json`. Pi loads it when you trust the project |
| Keep one version | `pi install npm:emrys@<version>`. An update skips it |
| Remove it | `pi remove npm:emrys`, with `-l` for a project |

Call a skill with `/skill:emrys-brief`, or let the agent choose it.

## Files, for any agent

| To | Run |
| --- | --- |
| Install | `emrys skills install` |
| Update | `emrys skills sync` |
| Remove | `emrys skills remove` |

`emrys skills install` asks two questions:

- **Where:** your profile, for each repository, or the current folder, for
  this one. To share the skills with a team, choose the current folder, and
  commit the files.
- **Which folder structure:** `.claude/skills` for Claude Code, or
  `.agents/skills`, the folder of the open standard. Codex and Pi read that
  one too.

The install keeps a skill that you changed, unless you answer yes. The
sync asks no question, so a script can run it. It replaces each skill that
differs, **also one that you changed**. The remove deletes only the skills
of emrys.

The exact rules are on the page of the feature
[Install the skills](/reference/features/skills).
