# 0009. A test adapter is a command in the settings, and emrys starts it with no shell

Status: accepted
Date: 2026-12-02
Level: engine
Superseded by:

## Decision or non-goal
Each stack gives the command of its test adapter in `tools/settings.env`:
`ENGINE_ADAPTER` and `CLIENT_ADAPTER`. The words of the command are
separated by spaces, and emrys adds the words of its question to them, for
example `render <feature> pending`. It starts the program with shellout
and no shell, from the root of the repository. What an adapter prints
does not change. `Files` gets one function, `run`, and only the edge
starts a process. The adapter of this repository is one Node script.

## Reason
Andrew Morger, 2026-12-02: "use the settings command". The adapters were
bash files at a fixed path, and Windows cannot start them with no bash.
Alternatives: keep the bash files (Git Bash or WSL on Windows); read the
report of dream_test in emrys (it ties emrys to one test tool, and other
projects need their own). Checked on 2026-12-02: bash and emrys read the
same value for a quoted command with spaces, and shellout can leave the
error stream on the terminal, so that it is not in the answer.

## Consequences
An adapter can be written in any language. A word of the command cannot
have a space in it. The scripts still start `tools/adapters/engine` and
`tools/adapters/client`, which call the Node script until emrys replaces
the scripts. A repository with no command gets a warning.
