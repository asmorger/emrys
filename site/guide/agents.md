# Working with an agent

emrys gives an agent the commands. The repository gives it the rules: an
instructions file, and one skill for each step of the process.

## The instructions

`AGENTS.md`, at the root of the repository, is the first file that an
agent reads. It describes the repository, the process, the commands and
the rules. `emrys init` writes a short one. It sends an agent to
`emrys help --agent`, the commands and the rule of the process as the
installed emrys prints them, and it gives seven rules that say when an
agent uses emrys: for example, that new behavior starts with a brief,
and not with code
([Start a repository with emrys](/reference/features/init),
[Commands](/reference/commands)).

emrys owns one section of `AGENTS.md`: the lines from
`<!-- emrys:start -->` to `<!-- emrys:end -->`. Write your own text
outside these two marks. After an update of emrys, run `emrys agents
sync`: it writes the section again, also when you changed it, and it
changes no other line. If your file has no section, the command adds it
at the end.

The most important rules:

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
decides, with the one question of that decision. `emrys skills install` writes
them into your profile or the current folder, in `.agents/skills/` or in
`.claude/skills/` for Claude Code. Their names start with `emrys-`, so
that they do not collide with other skills. `emrys skills remove` removes
them again, and only them. Claude Code, Codex and Pi can also install
them as a plugin, from the package of npm
([Install in your harness](/guide/harnesses)).

Each skill sends the agent to `emrys help --agent` before its first
command, so that the agent asks the installed emrys and does not guess. A
new version of the skills reaches your agent when you
[update them](./harnesses#after-each-update-of-emrys). The skills of the Product Owner, `emrys-brief`,
`emrys-fast-forward` and `emrys-discover`, show the brief formatted for
reading and say a result in plain words, with no command and no word of
git ([Skills that speak plainly](/reference/features/plain-skills)).
Each skill also tells the agent to write in ASD-STE100, Simplified
Technical English. `emrys brief check` warns about each sentence of Part 1
of a brief with more than 25 words. The warning stops no command.

| Step | Skill | Starts from | Stops at |
| --- | --- | --- | --- |
| Brief | `emrys-brief` | A request from the Product Owner | Status `proposed` |
| Plan | `emrys-plan` | Status `proposed` | The plan, for the Product Owner |
| Specify | `emrys-specify` | Status `accepted` | The page of pending specifications, for the Product Owner |
| Implement | `emrys-implement` | Status `specified` | It continues with Close |
| Close | `emrys-close` | All specifications pass | The approval of the implementation |
| Fast-forward | `emrys-fast-forward` | A request from the Product Owner, who asks for this route | One review of the brief, the plan and the page of pending specifications |
| Discover | `emrys-discover` | A request that is not a feature of the map | The question "Which candidates enter the map?", for the Product Owner |
| Survey | `emrys-survey` | An upstream source of requirements that has a structure | The question "Is this survey correct?", for the person who knows the source |
| Recover | `emrys-recover` | One part of a codebase that existed before emrys, such as an aggregate or a page | The question "Which candidates enter the map, and is each sentence what the code must do?", for the Product Owner |

## The fast-forward

When you would take most of what the agent suggests, ask for a
fast-forward: `fast-forward a brief for <feature>`. The agent follows
`emrys-fast-forward`. It drafts the brief, the plan and the stubs, marks
its assumptions, and asks you one question. Read the review as you
would read the three: one word covers three decisions, and each commit
says so. See [the process](./process#the-fast-forward).

## The hand-off

A Product Owner and a developer often work on two computers. With
`hand_off = true` in `emrys.toml`, `emrys brief advance` pushes each
branch that a decision changed to the remote of main. A brief that the
Product Owner proposes is then on the remote, and the agent says that the
developers can see it. On another computer, `emrys brief next <name>`
fetches the remote and names the branch of the brief. emrys never forces a
push, and a push that fails stops nothing
([Hand a brief to the developers](/reference/features/hand-off)).

## A session

A person types decisions, not step names or git commands. In a new
session, `continue <name>` is enough: the agent runs
`emrys brief next <name>`, reads the skill that it names, and works
until the next decision.
