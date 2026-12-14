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
