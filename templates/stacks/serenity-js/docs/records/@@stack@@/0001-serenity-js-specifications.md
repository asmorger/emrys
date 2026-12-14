# 0001. The specifications of @@stack@@ are Serenity/JS specifications on Playwright Test

Status: proposed
Date: @@date@@
Level: @@stack@@
Superseded by:

## Decision or non-goal
The specifications of the stack @@stack@@ are Serenity/JS specifications on Playwright
Test, in the project in `specs/@@stack@@`, in files `*.spec.ts` in
`specs/@@stack@@/specifications`. A `describe` carries the feature id as its tag:
`describe('<title>', { tag: '@<id>' }, () => ...)`. A pending specification is
`it.fixme('<sentence>', async () => {})`, with two arguments: with one argument, it marks
the whole `describe`. The adapter is `tools/adapters/@@stack@@.ts`, and the HTML reporter of
Serenity/JS, `@serenity-js/html-reporter`, makes the report for a person.

## Reason
emrys wrote this record from its template serenity-js. The adapter is in TypeScript, the
language of the stack, and Node 22.18 or later runs it with no other tool. The HTML
reporter of Serenity/JS needs no Java. A tag on a `describe` gives each test the tag, so
`--grep` runs only the specifications of one feature.

## Consequences
A developer of @@stack@@ needs Node 22.18 or later. `emrys stack install @@stack@@`
installs the packages and the browser of Playwright. The adapter runs Playwright with the
JSON reporter for the results, and with the configuration for a report: the JSON reporter
on the command line replaces the reporters of the configuration. The adapter belongs to the team, and emrys does not update it. The architect
accepts this record.
