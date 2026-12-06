# 0002. The faults of a check go to the output stream

Status: accepted
Date: 2026-12-02
Level: feature
Feature: check
Superseded by:

## Decision or non-goal
A check prints its faults on the output stream, with exit code 1. A
refusal of a command that does not exist goes to the error stream.

## Reason
The script does so. The faults are the answer that a person asked for,
and the scripts that call the check read them from the output stream.

## Consequences
The core has three outcomes: an answer, a report and a refusal.
