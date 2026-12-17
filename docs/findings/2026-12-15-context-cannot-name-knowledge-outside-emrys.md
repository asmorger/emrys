# Finding: emrys context cannot name knowledge that exists outside emrys

Date: 2026-12-15
Found by: Claude Code, in the session of the repository arete_cipher_cli, on the request of Andrew Morger. Written here by Claude Code (Fable 5.2)
During: the plan to adopt emrys in arete_cipher_cli. Tests of emrys 0.9.0 in scratch git repositories, 2026-12-15
About: command
Status: open

## What happened
`emrys context <feature>` gives `AGENTS.md`, the map, the records,
the model and the specifications. For a feature with the horizon
"built", nothing can point to the requirements that the repository has
already.

arete_cipher_cli has approximately 3,150 OpenSpec scenarios in 40
capabilities, and 44 architecture decision records in
`60-engineering/61-architecture/adr`. An agent can plan a change and
see none of them.

One alternative was tried: `MODEL_DIR` on the folder of the
architecture. Then `context` lists the files of that folder for the
feature. Thus each of the 44 records is listed for each brief.

## What you expected
A feature of the map can name the files or folders, outside emrys,
that an agent must read for that feature.

## What you did then
Nothing in the code. The finding is recorded only.

## Proposed change to the design
Not decided. Suggested by the reporter: an optional list of paths on a
feature of the map, for example `reads: [...]`, which `context`
prints. This is near the finding
`2026-12-12-no-skill-reads-a-folder-of-requirements`.
