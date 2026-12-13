# Finding: a Product Owner on a Mac has no Node, and getting it is too heavy

Date: 2026-12-10
Found by: Andrew Morger, written by Claude Code (Opus 5.5)
During: use of emrys by Product Owners, after the release of version 0.7.0
About: other
Status: done

## What happened
The Product Owners of our teams work on Macs, and they do not have Node
installed. emrys needs Node 22 or later: the page "Getting started" of
the site says "Node.js 22 or later, and git", and installs emrys with
`npm install -g emrys`. The skills say the same: "If the command `emrys`
is not found, run `npm install -g emrys`". The release file
`emrys-v<version>.mjs` also runs only with `node`.

Andrew Morger tried the two installs that the Node site (nodejs.org)
gives, on a Mac:

- The `curl` install prompted for Xcode: a large download, an installer
  meant for developers, and prompts that a Product Owner does not
  understand.
- The `.pkg` installer did not ask for Xcode, but `node` and `npm` did
  not work after it until the Node paths were added to the zsh
  configuration by hand. A Product Owner should only read and decide,
and the first thing they meet is a developer setup.

## What you expected
A Product Owner can install emrys and run the steps that are theirs
(brief, fast-forward review, discover, advance) with one small,
familiar install, and with no developer tools.

## What you did then
Nothing in the code. Andrew Morger asked to keep this as a finding.

On 2026-12-12, the brief install-without-node took option 1, with no paid
signing. Each release carries a program of emrys for each system, a single
executable of Node 24, and the scripts `install.sh` and `install.ps1` (client
record 0007). Homebrew and a container image are a non-goal (feature record
packaging/0001). The merge was approved by Andrew Morger on 2026-12-12. The
first release with the programs checks the install by hand on Windows, and
on a clean Mac.

## Proposed change to the design
emrys has no Node dependency of its own (`package.json`: "emrys itself
has no Node dependency"), and its Gleam must also compile to Erlang
(engine record 0002). The command does not need Node to exist; it needs
a runtime on the machine. Options, for a record by the architect:

1. A single native binary for macOS (arm64 and x64), with no runtime to
   install: for example the JavaScript build compiled with
   `bun build --compile` or Deno `compile`, or a Node single executable
   application. Attach it to each release, with a download or a
   one-line `curl` install that only copies the binary. A Homebrew tap
   (`brew install emrys`) helps only a person who has Homebrew already:
   Homebrew itself needs the command line tools of Xcode (confirmed by
   Andrew Morger).
   Verify on a clean Mac that each route needs no Xcode and puts
   `emrys` on the path with no edit of a shell file, and sign and notarize the
   binary so Gatekeeper does not block it.
2. Document the `.pkg` installer from nodejs.org as the route for a
   Product Owner, with the step that adds the Node paths to zsh. This
   is the smallest change, but it still asks a Product Owner to install
   a developer runtime and to edit a shell file.
3. Publish emrys as a container image (Docker or OCI), suggested by
   Andrew Morger, and run it with Apple's `container` tool or with
   Docker Desktop. To explore, and not verified: whether Apple's
   `container` installs on the Macs of our Product Owners (it may need
   Apple silicon and a recent macOS) without Xcode; how the repository
   and git reach the container (a mount of the working folder, and the
   git identity of the person, for the commits of `emrys brief
   advance`); and how the agent of the person runs `emrys` as one
   command, which needs a small wrapper on the path, so the path
   problem above can come back. Docker Desktop is itself a large
   install.

The goal is the same for each option: a Product Owner installs emrys
in one familiar step, with no Xcode, no Homebrew and no edit of a shell
file, and the check is a clean Mac.

Option 1 changes how emrys is packaged (the feature `packaging`), so it
needs a brief, and an engine record of the build and its targets. The
site page "Getting started" and the line "If the command `emrys` is not
found" in each skill change with it.
