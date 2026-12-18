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

// The site is at the root of its domain, emrys.works. A build for a folder, such as
// "/<repository>/" of GitHub Pages with no domain, sets SITE_BASE.
const base = process.env.SITE_BASE ?? "/";
// The preview of a shared link needs full addresses.
const site = `https://emrys.works${base}`;
const description = "Commands for a development process where agents type and people approve";

// The first paragraph of a page, as plain text: the description of its link.
const firstParagraph = (markdown: string): string | undefined => {
  const text = markdown
    .replace(/^---\n[\s\S]*?\n---\n/, "")
    .replace(/<!--[\s\S]*?-->/g, "")
    .replace(/^:::[\s\S]*?^:::$/gm, "")
    .split(/\n\s*\n/)
    .map((block) => block.trim())
    .find((block) => /^[\p{L}*_`[]/u.test(block))
    ?.replace(/\[([^\]]*)\]\([^)]*\)/g, "$1")
    .replace(/`([^`]*)`|<[^>]*>|\*/g, (_, code) => code ?? "")
    .replace(/\s+/g, " ");
  if (!text || text.length <= 200) return text;
  return `${text.slice(0, 200).replace(/\s+\S*$/, "")}…`;
};

export default defineConfig({
  title: "emrys",
  description,
  base,
  head: [
    ["link", { rel: "icon", type: "image/svg+xml", href: `${base}logo.svg` }],
    ["link", { rel: "icon", type: "image/png", sizes: "192x192", href: `${base}icon.png` }],
    ["meta", { property: "og:site_name", content: "emrys" }],
    ["meta", { property: "og:type", content: "website" }],
    ["meta", { property: "og:image", content: `${site}social-card.png` }],
    ["meta", { property: "og:image:type", content: "image/png" }],
    ["meta", { property: "og:image:width", content: "1200" }],
    ["meta", { property: "og:image:height", content: "630" }],
    ["meta", { property: "og:image:alt", content: "emrys. Agents type. People approve." }],
    ["meta", { name: "twitter:card", content: "summary_large_image" }],
  ],
  // The title and the description that a program shows for a shared link, such
  // as Microsoft Teams. A page can give its own with "description".
  transformPageData(page, { siteConfig }) {
    const home = page.frontmatter.layout === "home";
    if (!page.description && !home) {
      const file = `${siteConfig.srcDir}/${page.filePath}`;
      page.description = (existsSync(file) && firstParagraph(readFileSync(file, "utf8"))) || "";
    }
    const path = page.relativePath.replace(/(^|\/)index\.md$/, "$1").replace(/\.md$/, "");
    page.frontmatter.head = [
      ...(page.frontmatter.head ?? []),
      ["meta", { property: "og:title", content: home ? "emrys: agents type, people approve" : page.title }],
      ["meta", { property: "og:description", content: page.description || description }],
      ["meta", { property: "og:url", content: `${site}${path}` }],
    ];
  },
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
