# 0005. emrys install asks on the terminal with a blocking read of the standard input

Status: accepted
Date: 2026-12-06
Level: client
Superseded by:

## Decision or non-goal
On Node, `ask` of `Files` (engine record 0024) writes the question and
reads one line from the standard input with `fs.readSync`, so that the
core stays synchronous. `terminal` is `process.stdin.isTTY`. A read of 0
bytes (Ctrl-D) is the end of input. The command line has no
specification of a person who answers: only of the refusal with no
terminal.

## Reason
Andrew Morger, 2026-12-06: the brief install-skills asks two questions and
has no options to answer them. `readline` of Node answers only through a
promise, and the core of emrys is synchronous on two targets (engine
record 0002). A blocking read gave each answer, and 0 bytes for Ctrl-D,
under a pseudo-terminal on macOS with Node 24 (brief install-skills,
"Verified facts"). A specification with a pseudo-terminal needs `script`,
whose options differ on macOS and Linux, and which Windows does not have.

## Consequences
The engine specifications cover each answer; the command line covers only
"no terminal". A blocking read of the console on Windows is not verified
by a test: the first release on Windows checks it by hand.
