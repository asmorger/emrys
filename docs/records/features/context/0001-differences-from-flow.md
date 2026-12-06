# 0001. Where context differs from tools/flow

Status: accepted
Date: 2026-12-02
Level: feature
Feature: context
Superseded by:

## Decision or non-goal
emrys differs from `tools/flow` in these cases. Each row is from the brief
that decided it, with the person or agent who decided.

| Brief | Case | emrys, and the script | Decided by |
| --- | --- | --- | --- |
| context-files | a brief, and a map that is not YAML | the fault of `emrys map check`, exit code 1, because the features that it comes after are not known. The script reads it as text | Claude Code, under the delegation |
| context-files | no word, or two words | Use: emrys context <brief name or feature id>. Exit code 2, on the error stream. The script gives exit code 1 for no word, and ignores the second word | Claude Code, under the delegation |
| spec-search | one specification file only | the line with its file. The script gives the line with no file: 2:an apple | Claude Code, under the delegation |
| spec-search | "éclair", in "Éclair" | the line. The script gives no line for it, in the run here | Claude Code, under the delegation |
| spec-search | a file with Windows line endings | the line with no sign at its end. The script prints the carriage return | Claude Code, under the delegation |
| spec-search | no word, an empty word, or two words | Use: emrys spec search <word>. Exit code 2, on the error stream. The script prints all commands, and ignores the second word | Claude Code, under the delegation |

## Reason
The briefs held these rows, and the briefs are deleted. Andrew Morger
asked for them to be kept (2026-12-02, lesson 2 of the analysis). The
reason for each row is in the version history of its brief.

## Consequences
A person can see each difference in one place. A row that a user sees
can become a specification sentence. Then the row is removed in a new
record.
