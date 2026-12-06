# 0001. Where notes differs from tools/flow

Status: accepted
Date: 2026-12-02
Level: feature
Feature: notes
Superseded by:

## Decision or non-goal
emrys differs from `tools/flow` in these cases. Each row is from the brief
that decided it, with the person or agent who decided.

| Brief | Case | emrys, and the script | Decided by |
| --- | --- | --- | --- |
| finding-list | about "éééééééééééééé" | 12 letters. The script counts bytes, and gives 6 | Claude Code, under the delegation |
| finding-list | `finding list extra` | a refusal, exit code 2. The script ignores the word | Claude Code, under the delegation |
| finding-new | the form of a slug | Use: emrys finding new <slug>, for the name of the command | Claude Code, under the delegation |
| finding-new | no template | FAIL  templates/finding.md does not exist. Exit code 1, and no file. The script creates an empty file and says ok | Claude Code, under the delegation |
| finding-new | a template with Windows line endings | each line keeps its ending. The script removes the one of the date | Claude Code, under the delegation |
| finding-new | no slug, or two | Use: emrys finding new <slug>. Exit code 2, on the error stream. The script gives exit code 1 for no slug, and ignores the second | Claude Code, under the delegation |
| record-new | engine four, with 0001 and 0003 | 0004, the highest number and one. The script counts the files and gives 0003, which can be a number two times, or an overwritten record | Claude Code, under the delegation |
| record-new | the form of the command | emrys, for its name | Claude Code, under the delegation |
| record-new | no template | FAIL  templates/record.md does not exist. Exit code 1, and no file. The script creates an empty file | Claude Code, under the delegation |
| record-new | no level, no slug, or a word too many | the form of the command, exit code 2, on the error stream | Claude Code, under the delegation |
| record-new | a map that is not YAML, for a feature | the fault of `emrys map check`, exit code 1 | Claude Code, under the delegation |

## Reason
The briefs held these rows, and the briefs are deleted. Andrew Morger
asked for them to be kept (2026-12-02, lesson 2 of the analysis). The
reason for each row is in the version history of its brief.

## Consequences
A person can see each difference in one place. A row that a user sees
can become a specification sentence. Then the row is removed in a new
record.
