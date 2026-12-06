# Brief: <short name of the change>

Status: draft
Feature: <id from docs/feature-map.yml, or none>
Opened: <YYYY-MM-DD>

<!-- PART 1: INTENT. Owner: Product Owner. Anybody may propose a change at any status. Write it only with the Product Owner's words or agreement, with source and date. -->

## Why
<One or two sentences. The problem, and why now.>

## Done when
<One sentence that a person can check and that is true only when the work is complete.>

## Goals
- <What this change does. Write no ending here: the skill emrys-close adds it.>

## Non-goals
- <What this change does not do. At least one item. Write no ending here: the skill emrys-close adds it.>

## Examples from the domain
<Real input and expected output, as rows. Give the source of each row. If the agent suggested a result at the Product Owner's request, the source says so: "suggested by the agent, accepted by <name>, <date>". Do not write Given / When / Then here. Write no ending here: the skill emrys-close adds it at the end of the expected result.>

| Source | Input | Expected result |
|--------|-------|-----------------|

## Open questions
- <Only questions that can wait and that do not change the approach. Delete this section if there are none. Write no ending here: the skill emrys-close adds it, with the answer of the Product Owner.>

<!-- PART 2: PLAN. Owner: developer. It follows each change to Part 1. -->

## Verified facts
<Each fact that the plan depends on. Run a command or read a file for each one, in this step. Quote the command, or the file and lines.>

| Fact | How it was checked | Result |
|------|--------------------|--------|

## Stacks
- Engine: <yes or no. Which specifications change.>
- Contract: <yes or no. Which endpoints or types change.>
- Client: <yes or no. Which specifications change.>

## Review triggers
<A yes calls the architect into the review. `emrys brief check` compares these lines with the table and the records.>
- Architecture: <yes or no. Yes when the change needs a new record of a stack, in docs/records/<stack>, or changes the architecture model (`MODEL_DIR` in `tools/settings.env`). A change of the model needs a record too: the reason of the change. Write that record now, as proposed: the architect accepts it before "specified".>
- Breaking: <yes or no. Yes when a row of "Contract changes" is breaking: a remove, a rename, a retype, or a new request field that cannot be absent on an endpoint that exists.>

## Contract changes
<Owner: architect. One row for each change that you expect to the API that the line "Contract" of "## Stacks" names. No rows when "Contract" is no. The columns are explained in the skill emrys-plan.>

| Change | Kind | Endpoint | Name | Type | From |
|--------|------|----------|------|------|------|

## Decisions
- <Decision and its reason, in one line. Write no ending here: the skill emrys-close adds it.>

## Risks
- <Risk> -> <control>
