# 0003. The report of a template for a person needs no other runtime

Status: proposed
Date: 2026-12-13
Level: feature
Feature: stack-templates
Superseded by:

## Decision or non-goal
The report for a person of each template comes from a tool of its own stack: the HTML
page of Bobcat (`bobcat results-html`), the HTML reporter of Serenity/JS
(`@serenity-js/html-reporter`), and the BDD report of dream_test. The Serenity/JS adapter
runs Playwright with the JSON reporter for the results, and with the configuration of the
project for the report.

## Reason
Andrew Morger, 2026-12-13, the brief add-a-known-stack: the Serenity/JS template "needs
no Java". A runtime that a stack does not have stops a developer of that stack, as the
finding no-route-to-install-the-tools-of-a-stack showed. The JSON reporter on the command
line replaces the reporters of the configuration, so one run cannot give both. Rejected:
the Serenity BDD reports, which need Java.

## Consequences
A question `report` runs the specifications again. A team that wants another report
changes its adapter, which belongs to the team.
