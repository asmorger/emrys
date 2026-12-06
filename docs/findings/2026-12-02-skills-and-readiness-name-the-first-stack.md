# Finding: the skills and the readiness list name the first stack

Date: 2026-12-02
Found by: agent (Claude Code, Opus 5.5), in a review of the repository
During: foundation, before the first brief
About: skill
Status: done

## What happened
The Plan skill called the client "the React application". The Specify
skill said that a client stub is "a specification whose tasks have a
description and no implementation", which is Serenity/JS. The Close
skill said that a specification name is a method name. The readiness
list asked for .NET, Bobcat and React, and referred to
`examples/dotnet-react/`, which is not here. `tools/flow` had default
file patterns for C# and TypeScript, and a message that named
"increment 0" in `docs/discovery`.

## What you expected
Text that fits the stack of this repository, as `AGENTS.md` does.

## What you did then
Corrected each file, on the word of the architect (design log). The
steps of the process did not change. The table "Contract changes" and
its code in `tools/flow` stay: they are off here.

## Proposed change to the design
A skill says what a stub or a name is for, and refers to the stack
records for the form. Then a different stack changes the records only.

## Why it is done
2026-12-03, on the word of Andrew Morger, after the brief
stack-agnostic-adapter. The Specify, Plan, Implement and Close skills say
what a stub, a stack, a test and a name are for, and refer to the stack
records and `tools/settings.env` for the form: they name no language,
test tool or folder. The stack records of this repository give each
form (engine records 0001, 0012, 0014, 0019; client record 0001), so a
repository on another stack changes its records and its settings, and
not the skills. The readiness assumptions A2, A3 and A5 say the same.
