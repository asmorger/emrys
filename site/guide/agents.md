# Working with an agent

emrys gives an agent the commands. The repository gives it the rules: an
instructions file, and one skill for each step of the process.

## The instructions

`AGENTS.md`, at the root of the repository, is the first file that an
agent reads. It describes the repository, the process, the commands and
the rules. The most important rules:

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

One skill for each step, in `.agents/skills/`. Each skill ends at the
point where a person decides, with the one question of that decision.

| Step | Skill | Starts from | Stops at |
| --- | --- | --- | --- |
| Brief | `brief` | A request from the Product Owner | Status `proposed` |
| Plan | `plan` | Status `proposed` | The plan, for the Product Owner |
| Specify | `specify` | Status `accepted` | The page of pending specifications, for the Product Owner |
| Implement | `implement` | Status `specified` | It continues with Close |
| Close | `close` | All specifications pass | The approval of the implementation |

## A session

A person types decisions, not step names or git commands. In a new
session, `continue <name>` is enough: the agent runs
`emrys brief next <name>`, reads the skill that it names, and works
until the next decision.
