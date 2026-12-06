# 0003. emrys searches upward for the root of the repository

Status: accepted
Date: 2026-12-02
Level: feature
Feature: check
Superseded by:

## Decision or non-goal
emrys takes the nearest folder, from the current one upward, that holds
`docs/feature-map.yml`. With none, it uses the current folder.

## Reason
Andrew Morger, 2026-12-02: "search upward". The script runs from each
folder of the repository, and emrys must too. The map is a file that each
repository of the process has, and the search needs no git. The git
folder was the alternative.

## Consequences
It replaces record 0001. A repository in a repository uses its own map.
