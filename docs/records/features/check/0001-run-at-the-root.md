# 0001. emrys runs at the root of the repository

Status: superseded
Date: 2026-12-02
Level: feature
Feature: check
Superseded by: docs/records/features/check/0003-search-upward-for-the-root.md

## Decision or non-goal
emrys reads the files from the current folder. It does not search the
parent folders for the repository.

## Reason
The script finds its repository from its own place, so it runs from each
folder. emrys is not in the repository, so it needs a mark of the root:
the git folder or a file of the process. No choice was clear, and a
person has not decided.

## Consequences
A person in a lower folder gets "docs/feature-map.yml does not exist."
One function reads the files, so a search changes one place.
