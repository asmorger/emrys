# Finding: "flow ready" names .NET, Bobcat, React and Serenity/JS in its checks

Date: 2026-12-02
Found by: agent (Claude Code, Fable 5.2), in the foundation session
During: foundation, `tools/flow ready`
About: command
Status: done

## What happened
`cmd_ready` in `tools/flow` checked for `dotnet`, a `.csproj` file, the
word "bobcat", `package.json`, `@serenity-js` and `react`. This
repository is Gleam, so each of those checks failed.

## What you expected
The kit says that the stack parts are outside `tools/flow`, in the
adapters and the gate steps.

## What you did then
Changed the checks in `tools/flow` to Gleam, dream_test and Node for
this repository (design log).

## Proposed change to the design
In the tool that replaces the scripts, the readiness of a stack is a
question for its adapter (`adapter ready`), not for the core.
