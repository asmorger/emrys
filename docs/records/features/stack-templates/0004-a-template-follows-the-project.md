# 0004. A template follows the project, and its example waits for the first feature

Status: accepted
Date: 2026-12-17
Level: feature
Feature: stack-templates
Superseded by:

## Decision or non-goal
A person gives the folder of the specification project with `--folder`. The
agent finds the other conventions of the project, with the prompt of the
template. `emrys check` expects the example of a template only while the map
has no feature.

Two non-goals. emrys does not look for the conventions of a project. emrys
does not move a stack that exists.

## Reason
Andrew Morger, 2026-12-17, after the setup of two stacks: "Add guidance to the
prompt file to follow any established project conventions", and "This should be
expected during the setup process".

The folder is in the settings, the adapter, the record and the prompt. An
agent that changes each one by hand can forget one, so emrys writes it. The
names of projects and the place of versions are different in each language, and
emrys knows no language (engine record 0011).

In an empty map, no id can make the example correct. A fault that nobody can
correct teaches a team to ignore the check. After the first feature, a person
can correct it, so it is a fault again.

Rejected alternatives:

- `--folder` gives the setting `folder`. For two templates, the specifications
  are in a folder inside the project, and the adapter needs the project.
- No check of a specification while the map is empty. A wrong id would then
  stay hidden until the first feature.

## Consequences
emrys knows the example by its id, "example". A team can have a feature with
that id: the example then counts for it.

An agent that writes its own examples before the map has a feature still sees
faults. The team adds the feature first.
