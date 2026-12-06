# Finding: brief check prints no load for a draft

Date: 2026-12-03
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: brief help-for-agents, Brief skill, step 7
About: skill
Status: done

## What happened
Step 7 of the Brief skill says: run `emrys brief check <name>` and tell
the Product Owner the load that it prints, before the question of step 8
("Do you propose this brief?"). On the draft, with 13 example rows, 3
non-goals and 1 open question:

```
$ emrys brief check help-for-agents
ok    docs/briefs/help-for-agents.md (draft)
```

No load. In `app/src/emrys/feature_work.gleam`, the load is a note of the
status `proposed` (`notes: [load(...)]`), so the check prints it only
after the Product Owner has proposed the brief.

## What you expected
The load, before the decision that it informs.

## What you did then
Counted the load by hand from the brief (17, under `PO_LOAD_LIMIT=20`)
and told the Product Owner that number.

## Proposed change to the design
Print the load for a draft too, so that step 7 works as written. Or move
step 7 of the skill after the advance. The first fits the purpose of the
load: a split is cheaper before the brief is proposed.

## Why it is done
`emrys brief check` gives the load of a draft that has a decision to
judge, so step 7 of the Brief skill works as written. Andrew Morger chose
this correction, 2026-12-03 (feature record
`docs/records/features/check/0005-the-load-of-a-draft.md`).
