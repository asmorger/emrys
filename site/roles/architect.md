# For architects

You own **how** the system is built: the decisions of each stack, the
architecture model, and the approval of each implementation. emrys calls
you only when a change needs you, through its review triggers.

## What is expected of you

| When | Your decision |
| --- | --- |
| A plan says "Architecture: yes" | **Accept** the new record of the stack, before the code is built on it |
| A plan says "Breaking: yes" | Review the breaking change |
| The implementation passes its specifications | **Approve** it, or the lead developer does |

A fast-forward of the Product Owner does not accept a record of a stack:
the change stops at `accepted` until you do.

When your team merges with pull requests, your word "approved" is a
commit on the branch of the implementation, with your name. It changes
no file. It must be on the host before a person merges: the command says
when to push it. Use a merge commit, because a squash loses your approval.

## Records of the stacks

A record keeps one decision and its reason, in `docs/records/<stack>`,
as an [Architecture Decision Record](https://adr.github.io/). A later
record supersedes an earlier one, and does not change it. Each later
brief reads the records of its stacks with `emrys context`, so an agent
learns why the system is as it is before it changes it.

Each stack has at least one record that says how a specification carries
its feature id, and how a pending specification is written: `emrys
ready` asks for it.

[Concepts: records](/guide/concepts#records) gives the four levels.

## The architecture model

The model is a [LikeC4](https://likec4.dev/) model in `model_folder`. emrys
asks for one before the first brief, names it in the context of each
brief, and `emrys brief close` compares "Architecture: yes" with the
files of the model that the change touched.

A gate can check more: the containers of the model against the imports
of the code, and the views of a change against the process. [Concepts:
the architecture model](/guide/concepts#the-architecture-model) gives
more.

## The technical foundation

Before the first brief, a person supplies the foundation: the stacks,
their test adapters, their records, the model and the gate. `emrys ready`
lists what is missing. This is outside the brief process, and usually
your work.

A foundation checklist lists the tasks underneath, such as secrets,
logging or the rules for personal data, for each stack and for the
project. You own it, and each item gets an ending. See
[Starting a new project](/guide/new-project#_3-the-foundation-checklist).

## Read next

- [Test adapters](/guide/adapters) and [Settings](/reference/settings).
- [Several roots in one repository](/guide/roots) and
  [Large products: areas](/guide/areas).
- [For developers](./developer): the map of the rest of this site.
