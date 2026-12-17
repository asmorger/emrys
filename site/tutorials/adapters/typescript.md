# TypeScript

This adapter is for a React client whose specifications are written with
[Serenity/JS](https://serenity-js.org/) on Playwright Test, in
TypeScript. The example is the web client of the checklists of
[C#](./csharp), in `client/`.

What it shows: specifications in the **words of a person who uses the
client** (the Screenplay pattern), the feature id as a **Playwright
tag**, and a stub that the adapter must **read from the source**,
because the test tool does not report it as pending.

It uses these versions: @playwright/test 1.65.2, Serenity/JS
3.49.1, React 19.3, Vite 8, TypeScript 7.0 and Node 24.

## 1. The form of a specification

A specification is an `it` of `@serenity-js/playwright-test`, with the
sentence as its title. The feature id is a tag, `@<id>`. A stub also has
the tag `@pending`, and its tasks are `Task.where('<sentence>')` with no
activities: each one is a step that the Product Owner reads.

```ts
import { Task } from '@serenity-js/core'
import { describe, it } from '@serenity-js/playwright-test'

describe('Checklist progress', () => {
  it(
    'shows the progress that the engine gives, next to "In progress"',
    { tag: ['@checklist-progress', '@pending'] },
    async ({ actor }) => {
      await actor.attemptsTo(
        Task.where('#actor knows that the engine gives a progress of 33.3% for a checklist in progress'),
        Task.where('#actor opens the checklist'),
        Task.where('#actor sees the progress 33.3% and "In progress"'),
      )
    },
  )
})
```

When the code exists, remove `@pending`, and replace each task with
the tasks and questions of the Screenplay, in `client/spec/screenplay/`:

```ts
{ tag: ['@checklist-progress'] },
async ({ actor }) => {
  const inProgress = checklist({ progress: { percentage: 33.3, reason: null }, items: [/* ... */] })
  await actor.attemptsTo(
    TheEngine.givesTheProgressOf(inProgress),
    opens(inProgress),
    Checklists.showsProgress('33.3%', 'In progress'),
  )
}
```

In the gate, the HTTP API of the engine is a stub. `TheEngine` gives the
answer that the scenario states ("#actor knows that the engine
gives..."), so a client specification does not state a rule of the
engine again. A specification that needs the real engine has the tag
`@e2e`, and runs outside the gate.

## 2. The records of the stack

`docs/records/client/0001-specifications-feature-tag-and-pending.md`
states the form above. `0002-engine-stubbed-in-the-gate.md` gives the
reason for the stub of the engine.

## 3. The scripts of the client

`client/package.json` runs three groups of specifications:

```json
"spec": "playwright test --grep-invert \"@pending|@e2e\"",
"spec:pending": "playwright test --grep @pending || true",
"spec:e2e": "playwright test --grep @e2e --grep-invert @pending",
"spec:report": "npx @serenity-js/html-reporter serve --dir ./reports/serenity-js --open"
```

The gate runs `npm run spec`: no stub, and no specification that needs
the running system. `spec:pending` shows the stubs and never fails.

`playwright.config.ts` has `testDir: './spec'`, Chromium only, and
three reporters: `line`, the reporter of Serenity/JS (console and HTML),
and `json`. Its `webServer` starts `npx vite --bypass-lock`, unless
`BASE_URL` is set.

Install once:

```sh
cd client
npm install
npx playwright install chromium
```

## 4. The adapter

The adapter is a bash script, `tools/adapters/client`.

### results

It runs the specifications of the feature, with no `@e2e`, and the JSON
reporter of Playwright:

```sh
cd client
PLAYWRIGHT_JSON_OUTPUT_NAME="$out/results.json" \
  npx --no-install playwright test \
  --grep "@${feature}(\s|$)" --grep-invert @e2e --reporter=json || true
```

`--reporter=json` replaces the reporters of the configuration for this
run. The pattern `@${feature}(\s|$)` keeps `@checklist` from matching
`@checklist-progress`.

A short Node script then walks `report.suites`, each suite in it, each
spec and each test:

| In the Playwright report | The adapter prints |
| --- | --- |
| the tags of the spec hold `pending`, or the status is `skipped` | `pending` |
| the status is `expected` or `flaky` | `passed` |
| each other case | `failed` |

The tags in the JSON report have no `@`. The name is the titles of the
suites, with no suite of the file, joined with `›`, and then the title
of the spec.

### render

`tools/adapters/lib/render-client.js` reads the source, and runs
nothing. It finds each `it('<title>', { tag: [...] })` with the tag of
the feature, and the `describe` before it. For a stub, it prints each
`Task.where('...')` as a step, with "The person" for `#actor`. For a
specification with code, it prints the body of `attemptsTo(...)` as a
block of TypeScript. It marks a specification as pending, or as end to
end (`@e2e`).

### report

`emrys report tests <feature>` asks for the report that a person
reads (engine record 0031). Here it is the HTML report of Serenity/JS,
which the configuration already writes to `client/reports/serenity-js`
at the end of each run: its `crew` has `@serenity-js/html-reporter`,
with `outputDirectory: './reports/serenity-js'`. It needs no Java. The
adapter runs the specifications of the feature with the reporters of the
configuration, so with no `--reporter`:

```sh
rm -rf client/reports/serenity-js
(cd client && npx --no-install playwright test \
  --grep "@${feature}(\s|$)" --grep-invert @e2e >/dev/null 2>&1) || true
[ -f client/reports/serenity-js/index.html ] || { echo "client adapter: the tests wrote no report" >&2; exit 1; }
printf 'feature\t%s\n' client/reports/serenity-js/index.html
```

The run includes the stubs, so the report shows each one, at its first
step. The adapter deletes the old report first, so emrys never names a
report of an earlier run. With no feature, it runs with no `--grep`, and
prints `all`. Add `client/reports/` to `.gitignore`: emrys warns about a
report that git does not ignore. To open it on a server in place of a
file, `npm run spec:report`.

### render tests

emrys asks `render <feature> tests` only of the first stack, or of the
stack that `TESTS_STACK` names, so a client adapter often needs no
answer to it. The unit tests of the components, Vitest `*.test.tsx`
files in `client/src`, are not specifications.

## 5. The settings

```toml
[[stacks]]
name = "client"
folder = "client/spec"
spec_files = "*.spec.ts"
feature_id = "'@{id}'"
adapter = "bash tools/adapters/client"
```

emrys looks for the text `'@checklist-progress'` in a file, with the
id in place of `{id}`. The closing quote keeps `checklist` from
matching `checklist-progress`. Write each tag between single quotes, as
in the example.

## 6. Check it

```sh
emrys ready
emrys spec check
emrys spec list checklist-progress --pending
emrys spec list checklist-progress
emrys report tests checklist-progress
```

## What to know

- **A stub fails when it runs.** A `Task.where` with no activities
  throws `ImplementationPendingError`. Playwright records the test as
  failed, and the run exits with 1. The report of Serenity/JS calls it
  "broken", not pending. So the tag `@pending` is the mark: the gate
  leaves it out, and the adapter reports it as pending whatever its
  result. A stub that loses its tag fails the gate, as it should.
- **A run stops at the first pending task**, so a report shows only the
  first step of a stub. The adapter reads each step from the source.
- **Vite 8 starts only one dev server for a project.** If one already
  runs, `--bypass-lock` in `webServer` lets the tests start another.
- **Match the tag with its end.** `--grep "@<id>(\s|$)"` in the
  adapter, and the quotes in `CLIENT_FEATURE_ID`, keep one id from
  matching a longer one.
