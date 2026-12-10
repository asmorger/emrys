# Finding: an agent in a repository of a user guesses the commands, and a guessed --json gets a wrong answer

Date: 2026-12-10
Found by: Claude Code (Fable 5.2)
During: a question of Andrew Morger, on main, with no brief: "Watching an llm try to interact with the emrys cli is painful. It tries to guess commands, it doesn't know about the `json` features."
About: command
Status: open

## What happened
Andrew Morger watched an agent use emrys in a repository of a user. It
guessed the names of commands, and it did not know which command
answers in JSON. I ran emrys 0.6.0 as that agent would, in an empty
folder with `git init`, and found three causes.

1. No instructions file comes with emrys. `emrys init` wrote
   `docs/feature-map.yml`, three templates, `tools/settings.env` and
   two `.gitkeep` files, and no `AGENTS.md`. The page
   `site/guide/agents.md` says that `AGENTS.md` "is the first file that
   an agent reads", and that it "describes the repository, the process,
   the commands and the rules". Three of the skills that `emrys
   install` writes name `AGENTS.md`. The table from a question to its
   command is only in the `AGENTS.md` of this repository.

2. No skill says to ask emrys for its commands. The six skills load at
   their own step. None of them names `emrys help`, and none names
   `--json`. Before a skill loads, the agent has only the name `emrys`.

3. An option that a command does not have is read as an argument, or
   as a word of the command. Only `emrys help --json` answers in JSON.

   ```
   $ emrys map next --json
   FAIL  Area "--json" is not in docs/feature-map.yml.
   [exit 1]
   $ emrys map render --json
   "map render --json" is not a command of emrys. Run "emrys help" to see the commands.
   [exit 2]
   ```

   The first answer is a report with a fault, with exit code 1, and
   not a refusal. Neither answer says that the command has no option
   `--json`, and neither names the options that it has.

A wrong word of a command is answered well: `emrys map nxt` gives
`Did you mean "emrys map next"?`, with exit code 2.

## What you expected
A refusal with exit code 2 that names the option and the options of
the command. And one place, that the installed emrys writes or prints,
where an agent reads the commands before it types one.

## What you did then
Answered the question, and changed nothing. On the word of Andrew
Morger, wrote this finding and drafted the brief `help-for-agents` on
the route fast-forward, for causes 1, 2 and 3.

## Proposed change to the design
- A word that starts with `--` and that the command does not declare
  is refused, with exit code 2. The refusal names the options of the
  command.
- emrys prints a text for an agent from its table of commands: each
  question with its command, the exit codes, and which command answers
  in JSON. `emrys init` writes an `AGENTS.md` that says to run it
  first.
- Not in the brief, for a later decision: `--json` for the commands
  that an agent reads (`map next`, `brief next`, `context`, `feature
  specs`, `finding list`, `check`), and the files `llms.txt` and
  `llms-full.txt` on the documentation site.
