# Finding: ready and the page of pending specifications need the tools of the stacks, which a Product Owner does not have

Date: 2026-12-12
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: the onsite of a team, 2026-12-09 and 2026-12-10, where emrys was set up on four repositories of the team. Noted offline, written here on 2026-12-11
About: command
Status: done

## What happened
`emrys ready` runs the gate (`GATE` in `tools/settings.env`) and asks
each adapter (`app/src/emrys/ready.gleam`, function `gate`). In the
repositories of the team, the gate builds and tests the solutions, and
that needs .NET or Node and the test tools of the stacks. A Product
Owner has none of them, so `ready` fails on their computer. The
guidance says to run `emrys ready` before the first task.

Found while writing this finding, and not tried on the computer of a
Product Owner: `emrys feature pending`, the page that the Product Owner
reads to review the specifications, also asks the engine adapter to
render the page (`app/src/emrys/feature_pages.gleam`, `adapter.ask`
with `render`). `emrys feature specs`, `emrys feature check <feature>` and
`emrys brief close` ask an adapter too.

## What you expected
A Product Owner runs the steps that are theirs (brief, discover, the
review of a fast-forward, advance) with git and emrys only, and no tool
of a stack.

## What you did then
Nothing in the code.

On 2026-12-12, the brief product-owner-without-stack-tools made the mode.
`emrys role product-owner` keeps the role in `~/.config/emrys/role`, a file
of the home of the person (engine record 0035). For a Product Owner,
`emrys ready` checks git, the map, the templates, the settings and the
three skills, and runs no gate and no adapter. The pending page is kept in
the brief: a developer writes it with `emrys brief pending <name>`, and a
Product Owner reads it with `emrys feature pending`. A command that needs a
tool of a stack refuses with exit code 2 and says that a developer runs it.
The role is not a permission (feature record product-owner-mode/0001). The
merge was approved by Andrew Morger on 2026-12-12. The test on a clean
computer with no stack tool comes with the first release that has the
programs of install-without-node.

## Proposed change to the design
- A mode for a Product Owner, set on the computer of the person and not
  in the repository. In it, `emrys ready` checks only what the steps of
  a Product Owner need: git, the map, the templates and the skills. It
  does not run the gate or an adapter.
- A command that needs an adapter, in that mode, says that a developer
  runs it. It does not fail with the fault of a tool.
- Decide how the Product Owner reads the pending specifications with no
  adapter. For example, a page that a developer renders and commits, or
  a page that emrys renders from the names of the stubs only.
- Test it on a clean computer with no stack tool. This follows the
  finding `po-macs-have-no-node`, which removes the need for Node from
  emrys itself. Do the two together.
