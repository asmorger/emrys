# 0001. Built is a horizon, for the code that existed before emrys

Status: accepted
Date: 2026-12-13
Level: feature
Feature: existing-features
Superseded by:

## Decision or non-goal
A feature that works and has no specification has the horizon `built`, a value of the
type `Horizon` beside `shipped`. A team uses it only for code that existed before the
team used emrys. A new feature with no specification is not built: it is in work, or
it is a fault when it is shipped.

## Reason
Andrew Morger, 2026-12-13, the brief map-the-built-features. A horizon says where a
feature is in the order, so the place of the code that exists is a horizon. Rejected: a
field "no specification" beside `shipped`, which gives each reader of the map a second
field, and a second fact that can differ from the horizon. The limit to code before
emrys keeps the fault of a shipped feature with no specification: without it, a team
can mark new work `built` and ship it with no specification.

## Consequences
The feature code-archaeology puts the features that it finds at `built`. Its approved
sentences become specifications that pass, and the Product Owner then moves the feature
to `shipped`. A feature that goes from `built` to `shipped` is in the section "Shipped"
of the cycle report.
