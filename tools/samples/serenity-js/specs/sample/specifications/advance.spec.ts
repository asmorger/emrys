import { describe, it } from '@serenity-js/playwright-test';
import { Ensure, equals } from '@serenity-js/assertions';

// The sample of the template serenity-js: one specification of each result that emrys shows.
describe('Advance a brief', { tag: '@advance' }, () => {
  it('1 and 2 make 3', async ({ actor }) => {
    await actor.attemptsTo(Ensure.that(1 + 2, equals(3)));
  });
  it('a failing specification', async ({ actor }) => {
    await actor.attemptsTo(Ensure.that(1, equals(5)));
  });
  it.fixme('a pending specification', async () => {});
});

// A feature whose id starts with the id of the other: the adapter must not run it for "advance".
describe('Advance more', { tag: '@advance-more' }, () => {
  it('another feature passes', async ({ actor }) => {
    await actor.attemptsTo(Ensure.that(true, equals(true)));
  });
});
