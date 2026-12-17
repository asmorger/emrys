# The folders of emrys

emrys keeps its files in three folders. Usually they are at the root,
with these names:

| Folder | What it holds |
| --- | --- |
| `docs` | The map, the briefs, the records, the findings, the discovery notes, the foundation checklists and the reports |
| `templates` | The templates of `emrys brief new`, `emrys record new` and the other commands that create a file |
| `tools` | The test adapters of the stacks |

A repository can have an order of its own, for example folders with
numbers, where each kind of content has one place. The table `[paths]`
of [`emrys.toml`](./settings) then says where each of the three folders
is:

```toml
[paths]
docs = "30-specifications/33-emrys"
templates = "60-engineering/templates"
tools = "60-engineering/tools"
```

Each value is a path from the root, and it names the folder itself. With
the lines above, the map is
`30-specifications/33-emrys/feature-map.yml`, a brief `x` is
`30-specifications/33-emrys/briefs/x.md`, and the template of a brief is
`60-engineering/templates/brief.md`.

A folder with no line stays at the root, with its name. A team can move
one folder and keep the other two.

## What follows the folders

Each command reads, writes and prints the real path of a file. git gets
the real path too. Thus the commit of `emrys brief advance` holds the
brief and the specifications, and the check for a proposed record reads
the records where they are.

- `emrys stack new` writes the adapter of the stack in the folder of the
  tools, and the table of the stack names that path.
- With no `model_folder`, the architecture model is the folder
  `architecture` in the folder of the documents.
- The folders of the stacks and `model_folder` do not follow: each is a
  path from the root, as before.

## Move the folders of a root

No command moves the files. Do these steps on a branch:

1. Run `emrys settings migrate`, if the root has `tools/settings.env`.
   It writes `emrys.toml` and deletes the old file
   ([the settings](./settings)). Only `emrys.toml` can move a folder.
2. Move each folder with git, for example
   `git mv docs 30-specifications/33-emrys`.
3. Add the table `[paths]` to `emrys.toml`, with one line for each
   folder that you moved.
4. Correct each setting that names a path in a moved folder: the
   adapter and the install command of each stack, the gate, and
   `model_folder`.
5. Run `emrys check` and `emrys ready`. Then commit.

`emrys init` writes the three folders at the root. For a new root with
another order, run `emrys init`, and then do the steps above.

## The skills and the instructions for an agent

The skills and the starting `AGENTS.md` name the folders as `docs/`,
`templates/` and `tools/`. They do not change with the table. Thus
`emrys help --agent` gives one line for each folder that is not at the
root:

```text
The folder docs of emrys is 30-specifications/33-emrys.
```

An agent reads these lines, and takes a path of a skill from there. The
paths that the commands print are always the real ones.

## When a value has a fault

A value must be a folder of the repository. `emrys check` gives a fault
for a value that leaves the repository, such as `../other`, and for a
name that is not one of the three. The other commands then read that
folder at the root.

Do not use a symlink in place of the table. git does not follow a
symlink to a folder, so the commits of `emrys brief advance` do not
hold the files behind it.

Engine record 0046 gives the reasons.
