// The documentation site of emrys (engine record 0022). The pages under
// reference/ are generated when the site is built, and are not committed.
import { existsSync, readFileSync } from "node:fs";
import { defineConfig } from "vitepress";

// The features of the map, written by tools/site/generate.mjs.
const list = new URL("./features.json", import.meta.url);
const features: { name: string; id: string }[] = existsSync(list)
  ? JSON.parse(readFileSync(list, "utf8"))
  : [];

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
      { text: "Guide", link: "/guide/" },
      { text: "Reference", link: "/reference/" },
    ],
    sidebar: {
      "/guide/": [
        {
          text: "Guide",
          items: [
            { text: "Why emrys", link: "/guide/" },
            { text: "Getting started", link: "/guide/getting-started" },
            { text: "Concepts", link: "/guide/concepts" },
            { text: "The process", link: "/guide/process" },
            { text: "Test adapters", link: "/guide/adapters" },
            { text: "Working with an agent", link: "/guide/agents" },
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
          collapsed: false,
          items: [
            { text: "All features", link: "/reference/features/" },
            ...features.map((f) => ({ text: f.name, link: `/reference/features/${f.id}` })),
          ],
        },
      ],
    },
    search: { provider: "local" },
    outline: { level: [2, 3] },
  },
});
