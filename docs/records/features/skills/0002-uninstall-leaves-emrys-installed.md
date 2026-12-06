# 0002. emrys uninstall removes the skills, and does not uninstall emrys

Status: accepted
Date: 2026-12-06
Level: feature
Feature: skills
Superseded by:

## Decision or non-goal
Non-goal: `emrys uninstall` does not uninstall the tool emrys, its
package of npm or its release file. It is the opposite of `emrys install`,
which writes only the skills.

## Reason
Andrew Morger, 2026-12-06, brief uninstall-skills: "This should simply
remove the skills - not uninstall the tool". A person installs emrys with
npm or a release file (feature packaging), and removes it the same way.
The word "uninstall" alone could suggest more.

## Consequences
A command that removes emrys itself is a new brief of the feature
packaging, with another name.
