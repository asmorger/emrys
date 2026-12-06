# Finding: a changed sentence whose test reads the code cannot fail before the code changes

Date: 2026-12-06
Found by: agent (Claude Code, Opus 5.5)
During: brief fast-forward, skill emrys-specify, step 5
About: skill
Status: open

## What happened
The brief fast-forward adds a sixth skill, so four sentences of the
feature skills changed from "the five skills" to "the six skills", or
name emrys-fast-forward: `install_test.gleam` (three) and
`uninstall_test.gleam` (one). Step 5 of emrys-specify says: add an
example that fails under the old meaning, confirm that it fails before
the code changes, or mark it as pending. The bodies of these tests read
the skills from `skill_texts.all` (`specs/test/support/install.gleam`,
`skills_in` and `wrote`), so they pass with five skills and with six.
No example can fail before the code without a failing gate, and pending
would take the tests of install and uninstall out of the gate until the
implementation.

## What you expected
A way to state a changed sentence that the gate shows as not yet true,
with no loss of the test that exists.

## What you did then
Changed the four sentences, kept their bodies, and told the Product
Owner below the page of pending specifications. The implementation adds
the name of the sixth skill to the test of install, so that the
sentence is checked by a value that the test holds, not by the code.

## Proposed change to the design
Step 5 of emrys-specify gives a third way: when the test reads the value
from the code, the sentence changes now and the Implement step adds the
literal value to its test; the Product Owner sees the list.
