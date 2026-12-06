# 0022. The documentation site states behavior only in pages generated from emrys

Status: accepted
Date: 2026-12-03
Level: engine
Superseded by:

## Decision or non-goal
The public documentation is a VitePress site in `site/`, with
`vitepress` pinned at 1.6.4 as a dependency for development only. Its
reference pages are generated when the site is built, and are not
committed: the commands from `emrys help --json`, and one page for each
feature of the map from `emrys feature specs <feature>`. The settings
page includes the comments of `tools/settings.env` with
`<!--@include: -->`, and does not copy them. A written page explains why
and how, and states no behavior: for what emrys does, it links the
generated page. The architecture model has a container "Documentation
site". `docs/` keeps the files of the process; the site does not read
them as pages.

## Reason
Andrew Morger, 2026-12-03, before the repository is made public: a site
with more style than mdBook or gleebook, and VitePress as a safe default.
The stable line, because 2.0 is an alpha (2.0.0-alpha.21, 2026-10-25)
and `vitepress-plugin-mermaid` supports only version 1. The rule "one
home for each fact" (`AGENTS.md`) stays true: the specifications are the
home of behavior, and the site shows them instead of a second copy that
can drift.

## Consequences
A build of the site runs emrys, so it needs the Node build of emrys
first. A page of a feature shows its sentences exactly as the Product
Owner read them, with the headings that the adapter gives. Text on the
site that explains behavior in other words is a fault of the page, and
is corrected by a link. The gate builds the site (a later decision: in
each precommit, or before a merge). The deployment to GitHub Pages is a
decision of a person, when the public repository exists.
