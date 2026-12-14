# 0001. The Bobcat template shows a failing Acceptance specification as pending

Status: proposed
Date: 2026-12-13
Level: feature
Feature: stack-templates
Superseded by:

## Decision or non-goal
The adapter of the Bobcat template gives a specification that xUnit skips the result
`pending`. A failing specification with the lifecycle Acceptance of Bobcat is such a
specification, as is a stub. The adapter reads only the CTRF report of xUnit. The sample
of the template has one, and the workflow of the samples checks it on each system: the
specifications of emrys run on Erlang, with no .NET.

## Reason
The brief add-a-known-stack, row 8, accepted by Andrew Morger on 2026-12-13: a failing
Acceptance specification has no code yet, so it is pending, and its feature cannot be
shipped. The plan read the JSON results of Bobcat for the verdict "acceptance: failing",
because the planning read that they hold no skipped test. Bobcat 1.3.8 documents, and
the sample showed on 2026-12-13, that xUnit reports a failing Acceptance specification
as skipped, with the reason "acceptance spec, not yet passing". Rejected: to read the
JSON results of Bobcat too. It adds a second file and gives no other result.

## Consequences
With `BOBCAT_LIFECYCLE=strict`, xUnit fails a failing Acceptance specification, and the
adapter shows it as failed. An Acceptance specification that passes shows as passed.
