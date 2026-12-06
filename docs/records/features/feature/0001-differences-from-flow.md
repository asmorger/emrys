# 0001. Where feature differs from tools/flow

Status: accepted
Date: 2026-12-02
Level: feature
Feature: feature
Superseded by:

## Decision or non-goal
emrys differs from `tools/flow` in these cases. Each row is from the brief
that decided it, with the person or agent who decided.

| Brief | Case | emrys, and the script | Decided by |
| --- | --- | --- | --- |
| feature-pages | where an adapter is | ENGINE_ADAPTER and CLIENT_ADAPTER in tools/settings.env | Andrew Morger |
| feature-pages | no ENGINE_ADAPTER | warn  No adapter for the engine: tools/settings.env has no ENGINE_ADAPTER. Then the page. The script warns for a file that is not there | Claude Code, under the delegation |
| feature-pages | the warning | on the output stream, before the page. The script uses the error stream | Claude Code, under the delegation |
| feature-pages | a map that is not YAML | the fault of `emrys map check`, exit code 1 | Claude Code, under the delegation |
| feature-pages | `emrys brief next`, an accepted brief | "emrys feature pending <feature>" | Claude Code, under the delegation |
| feature-pages | no feature, or two | Use: emrys feature pending <feature>. Exit code 2, on the error stream | Claude Code, under the delegation |
| feature-check | no CLIENT_ADAPTER | warn  No adapter for the client: tools/settings.env has no CLIENT_ADAPTER. The client specifications are not checked. | Andrew Morger |
| feature-check | no adapter in the settings | the two warnings, and skip  feature check for "s": no adapters in tools/settings.env. Exit code 0 | Claude Code, under the delegation |
| feature-check | a map that is not YAML | the fault of `emrys map check`, exit code 1 | Claude Code, under the delegation |
| feature-check | no feature, or two | Use: emrys feature check <feature>. Exit code 2, on the error stream | Claude Code, under the delegation |

## Reason
The briefs held these rows, and the briefs are deleted. Andrew Morger
asked for them to be kept (2026-12-02, lesson 2 of the analysis). The
reason for each row is in the version history of its brief.

## Consequences
A person can see each difference in one place. A row that a user sees
can become a specification sentence. Then the row is removed in a new
record.
