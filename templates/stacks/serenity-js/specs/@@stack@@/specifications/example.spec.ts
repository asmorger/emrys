import { describe, it } from '@serenity-js/playwright-test';

// An example of a pending specification of the stack @@stack@@, from the template serenity-js of
// emrys. It carries the feature id "example". Give it the id of a feature of docs/feature-map.yml,
// or delete this file when the stack has its first specification.
describe('An example', { tag: '@example' }, () => {
  it.fixme('the Product Owner reads this sentence before the code exists', async () => {});
});
