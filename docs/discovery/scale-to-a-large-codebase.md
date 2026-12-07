# Discovery: how emrys scales to a large codebase

Expires: when each item below has a brief, a record, a finding, or is
dropped. This note is not a requirement. A person decides each item.

Asked by Andrew Morger, 2026-12-06: emrys manages a large monolith with
hundreds of features. Where does it break, and what becomes difficult?

Written by Claude Code (Fable 5.2), from a reading of the code and of
this repository on 2026-12-06. Nothing here was measured on a large
repository.

## The answer in one paragraph

The cost of the commands does not break: each one reads the files one
time, and thousands of specification files stay cheap. What breaks is
each thing that emrys keeps as one for the whole repository: one map,
one Product Owner, one list of records for each stack, one gate.

## Where it breaks, the first to hurt first

| # | What breaks | Why | Where |
| --- | --- | --- | --- |
| 1 | The context grows with the age of the repository, and not with the size of the change | `emrys context` lists each record in force of the product and of each stack of the brief, and each file of the architecture model. The rule "Read only your context, and read it now" makes the reading necessary. There is no level between a stack and a feature | `app/src/emrys/context.gleam` |
| 2 | Nothing leads from a feature to its code | The context gives specifications and records, and no source file. In a large codebase, to find the code is the main cost and the main risk of each change | `app/src/emrys/context.gleam` |
| 3 | The roles and the limits are for one team | A feature has no owner of its own. Since engine record 0026, a feature names its area, and an area can have its own limit of "now" beside `NOW_LIMIT`, and an owner, named in the commit of a decision that another person takes; `emrys map render` gives one table for each area. `--by` takes any name, so nothing joins a decision to the person who owns the feature | `app/src/emrys/feature_map.gleam`, `map_next.gleam`, `brief_advance.gleam`, `tools/settings.env` |
| 4 | The gate needs a fast full run | `tools/precommit` runs all steps after each small step. emrys asks an adapter for `results <feature>`, but the adapter of this repository runs the full suite and then filters the report. `emrys check` makes a fault of a file that is not changed into a warning; the tests have no such rule | `tools/precommit`, `tools/adapters/emrys.mjs`, `app/src/emrys/checks.gleam` |
| 5 | Two branches take the same record number | The number of a new record is the highest of the folder, and one. Two branches make two files with the same number and different names. git merges them with no conflict, and the check of a record does not look for a number that is used two times. "Engine record 0026" then names two records | `app/src/emrys/new_record.gleam`, `record.gleam` |
| 6 | "One brief in work for each feature" has a price on each side | With large features, such as "billing", a team works one brief at a time. With small features, the map has a thousand entries, and item 3 is worse | `AGENTS.md`, Rules |
| 7 | A codebase that exists cannot enter the map | A feature that is `shipped` with no specification is a fault. The features of a monolith exist, and their tests carry no feature id. No horizon says "it exists, and it has no specification yet" | `app/src/emrys/feature_check.gleam` |
| 8 | Work across features is outside the process | A migration of the data, an upgrade of a library and a rename have no route with a brief (finding `no-route-for-a-rename-across-features`). This work is rare here. In a monolith it can be a large part of all work | `AGENTS.md`, "What this process does not cover" |

## What was verified (2026-12-06)

| Fact | Source |
| --- | --- |
| `emrys context feature` prints 51 lines, and 30 of them are records of the product and of the two stacks, with 12 features in the map | `node app/bin/emrys.mjs context feature` |
| The context reads `after` one level deep, and finds a specification by file: a file that carries the id is listed whole | `feature_lines` and `specifications` in `context.gleam` |
| The faults of a record are its status, an empty section, and a folder that is not a feature id | `faults` in `record.gleam` |
| The adapter runs `gleam test -- --json --only <suite>` and filters the tests by tag | `ran` in `tools/adapters/emrys.mjs` |
| `--by` is read as text and written to the commit message | `words_of` in `brief_advance.gleam` |

Not verified: the time of each command with thousands of files, and what
git does with the map when many branches change a horizon at one time.

## Possible steps

A proposal, in an order. A person decides each one.

1. **Areas of features in the map.** Done in part by the briefs
   feature-groups and groups-become-areas (engine record 0026): a feature
   names its area, and an area has its own limit of "now" (item 3). The
   brief area-records (engine record 0027) gave an area its own level of
   records, which `emrys context` gives to the briefs of that area (items
   1 and 6). The brief area-owner names the owner of an area in the map,
   and `emrys map render` and `emrys map next` show it; no command checks
   it (feature record map/0002). The brief
   area-record-acceptance makes the owner accept the records of the area
   before "specified" (feature record advance/0006). The brief
   a-decision-by-another-person keeps any person free to decide, and
   names the owner in the commit when another person does (feature
   record advance/0007). The brief context-names-the-owner makes
   `emrys context` name the owner of the area; the brief
   records-of-the-areas-before gives the records of the area of each
   feature that this one comes after. The brief after-an-area lets a
   feature come after a whole area with `after_areas`, and
   `emrys map next <area>` gives the work of one area. Areas inside areas
   are a non-goal (feature record map/0003). The site page "Large
   products: areas" (`site/guide/areas.md`) explains them, and this
   repository's map names Andrew Morger as the owner of each area. Done.
2. **A check for a record number that is used two times** (item 5).
   Done by the brief record-number-used-two-times: `emrys record check`
   gives a fault for each record whose number another record of its
   folder has.
3. **A horizon for a feature that exists with no specification**
   (item 7). Small, and it needs nothing else. It decides how a team
   starts with emrys in a codebase that exists.
4. **A feature knows its code and its tests** (items 2 and 4). The hard
   one: emrys does not know this today, and that is a decision. It may
   belong to the architecture model, which is the one file now that
   points at the code.
5. **A route for work across features** (item 8). It waits for a
   repository where this work is common.
