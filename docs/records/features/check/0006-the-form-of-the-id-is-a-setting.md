# 0006. check and context read the form of the feature id from the settings, and tools/flow does not

Status: accepted
Date: 2026-12-03
Level: feature
Feature: check
Superseded by:

## Decision or non-goal
`emrys check`, `emrys spec check` and `emrys context` read the form of the
feature id of each stack from `ENGINE_FEATURE_ID` and `CLIENT_FEATURE_ID`
(engine record 0019). `tools/flow` has one fixed form, `feature("<id>"`,
and does not read these settings. This is a difference from the script;
it adds to the rows of record 0004.

## Reason
The brief stack-agnostic-adapter, planned with Andrew Morger on
2026-12-03: a team on Go or another stack gives its own form, and a
fixed form of Gleam made them write Gleam in a comment.

## Consequences
With no setting the two agree, so no recorded case changes. A recorded
case with a form in its settings would differ from the script: the
specifications of the feature stacks state that behavior instead.
