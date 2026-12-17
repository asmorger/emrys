# Finding: the prompts of the templates ignore the folders that a project already has

Date: 2026-12-17
Found by: Andrew Morger
During: the setup of the bobcat and serenity-js adapters
About: template
Status: done

## What happened
`emrys stack new <name> <template>` always uses the folder `specs/<name>`.
The prompt `tools/adapters/<name>.md` tells the agent to create the
specification project there. It says nothing about the conventions of the
project.

The prompt also forbids the correction. It says "Do not change" the adapter
and the settings of the stack. Both hold the folder:

- `folder` in `emrys.toml`.
- The constant `project` in the adapter of serenity-js, and the constants
  `Project` and `Folder` in the adapter of bobcat.

The template dream_test has the same fixed folder, in `folder` and `root`.

## What you expected
The agent follows the conventions that the project has. For example, when the
specifications of a project are in `backend/tests/specs/Project.Specs/`, the
new specification project follows that form.

## What you did then
Recorded this finding. The templates did not change.

## Proposed change to the design
Andrew Morger, 2026-12-17: "Add guidance to the prompt file to follow any
established project conventions."

- The prompt tells the agent to look for the conventions first: the folders
  of the tests, and the names of the projects. With none, the agent uses
  `specs/<name>`.
- The prompt permits a change of the folder, and names each place that must
  agree: the settings of the stack, the adapter, the stack record, the example
  and the ignored folders.
- The three templates get the same guidance.

An alternative for a person to decide: `emrys stack new` takes the folder as
an option, and writes it in each place. The agent then corrects no path.

## Why it is done
`emrys stack new` has the option `--folder`, and the prompt of each template
tells the agent to follow the conventions of the project. The brief
templates-fit-a-project made the change (Andrew Morger, 2026-12-17).
