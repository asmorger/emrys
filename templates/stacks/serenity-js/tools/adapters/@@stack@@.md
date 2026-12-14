# Create the Serenity/JS specification project of the stack @@stack@@

You are an agent. emrys wrote the adapter of the stack @@stack@@, its record and one example
specification. Create the specification project that they need. Do not change
`tools/adapters/@@stack@@.ts`, and do not change the settings of @@stack@@ in
`tools/settings.env`.

Read `docs/records/@@stack@@/0001-serenity-js-specifications.md` first. It says how a
specification carries its feature id, and how a pending specification is written.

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

Tell the person what you created, and which check did not pass.
