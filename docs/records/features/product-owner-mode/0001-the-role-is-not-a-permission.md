# 0001. The role is not a permission

Status: accepted
Date: 2026-12-12
Level: feature
Feature: product-owner-mode
Superseded by:

## Decision or non-goal
A non-goal: the role of a person is not a permission. emrys trusts the
person who runs `emrys role`, and a developer can set the role of a Product
Owner too. emrys checks no account, no group and no signature for a role.

## Reason
Brief product-owner-without-stack-tools, Andrew Morger, 2026-12-12. The
role says which tools a person has on their computer, so that emrys runs no
command that needs a missing tool. Who may decide a status is a rule of the
process: people decide, agents type, and the commit names the person (the
option `--by` of `emrys brief advance`). A permission would need accounts,
which emrys does not have, and it would protect nothing: the role is a file
in the home of the person (engine record 0035).

## Consequences
A developer can set the role of a Product Owner to see what a Product Owner
sees. A team that wants to limit who decides a status does so in git, with
the rules of its branches and its reviews, and not in emrys.
