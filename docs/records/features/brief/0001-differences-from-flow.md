# 0001. Where brief differs from tools/flow

Status: accepted
Date: 2026-12-02
Level: feature
Feature: brief
Superseded by:

## Decision or non-goal
emrys differs from `tools/flow` in these cases. Each row is from the brief
that decided it, with the person or agent who decided.

| Brief | Case | emrys, and the script | Decided by |
| --- | --- | --- | --- |
| brief-new | a feature "a/b" or "a&b" | "Feature: a/b" and "Feature: a&b". The script prints a fault of sed, or writes a wrong line | Claude Code, under the delegation |
| brief-new | no template | FAIL  templates/brief.md does not exist. Exit code 1, and no file. The script creates an empty file | Claude Code, under the delegation |
| brief-new | no name, or a word too many | Use: emrys brief new <name> [feature]. Exit code 2, on the error stream. The script gives exit code 1 for no name, and ignores the last word | Claude Code, under the delegation |
| brief-new | `emrys map next`, a feature with no brief | The Product Owner can start one: emrys brief new <name> a | Claude Code, under the delegation |
| brief-next | `emrys map next`, a brief in work | Run: emrys brief next x | Claude Code, under the delegation |
| brief-next | specified and on main, with the process in a folder of a git repository | Write code until the specifications pass. The script says to open the planning pull request, because it looks from the top of the git repository | Claude Code, under the delegation |
| brief-next | no name, or two | Use: emrys brief next <name>. Exit code 2, on the error stream. The script gives exit code 1 for no name, and ignores the second | Claude Code, under the delegation |
| brief-status | a line "Status:" in the text of a brief | it stays. The script changes it too | Claude Code, under the delegation |
| brief-status | a specified brief, to any status | The status is "specified", and it is the last one. The script says that the next status is "" | Claude Code, under the delegation |
| brief-status | a map that is not YAML | the fault of `emrys map check`, exit code 1, and no change | Claude Code, under the delegation |
| brief-status | Windows line endings | they stay in the line of the status | Claude Code, under the delegation |
| brief-status | a word too few, or too many | Use: emrys brief status, with the statuses. Exit code 2, on the error stream. The script gives exit code 1, or ignores the last word | Claude Code, under the delegation |

## Reason
The briefs held these rows, and the briefs are deleted. Andrew Morger
asked for them to be kept (2026-12-02, lesson 2 of the analysis). The
reason for each row is in the version history of its brief.

## Consequences
A person can see each difference in one place. A row that a user sees
can become a specification sentence. Then the row is removed in a new
record.
