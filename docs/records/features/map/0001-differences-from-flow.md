# 0001. Where map differs from tools/flow

Status: accepted
Date: 2026-12-02
Level: feature
Feature: map
Superseded by:

## Decision or non-goal
emrys differs from `tools/flow` in these cases. Each row is from the brief
that decided it, with the person or agent who decided.

| Brief | Case | emrys, and the script | Decided by |
| --- | --- | --- | --- |
| map-next | a map that is not YAML | the fault of `emrys map check`, on the output stream (corrected 2026-12-02, as for no map), exit code 1. The script reads it as text | Claude Code, under the delegation |
| map-next | `map next extra` | a refusal, exit code 2. The script ignores the word | Claude Code, under the delegation |
| map-render | a name in quotes | the name with no quotes. The script prints the quotes | Claude Code, under the delegation |
| map-render | a map that is not YAML | the fault of `emrys map check`, exit code 1. The script reads it as text | Claude Code, under the delegation |
| map-render | `map render extra` | a refusal, exit code 2. The script ignores the word | Claude Code, under the delegation |

## Reason
The briefs held these rows, and the briefs are deleted. Andrew Morger
asked for them to be kept (2026-12-02, lesson 2 of the analysis). The
reason for each row is in the version history of its brief.

## Consequences
A person can see each difference in one place. A row that a user sees
can become a specification sentence. Then the row is removed in a new
record.
