# Discovery: a public documentation site, with VitePress

Expires: when the last step below merges, or is dropped. This note is not
a requirement. A person decides each step.

## The decisions of Andrew Morger, 2026-12-03

- VitePress, for a site with more style than mdBook or gleebook. The
  stable line, pinned: `vitepress@1.6.4`.
- The site is in `site/`, apart from `docs/`, which keeps the files of the
  process (the map, the briefs, the records, the findings).
- One home for each fact stays true: the reference pages are generated
  when the site is built, from `emrys help --json` and
  `emrys feature specs <feature>`. A written page explains why and how,
  and links the generated page for what emrys does.
- The site is foundation work of the architect, as the architecture model
  was. The Product Owner approves each written page in its pull request.
  No feature in the map.
- Build and preview now; deploy to GitHub Pages when the public
  repository exists.

## What was verified (2026-12-03)

| Fact | Source |
| --- | --- |
| `latest` is 1.6.4, released 2025-08-05; `next` is 2.0.0-alpha.21, released 2026-10-25 | `npm view vitepress dist-tags`, `npm view vitepress time` |
| The VitePress site documents 2.0 alpha; the docs of 1.x are at vuejs.github.io/vitepress/v1 | vitepress.dev, the version selector |
| `vitepress-plugin-mermaid` 2.0.17 needs `vitepress ^1.0.0` and `mermaid 10 \|\| 11`; last published 2024-09-24 | `npm view vitepress-plugin-mermaid` |
| The config is `<root>/.vitepress/config.[ext]`; `vitepress dev site` makes `site/` the root; VitePress is ESM only, and the root `package.json` has no `"type"`, so the config is `config.mts` | vitepress.dev/reference/site-config, /guide/routing, /guide/getting-started; `package.json` |
| Local search: `themeConfig.search.provider: 'local'` (minisearch) | vitepress.dev/reference/default-theme-search |
| A home page has `layout: home`, a hero and features; the brand colours are CSS variables such as `--vp-c-brand-1`, in a theme that extends the default one | vitepress.dev/reference/default-theme-home-page, /guide/extending-default-theme |
| `<!--@include: path-->` puts a file, or part of it, into a page when it is built | vitepress.dev/guide/markdown |
| GitHub Pages: `base: '/<repo>/'`, Pages source "GitHub Actions", a workflow with `actions/upload-pages-artifact` and `actions/deploy-pages` | vitepress.dev/guide/deploy |
| 2026-12-05: the latest releases are checkout v7, setup-node v7, configure-pages v6, upload-pages-artifact v5 (input `path`), deploy-pages v5; setup-beam v1 has OTP up to 29 on `ubuntu-24.04` | `gh api repos/<action>/releases/latest`, their `action.yml` and README |
| `emrys feature specs usage` gives Markdown ("# Specifications of ...", "## Core: ...", "- sentence") in about 3 seconds | run here |
| `emrys help --json` gives an OpenCLI document of all commands (engine record 0018) | run here |

Not verified: VitePress 1.6.4 on Node 24 here and on Windows; the time of
a full build with 12 generated feature pages.

## The steps

| # | What | Kind | Who decides |
| --- | --- | --- | --- |
| 1 | Engine record: the documentation site. VitePress 1.6.4 as a dependency for development only; the site in `site/`; the reference pages generated at build and not committed; a written page states no behavior, and links the generated page. The architecture model gets a container "Documentation site" | Record, model | Architect: accepted. Done 2026-12-03 |
| 2 | The frame: `site/.vitepress/config.mts` (title, nav, sidebar, local search, `cleanUrls`, `base` from an environment variable), a theme with the brand colours, `npm run site:dev`, `site:build`, `site:preview`; `.vitepress/cache`, `dist` and the generated pages in `.gitignore` | Foundation | Architect. Done 2026-12-03 |
| 3 | The generator: `tools/site/generate.mjs` writes `site/reference/commands.md` from `emrys help --json`, and one page for each feature of the map from `emrys feature specs <feature>`, each with "Generated from the specifications" at the top. The settings page includes the comments of `tools/settings.env` with `@include`, not a copy | Foundation | Architect. Done 2026-12-03 |
| 4 | The gate: a step that generates and builds the site, so that a broken link or page fails. In each precommit, or only before a merge, if it is slow | Foundation, the gate | Architect: the gate is a decision. Done 2026-12-03 |
| 5 | The written pages: home (hero and features), getting started, the concepts (brief and its statuses, the map, records, findings, stacks, "agents type, people approve"), the process step by step, how to write a test adapter (linking engine records 0009, 0011 and 0020), the skills | Writing | Product Owner: each page, in its pull request. Done 2026-12-03 |
| 6 | The look: a logo, the colours, the fonts; a diagram of the flow from the LikeC4 model (an exported view, or the model site under `site/public/`), not a second drawing in Mermaid | Design | Andrew Morger. Done 2026-12-03 (engine record 0023 for the colours of the model) |
| 7 | `AGENTS.md` and the README name the site, and the rule for its pages | Kit change | Architect. Done 2026-12-03 |
| 8 | Deploy: the GitHub Pages workflow, `base` for the repository, and the Pages setting | Outward-facing | Andrew Morger. Done 2026-12-05: `.github/workflows/pages.yml` runs only in the public repository; Pages source "GitHub Actions"; https://asmorger.github.io/emrys/ |

Steps 1 to 4 come first, in order. Step 5 can start after step 3, one
page at a time. Step 8 waits for the public repository.

## Open for the person

- Step 4: decided, before a merge only (`tools/premerge`).
- Step 6: decided, no Mermaid; the views of the LikeC4 model are live on the site.
- The name of the site in its title and hero: "emrys", with which
  tagline.
