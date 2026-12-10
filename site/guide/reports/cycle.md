# The cycle report

The cycle report tells the people outside git what shipped, what is in
work, and which decisions wait for them. The command
`emrys cycle report` collects it from the map, the briefs, the records
and the history, in one page of HTML. [Reports](./) gives what all
reports share.

## A cycle ends at a report

A team that works in short cycles needs a line between two cycles.
emrys draws it with the report itself: each report keeps the commit
where it was made, and the next report covers the history from there.
There is no date to agree on, no tag, and no setting. Two reports on
one day, or a wrong clock, do not lose a change (engine record 0034).

So the rhythm is short:

1. At the end of a cycle, run `emrys cycle report`.
2. Read the page. It is the work of the team, so a person looks at it
   before anybody else does.
3. Commit it in `docs/reports`. The next cycle starts at that commit.

emrys does not send, publish or commit a report. The reports stay in
the repository, one file for each cycle, so git keeps their versions.

## What a reader finds

The page starts with the decisions that wait for a person, because that
is what a stakeholder can act on. Then it says what shipped, what is in
work, and what comes next, in the words of the map. The exact rules of
each section are on the page of the feature
[Report a cycle to the people outside git](/reference/features/cycle-report).

## The look of the page

The frame of the page is `templates/report.html` in your repository:
its style, its headings, and a mark for each section. `emrys init`
writes it. Change the style as you like. To leave a section out, remove
it with its mark. emrys fills only the marks, and writes each name of
the repository into the page as text.
