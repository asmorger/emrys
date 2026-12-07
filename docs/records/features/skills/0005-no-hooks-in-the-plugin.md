# 0005. The plugin of emrys has no hooks

Status: accepted
Date: 2026-12-07
Level: feature
Feature: skills
Superseded by:

## Decision or non-goal
Non-goal: the plugin runs no command of emrys when a session starts, or
at any other event of a harness. It carries only the skills.

## Reason
Andrew Morger, 2026-12-07, brief harness-plugins. The skills are one
format for the three harnesses, and hooks are not: Claude Code and Codex
read `hooks/hooks.json`, and Pi needs an extension in TypeScript, a second
format to build and to test. Codex asks the person to trust each hook,
and again after each change of it (discovery note `harness-integration`,
2026-12-07). The skills already start each step with `emrys brief next`
or `emrys context`.

## Consequences
A brief that adds a hook, for example `emrys brief next` when a session
starts, decides the form for Pi and the trust step of Codex.
