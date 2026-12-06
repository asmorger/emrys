# 0004. Where check differs from tools/flow

Status: accepted
Date: 2026-12-02
Level: feature
Feature: check
Superseded by:

## Decision or non-goal
emrys differs from `tools/flow` in these cases. Each row is from the brief
that decided it, with the person or agent who decided.

| Brief | Case | emrys, and the script | Decided by |
| --- | --- | --- | --- |
| check-map | the id "a" in quotes | ok. The script refuses the quotes | not named in the row |
| check-map | "after" as a list of lines, with "ghost" | comes after "ghost", which is not in the map. The script does not see it | not named in the row |
| check-map | a map that is not YAML: `- id: [a` | one fault with the line and the column. The script reads it by lines | not named in the row |
| check-records | a correct record with Windows line endings (CRLF) | ok, checked 1 records. The script says that both sections are empty. Most users work on Windows (engine record 0002) | Claude Code, under the delegation |
| check-specifications | no specification files | checked 0 specification files. The script prints nothing | Claude Code, under the delegation |
| check-all | `check --other` | a refusal, exit code 2. The script runs all checks | Claude Code, under the delegation |
| check-all | --changed, a repository in a folder of a git repository | a changed file counts as changed. The script compares the wrong paths, and makes its fault a warning | Claude Code, under the delegation |

## Reason
The briefs held these rows, and the briefs are deleted. Andrew Morger
asked for them to be kept (2026-12-02, lesson 2 of the analysis). The
reason for each row is in the version history of its brief.

## Consequences
A person can see each difference in one place. A row that a user sees
can become a specification sentence. Then the row is removed in a new
record.
