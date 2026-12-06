// The default theme, with the look of emrys: the colours, the serif of the
// headings (Fraunces, self-hosted), and the component of the LikeC4 views.
import DefaultTheme from "vitepress/theme";
import type { Theme } from "vitepress";
import "@fontsource-variable/fraunces";
import "./style.css";
import LikeC4View from "./LikeC4View.vue";

export default {
  extends: DefaultTheme,
  enhanceApp({ app }) {
    app.component("LikeC4View", LikeC4View);
  },
} satisfies Theme;
