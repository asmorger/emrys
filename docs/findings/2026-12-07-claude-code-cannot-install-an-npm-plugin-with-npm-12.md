# Finding: Claude Code cannot install the plugin of emrys from npm with npm 12

Date: 2026-12-07
Found by: Claude Code (Opus 5.5)
During: the check by hand of the release v0.4.0, after brief harness-plugins
About: other
Status: open

## What happened
With a Claude Code config of its own (`CLAUDE_CONFIG_DIR` in a temporary
folder) and npm 12.2.0, `claude plugin marketplace add asmorger/emrys`
worked, and `claude plugin install emrys@emrys` failed: "Could not download
emrys@0.4.0 from the npm registry: code EALLOWREMOTE". npm 12 sets
`allow-remote` to `none` by default, and refuses a package that it fetches
by a URL. With `npm_config_allow_remote=all` for that one command, the
install worked, and `claude plugin details emrys@emrys` listed the six
skills of 0.4.0. Codex (`codex plugin add`) and Pi (`pi install
npm:emrys`) installed the same package with no change.

## What you expected
That an npm source of a marketplace installs as the docs of Claude Code
say, with the npm of the person (client record 0006). The docs of npm 12
say that a tarball on the host of the registry is still allowed; what
Claude Code asks of npm was not read.

## What you did then
The page "Install in your harness" of the site gives the command with
`npm_config_allow_remote=all`. The plugin and the marketplace did not
change.

## Proposed change to the design
None in emrys for now: the fault is between Claude Code and npm 12, and a
report goes to Anthropic. If it stays, the marketplace of Claude Code could
take another source than npm, for example a folder of the public
repository that holds the plugin, with a new client record.
