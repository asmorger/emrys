# Finding: under the delegation, the agent wrote Part 2 before "proposed"

Date: 2026-12-02
Found by: agent (Claude Code, Opus 5.5)
During: brief check-map, Brief skill
About: skill
Status: done

## What happened
The agent wrote the two parts of `docs/briefs/check-map.md` in one step,
and then advanced to proposed. The Brief skill says: do not write Part 2
in this step. `flow brief advance` did not see it.

## What you expected
The status proposed has Part 1 only.

## What you did then
Read Part 2 again in the plan step, completed the searched words, and
continued. Nothing was undone.

## Proposed change to the design
`brief check` warns when Part 2 is filled at the status draft.

## Why it is done
The proposed change exists: since the brief brief-check-title
(commit 8bdd8ef, 2026-12-03), `emrys brief check` gives "warn
<path>: Part 2 has text at draft. The developer writes it after the
Product Owner proposes the brief.", and the specification "answers "ok"
for a draft with a row in "Verified facts", and warns that Part 2 has
text at draft ..." states it. The Brief skill runs `brief check` before
the question "Do you propose this brief?", so the warning comes before
the decision. `emrys brief advance` does not repeat it; Andrew Morger,
2026-12-03, chose to mark the finding done without that change.
