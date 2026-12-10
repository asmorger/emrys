# Working with an agent

emrys gives an agent the commands. The repository gives it the rules: an
instructions file, and one skill for each step of the process.

## The instructions

`AGENTS.md`, at the root of the repository, is the first file that an
agent reads. It describes the repository, the process, the commands and
the rules. `emrys init` writes a short one, which sends an agent to
`emrys help --agent`: the commands and the rule of the process, as the
installed emrys prints them
([Start a repository with emrys](/reference/features/init),
[Commands](/reference/commands)). The most important rules:

- **Agents type, people approve.** An agent types a decision only on the
  explicit word of the person who owns it, and names that person in the
  commit.
- **One home for each fact.** Behavior is in the specifications, reasons
  in the records, order in the map.
- **Read your context now.** `emrys context <brief or feature>` lists the
  files to read in this step, not from memory.
- **Do not go around a gate.** If a gate or a rule is wrong, correct it
  and record a finding.

## The skills

One skill for each step. Each skill ends at the point where a person
decides, with the one question of that decision. `emrys install` writes
them into your profile or the current folder, in `.agents/skills/` or in
`.claude/skills/` for Claude Code. Their names start with `emrys-`, so
that they do not collide with other skills. `emrys uninstall` removes
them again, and only them. Claude Code, Codex and Pi can also install
them as a plugin, from the package of npm
([Install in your harness](/guide/harnesses)).

| Step | Skill | Starts from | Stops at |
| --- | --- | --- | --- |
| Brief | `emrys-brief` | A request from the Product Owner | Status `proposed` |
| Plan | `emrys-plan` | Status `proposed` | The plan, for the Product Owner |
| Specify | `emrys-specify` | Status `accepted` | The page of pending specifications, for the Product Owner |
| Implement | `emrys-implement` | Status `specified` | It continues with Close |
| Close | `emrys-close` | All specifications pass | The approval of the implementation |
| Fast-forward | `emrys-fast-forward` | A request from the Product Owner, who asks for this route | One review of the brief, the plan and the page of pending specifications |
| Discover | `emrys-discover` | A request that is not a feature of the map | The question "Which candidates enter the map?", for the Product Owner |

## The fast-forward

When you would take most of what the agent suggests, ask for a
fast-forward: `fast-forward a brief for <feature>`. The agent follows
`emrys-fast-forward`. It drafts the brief, the plan and the stubs, marks
its assumptions, and asks you one question. Read the review as you
would read the three: one word covers three decisions, and each commit
says so. See [the process](./process#the-fast-forward).

## A session

A person types decisions, not step names or git commands. In a new
session, `continue <name>` is enough: the agent runs
`emrys brief next <name>`, reads the skill that it names, and works
until the next decision.
