<script setup lang="ts">
// A view of the architecture model (docs/architecture/), drawn by the web
// component that tools/site/generate.mjs generates with LikeC4. The script is
// loaded only on a page that shows a view.
import { onMounted, ref } from "vue";
import { useData, withBase } from "vitepress";

const props = defineProps<{ viewId: string; variant?: "diagram" | "sequence" }>();
const ready = ref(false);
const { isDark } = useData();

const src = withBase("/likec4-views.js");

onMounted(async () => {
  if (!customElements.get("likec4-view")) {
    await new Promise<void>((resolve, reject) => {
      const found = document.querySelector<HTMLScriptElement>(`script[src="${src}"]`);
      const script = found ?? document.createElement("script");
      script.addEventListener("load", () => resolve());
      script.addEventListener("error", () => reject(new Error(`${src} did not load`)));
      if (!found) {
        script.type = "module";
        script.src = src;
        document.head.appendChild(script);
      }
    });
    await customElements.whenDefined("likec4-view");
  }
  ready.value = true;
});
</script>

<template>
  <div class="likec4-frame">
    <likec4-view
      v-if="ready"
      :view-id="props.viewId"
      :dynamic-variant="props.variant ?? 'diagram'"
      :color-scheme="isDark ? 'dark' : 'light'"
      browser="true"
    />
    <p v-else class="likec4-loading">The diagram loads…</p>
    <p class="likec4-caption">Click the diagram to open it: zoom, switch between diagram and sequence, or step through it.</p>
  </div>
</template>

<style scoped>
.likec4-frame {
  margin: 16px 0;
  border: 1px solid var(--vp-c-divider);
  border-radius: 12px;
  overflow: hidden;
  background: var(--vp-c-bg-soft);
}
.likec4-caption {
  margin: 0;
  padding: 8px 16px;
  border-top: 1px solid var(--vp-c-divider);
  font-size: 13px;
  color: var(--vp-c-text-2);
}
.likec4-loading {
  margin: 0;
  padding: 48px 16px;
  text-align: center;
  color: var(--vp-c-text-2);
}
</style>
