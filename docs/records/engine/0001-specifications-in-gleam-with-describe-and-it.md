# 0001. A specification is an `it` in a Gleam file, the feature id is given with `feature(...)`, and a stub is a `pending`

Status: accepted
Date: 2026-12-02
Level: engine
Superseded by:

## Decision or non-goal
Each specification of the core is an `it` of dream_test in a file
`specs/test/core/<name>_test.gleam`, inside one `describe`. The body is
one chain: a value, `should`, matchers, `or_fail_with`. The file gives
the feature id of the map with `feature("<id>", [...])` from
`specs/test/support/spec.gleam`, which puts the id on each
specification as a tag. A stub is `pending("<sentence>")`: it has the
sentence and no body. A matcher for a type of emrys is a custom matcher
in `specs/test/support`, for example `have_exit_code(2)`.

Gherkin `.feature` files are not used: a decision of Andrew Morger,
2026-12-02.

## Reason
The person who owns this repository asked for this form, and has used it
before. dream_test has `pending` for a specification written in Gleam,
so a stub needs no tag and no filter, and the report of the run shows it
as pending. With `.feature` files, a stub with an undefined step failed
the run and had to be left out of it.

## Consequences
The name of an `it` or a `pending` is the only text that the Product
Owner reads: `tools/flow feature pending <feature>` prints the names,
not the bodies. So the name is a full sentence, and a value that the
Product Owner must judge is in the name ("with exit code 2"). A table of
example rows becomes one `it` for each row. The page comes from the
report of a run, so a specification file that does not compile gives no
page. A new file needs no registration: the runner finds each
`*_test.gleam` with a function `tests()`.
