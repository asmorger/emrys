# Create the Serenity/JS specification project of the stack @@stack@@

You are an agent. emrys wrote the adapter of the stack @@stack@@, its record and one example
specification. Create the specification project that they need. In
`tools/adapters/@@stack@@.ts` and in the settings of @@stack@@ in `emrys.toml`, change only
the folder of the project, and only as the next part says.

Read `docs/records/@@stack@@/0001-serenity-js-specifications.md` first. It says how a
specification carries its feature id, and how a pending specification is written.

## Follow the conventions of the project

Do this before you create a file.

1. Look at how the repository keeps its tests: the folders, the names of the packages, and
   the program that installs them. Follow what you find, also when a name below is
   different. With no convention, use the names below. With two, ask the person.
2. The specification project is in `specs/@@stack@@`. If that is not the
   folder `@@stack@@` in `specs`, a person gave it with `--folder`: keep it. If the tests of the repository are in another place, move the project
   to a folder that follows them, for example `frontend/tests/specs`. Do not use a folder
   with the name `bin`, `obj`, `dist`, `reports`, `test-results` or `node_modules`: emrys reads
   no specification there.
3. After a move, the same folder must be in each of these places:
   - `folder`, which ends with `/specifications`, of @@stack@@ in `emrys.toml`;
   - the adapter, `tools/adapters/@@stack@@.ts`;
   - the record, `docs/records/@@stack@@/0001-serenity-js-specifications.md`;
   - the example: move its file;
   - the ignored folders below.

A convention does not change the form of the feature id, the form of a pending specification, or
the folder of the report in the project: the adapter needs them.

The adapter installs the packages with `npm`. If the repository uses another program, such as
pnpm, stop and tell the person.

## What exists

- `tools/adapters/@@stack@@.ts`: the adapter. It runs Playwright Test in `specs/@@stack@@`.
- `specs/@@stack@@/specifications/example.spec.ts`: one pending specification.
- `docs/records/@@stack@@/0001-serenity-js-specifications.md`: the record of the stack.

## What you create

The versions below are the versions that emrys tested. Use them.

1. Node 22.18 or later must be on the computer: `node --version`. If not, stop and tell the
   person. Do not install it.
2. `specs/@@stack@@/package.json`:

   ```json
   {
     "name": "@@stack@@-specifications",
     "private": true,
     "type": "module",
     "devDependencies": {
       "@playwright/test": "1.65.2",
       "@serenity-js/assertions": "3.49.1",
       "@serenity-js/core": "3.49.1",
       "@serenity-js/html-reporter": "3.49.1",
       "@serenity-js/playwright-test": "3.49.1",
       "@serenity-js/web": "3.49.1"
     }
   }
   ```

3. `specs/@@stack@@/playwright.config.ts`. The adapter reads the report at
   `specs/@@stack@@/reports/serenity-js/index.html`: keep the folder of the HTML reporter.

   ```ts
   import { defineConfig } from '@playwright/test';
   import type { SerenityFixtures, SerenityWorkerFixtures } from '@serenity-js/playwright-test';

   export default defineConfig<SerenityFixtures, SerenityWorkerFixtures>({
     testDir: './specifications',
     reporter: [
       ['line'],
       ['@serenity-js/playwright-test', {
         crew: [['@serenity-js/html-reporter', { outputDirectory: './reports/serenity-js', specDirectory: './specifications' }]],
       }],
     ],
   });
   ```

   If the specifications open the application in a browser, add its `use: { baseURL }`, and
   a `webServer` that starts it.
4. Make git ignore the folders `node_modules/`, `reports/`, `test-results/` and
   `playwright-report/` of `specs/@@stack@@`.
5. If the repository has a `package.json` with `"type": "commonjs"`, Node cannot run the
   adapter as a module: stop and tell the person.

## Check

1. Run `emrys stack install @@stack@@`. It writes `specs/@@stack@@/package-lock.json`.
   Commit that file: the next install uses `npm ci`.
2. Run `node tools/adapters/@@stack@@.ts results example`. It prints `pending`, a tab, and
   the sentence of the example.
3. Run `emrys ready`. The line of the @@stack@@ adapter is ok.
4. Run `emrys check`. While `docs/feature-map.yml` has no feature, it warns that the example
   waits for the first feature. That is expected: do not add a feature for it. When the map has
   a feature, the example is a fault: ask the person which id it gets, or delete it.

Tell the person what you created, and which check did not pass.
