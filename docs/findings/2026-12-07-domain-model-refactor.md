# Finding: the core keeps its domain as text, and checks it again and again

Date: 2026-12-07
Found by: Claude Code (Opus 5.5), with Andrew Morger
During: a review of the domain model of the core, no brief
About: other
Status: done

## What happened
A review of `app/src` from the views of Scott Wlaschin ("make invalid
states unrepresentable", "parse, don't validate") and Vladimir Khorikov
(a functional core and an imperative shell, the domain apart from the
words that a person reads) found five places where the core keeps its
domain as text:

1. The Feature Map: a horizon, an area, a limit and an owner are text,
   and "" means none. Each command compares `"now"` or `"shipped"` again.
2. A brief is `#(String, String)`, and about twenty calls read its line
   "Status" again from the text. A record that is superseded need not
   name the record that supersedes it. The settings are read as text in
   each module that needs one.
3. The order of the statuses is found again outside the kind (see the
   finding `kind-names-outside-the-kind`).
4. A fault is a sentence from the moment it is found, with its path and
   its marks "ok" and "FAIL".
5. `brief advance` mixes the questions to git, the decision, the writes
   and the undo of a write in one module.

## What you expected
The rules of the process, kept by the compiler where it can: a value that
the core holds is one that its checks accept.

## What you did then
Andrew Morger, as architect, 2026-12-06, decided to make all five
changes, in that order, on the branch `refactor/domain-model`, and on
2026-12-07 five more from a second review. The
specifications keep what they say; a change of wording is allowed if it
makes a fault message better, and each changed sentence or recorded case
is listed for him. No sentence and no recorded case changed. The branch
merged on 2026-12-07, approved by Andrew Morger, and its discovery note
was deleted with the merge. Open for the Product Owner: a brief name
outside `docs/briefs`, and a feature of the map with the id "none".

## Proposed change to the design
Engine record 0028, and the skill `.claude/skills/gleam/SKILL.md`.
