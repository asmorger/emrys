# 0002. A template marks the feature id with the filter of its runner, and a stub with its skip

Status: proposed
Date: 2026-12-13
Level: feature
Feature: stack-templates
Superseded by:

## Decision or non-goal
Each template puts the feature id where its runner can select the specifications of one
feature, and writes a stub as a test that its runner skips. Bobcat on xUnit v3: the trait
`[Trait("feature", "<id>")]` and `[Fact(Skip = "pending")]`. Serenity/JS on Playwright
Test: the tag `@<id>` of a `describe` and `it.fixme('<sentence>', async () => {})`.
dream_test: the tag of `feature("<id>", [...])` and `pending("<sentence>")`.

## Reason
The brief add-a-known-stack, the decisions of its plan. An adapter that runs only the
specifications of one feature is quicker, and its report for a person holds only that
feature. A trait or a category is the only filter that the four runners of Bobcat share.
A tag on a `describe` gives each test of it the tag, and `--grep` selects them. Rejected:
a feature id in the name of a test, which a runner cannot select with no pattern of text.

## Consequences
A team on TUnit, NUnit or MSTest cannot use the Bobcat template as it is. A tag is a
word: the adapter selects `@stack` and not `@stack-templates`.
