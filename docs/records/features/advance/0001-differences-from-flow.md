# 0001. Where advance differs from tools/flow

Status: accepted
Date: 2026-12-02
Level: feature
Feature: advance
Superseded by:

## Decision or non-goal
emrys differs from `tools/flow` in these cases. Each row is from the brief
that decided it, with the person or agent who decided.

| Brief | Case | emrys, and the script | Decided by |
| --- | --- | --- | --- |
| brief-close | CONTRACT_COMPARE=yes | FAIL: emrys does not compare contracts, use flow brief close. Exit code 1. The script compares | Claude Code, under the delegation |
| brief-close | no name, or two | Use: emrys brief close <name>. Exit code 2, on the error stream | Claude Code, under the delegation |
| brief-advance | a commit that fails | the status goes back, with what git said. The script leaves the new status, so the next run skips a step | Claude Code, under the delegation |
| brief-advance | a folder below the top of git | the brief is found on main. The script does not find it, as in `brief next` | Claude Code, under the delegation |
| brief-advance | no name, no person, or two names | Use: emrys brief advance, or that an agent does not decide. Exit code 2, on the error stream | Claude Code, under the delegation |

## Reason
The briefs held these rows, and the briefs are deleted. Andrew Morger
asked for them to be kept (2026-12-02, lesson 2 of the analysis). The
reason for each row is in the version history of its brief.

## Consequences
A person can see each difference in one place. A row that a user sees
can become a specification sentence. Then the row is removed in a new
record.
