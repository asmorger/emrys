// The default theme, with the look of emrys: the colours, the serif of the
// headings (Fraunces, self-hosted), the component of the LikeC4 views, and
// tabs for any content.
import DefaultTheme from "vitepress/theme";
import type { Theme } from "vitepress";
import "@fontsource-variable/fraunces";
import "./style.css";
import LikeC4View from "./LikeC4View.vue";
import Tabs from "./Tabs.vue";

export default {
  extends: DefaultTheme,
  enhanceApp({ app }) {
    app.component("LikeC4View", LikeC4View);
    app.component("Tabs", Tabs);
  },
} satisfies Theme;
