# Finding: the command-line prototype: the same form works, and the run does not fail

Date: 2026-12-02
Found by: agent (Claude Code, Fable 5.2), in the foundation session
During: foundation, the two prototypes
About: test tool
Status: done

## What happened
The command-line specifications have the same form as the core: an
`it` in a Gleam file, and `pending` for a stub. `tools/adapters/client
render usage all` printed the two sentences from the report of the run.
A pending specification in the core did not fail the run. A `pending` in
`specs/test/command` itself was not added: the mechanism is the same.

## What you expected
READINESS: the report shows the sentence as pending, and the run does
not fail. Both are true.

## What you did then
Rewrote client record 0001 (proposed).

## Proposed change to the design
none

## Why it is done
It proposes no change. Client record 0001 has the result.
