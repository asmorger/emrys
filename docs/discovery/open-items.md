# Discovery: the open items, for a new session

Expires: when each item below is done or dropped. This note is not a
requirement: each item goes through a brief, a record or a person's word.
Rewritten 2026-12-03, when the last open finding was done, so that a new
session can start from here. Start with `emrys ready`, then read this
note.

## The state

- No brief is in work (`ls docs/briefs`). No feature has the horizon "now"
  (`emrys map next`): the Product Owner sets the order.
- `tools/precommit` passes on main. All features of the map are shipped,
  except `contract` (later).
- No finding is open (`emrys finding list`).
- The material of the trial (prompt logs, measures, cold readers, the
  design log) and `tools/flow` were removed before the repository was
  made public; the findings stay.
- The settings can name the stacks of a repository (engine record 0020);
  this repository keeps engine and client, with no `STACKS`.

## Open items, waiting for the word of Andrew Morger

| Item | Kind of work |
| --- | --- |
| Rules and a convention for all commands: a `group` of specifications for each rule of a feature, and the sentences that hold for every command. On hold by Andrew Morger, 2026-12-03 ("I don't want to start step 2 yet") | Briefs |
| The architecture model does not check its relations to systems outside the code: git, the test tools, the files of a repository (engine record 0017, Consequences) | Foundation, architect |
| Windows: `npm ci` and the architecture gate were never run on Windows. Deferred by Andrew Morger, 2026-12-03 | Foundation, architect |
| A host for the site of the model (`likec4 build`, with `--base ./` for a relocatable site). Publishing is outward-facing: where, and who can read it. Deferred by Andrew Morger, 2026-12-03 | A person |
| Brief `delegated-advance`: one command takes a draft to "specified" under a delegation. Parked until there is a new delegation | Brief |
| A cosmetic change of the model may not need a record (finding `advance-asks-a-record-for-a-change-of-the-model`, done) | Only if the cost shows in practice |
| A contract between a pair of named stacks (finding `kit-words-engine-and-client-do-not-fit-one-tool`, done). Waits for a repository that compares a contract | Record, architect |
| Other trackers in the `Ticket` line: today `REQUIRE_TICKET` accepts only `AB#<number>`, the form of Azure Boards. A form for Jira, GitHub Issues and others, for example a setting with the pattern of a ticket. Noted by Andrew Morger, 2026-12-06, with the guide page "Tickets, boards and the repository" | Brief |
| Groups of features in the map: a `group` field in `docs/feature-map.yml`, in place of the table `groupsOfSite` of the site generator (`tools/site/generate.mjs`), which groups the reference pages today. Do it when the groups matter outside the site, for example in `emrys map render` or `emrys map next`. Noted by Andrew Morger, 2026-12-06; it may be part of the question of how emrys scales to a very large surface of features | Brief: the format of the map |
