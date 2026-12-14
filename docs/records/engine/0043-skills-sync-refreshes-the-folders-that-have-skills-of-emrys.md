# 0043. skills sync writes the skills again in the folders that have them, and removes the retired names

Status: accepted
Date: 2026-12-14
Level: engine
Superseded by:

## Decision or non-goal
`emrys skills sync` asks no question. With no option, it looks in four
folders: `.agents/skills` and `.claude/skills`, in the home folder and in
the current folder. A folder is found when it holds a skill of emrys. In
a found folder it writes each skill of its version, and it removes each
retired skill. A retired skill is a name in a list of the core,
`skill_texts.retired`: the names that a version of emrys shipped and that
this version no longer has. `--place` and `--structure` name one folder
in place of the search.

## Reason
The brief reinstall-with-no-questions, Andrew Morger, 2026-12-13 and
2026-12-14: an agent or a script must refresh the skills after an
upgrade, and `emrys skills install` needs a terminal (client record
0005). The four folders are the ones that `emrys skills install` writes
and that `emrys ready` reads. The name is the only proof that emrys wrote
a folder (feature record skills/0003), so a list of names, and not the
prefix `emrys-`, says what to remove. Rejected:
- Options on `emrys skills install`: a command that asks, and that also
  does not ask, has two acts in one name.
- A search of the whole disk, or of the folders of each harness: emrys
  knows no harness outside these two structures (feature record
  init/0001).
- A file that says where emrys installed: a person can copy or move a
  folder, and the file then says a thing that is not true.

## Consequences
An upgrade is one command with no terminal. A person who changed a skill
of emrys loses that change at the next sync, and the command names each
skill that it replaced. A brief that removes or renames a skill adds the
old name to `skill_texts.retired`. `emrys skills remove` does not read
that list: it removes the names of its version, as before.
