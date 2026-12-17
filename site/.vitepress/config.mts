// The documentation site of emrys (engine record 0022). The pages under
// reference/ are generated when the site is built, and are not committed.
import { existsSync, readFileSync } from "node:fs";
import { defineConfig } from "vitepress";

// The features in the areas of the map (engine record 0026), written by tools/site/generate.mjs.
type Feature = { name: string; id: string; horizon: string };
const list = new URL("./features.json", import.meta.url);
const areas: { text: string; items: Feature[] }[] = existsSync(list)
  ? JSON.parse(readFileSync(list, "utf8"))
  : [];

// A feature that is not shipped carries its horizon in the sidebar.
const featureItem = (f: Feature) => ({
  text: f.horizon === "shipped" ? f.name : `${f.name} <span class="horizon">${f.horizon}</span>`,
  link: `/reference/features/${f.id}`,
});

export default defineConfig({
  title: "emrys",
  description: "Commands for a development process where agents type and people approve",
  // For GitHub Pages, the build sets SITE_BASE to "/<repository>/".
  base: process.env.SITE_BASE ?? "/",
  head: [["link", { rel: "icon", type: "image/svg+xml", href: `${process.env.SITE_BASE ?? "/"}logo.svg` }]],
  // The views of the architecture model are a web component, not Vue.
  vue: { template: { compilerOptions: { isCustomElement: (tag) => tag.startsWith("likec4-") } } },
  cleanUrls: true,
  lastUpdated: false,
  themeConfig: {
    logo: "/logo.svg",
    nav: [
      { text: "Roles", link: "/roles/" },
      { text: "Guide", link: "/guide/" },
      { text: "Tutorials", link: "/tutorials/" },
      { text: "Reference", link: "/reference/" },
    ],
    sidebar: {
      "/guide/": [
        {
          text: "Guide",
          items: [
            { text: "Why emrys", link: "/guide/" },
            { text: "Getting started", link: "/guide/getting-started" },
            { text: "Setup for a Product Owner", link: "/guide/setup-product-owner" },
            { text: "Install in your harness", link: "/guide/harnesses" },
            { text: "Starting a new project", link: "/guide/new-project" },
            { text: "Philosophy", link: "/guide/philosophy" },
            { text: "What emrys is not", link: "/guide/not" },
            { text: "Concepts", link: "/guide/concepts" },
            { text: "Glossary", link: "/guide/glossary" },
            { text: "The process", link: "/guide/process" },
            { text: "Large products: areas", link: "/guide/areas" },
            { text: "Several roots in one repository", link: "/guide/roots" },
            { text: "The settings", link: "/guide/settings" },
            { text: "The folders of emrys", link: "/guide/folders" },
            { text: "Test adapters", link: "/guide/adapters" },
            { text: "Working with an agent", link: "/guide/agents" },
            { text: "Tickets and boards", link: "/guide/tickets" },
            { text: "GitHub and GitHub Issues", link: "/guide/github" },
          ],
        },
        {
          text: "Reports",
          collapsed: false,
          items: [
            { text: "Reports for people outside git", link: "/guide/reports/" },
            { text: "The cycle report", link: "/guide/reports/cycle" },
          ],
        },
        {
          text: "Compared to",
          collapsed: false,
          items: [
            { text: "Overview", link: "/guide/compare/" },
            { text: "OpenSpec", link: "/guide/compare/openspec" },
            { text: "Spec Kit", link: "/guide/compare/spec-kit" },
          ],
        },
      ],
      "/roles/": [
        {
          text: "Start with your role",
          items: [
            { text: "Overview", link: "/roles/" },
            { text: "Product Owner", link: "/roles/product-owner" },
            { text: "Developer", link: "/roles/developer" },
            { text: "Tester", link: "/roles/tester" },
            { text: "Architect", link: "/roles/architect" },
          ],
        },
      ],
      "/tutorials/": [
        {
          text: "Tutorials",
          items: [{ text: "Overview", link: "/tutorials/" }],
        },
        {
          text: "Test adapters",
          collapsed: false,
          items: [
            { text: "The steps", link: "/tutorials/adapters/" },
            { text: "C#", link: "/tutorials/adapters/csharp" },
            { text: "Gleam", link: "/tutorials/adapters/gleam" },
            { text: "Go", link: "/tutorials/adapters/go" },
            { text: "TypeScript", link: "/tutorials/adapters/typescript" },
          ],
        },
      ],
      "/reference/": [
        {
          text: "Reference",
          items: [
            { text: "Overview", link: "/reference/" },
            { text: "Commands", link: "/reference/commands" },
            { text: "Settings", link: "/reference/settings" },
          ],
        },
        {
          text: "Features",
          items: [{ text: "All features", link: "/reference/features/" }],
        },
        ...areas.map((g) => ({ text: g.text, collapsed: false, items: g.items.map(featureItem) })),
      ],
    },
    search: { provider: "local" },
    outline: { level: [2, 3] },
  },
});
