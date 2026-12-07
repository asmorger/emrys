<!-- Tabs for any content, Markdown too: VitePress has tabs only for code
     blocks (::: code-group). Each tab is a slot, tab-0, tab-1, and so on,
     in the order of the labels. Each panel stays in the page, so that the
     search of the site finds its text.

     <Tabs :labels="['One', 'Two']">
     <template #tab-0>

     Markdown of the first tab.

     </template>
     <template #tab-1>

     Markdown of the second tab.

     </template>
     </Tabs>
-->
<script setup lang="ts">
import { ref, useId } from "vue";

defineProps<{ labels: string[] }>();
const active = ref(0);
const id = useId();
</script>

<template>
  <div class="emrys-tabs">
    <div class="emrys-tabs-list" role="tablist">
      <button
        v-for="(label, index) in labels"
        :id="`${id}-tab-${index}`"
        :key="label"
        type="button"
        role="tab"
        :aria-selected="active === index"
        :aria-controls="`${id}-panel-${index}`"
        :tabindex="active === index ? 0 : -1"
        :class="{ active: active === index }"
        @click="active = index"
        @keydown.right.prevent="active = (index + 1) % labels.length"
        @keydown.left.prevent="active = (index + labels.length - 1) % labels.length"
      >
        {{ label }}
      </button>
    </div>
    <div
      v-for="(label, index) in labels"
      v-show="active === index"
      :id="`${id}-panel-${index}`"
      :key="label"
      class="emrys-tabs-panel"
      role="tabpanel"
      :aria-labelledby="`${id}-tab-${index}`"
    >
      <slot :name="`tab-${index}`" />
    </div>
  </div>
</template>

<style scoped>
.emrys-tabs {
  margin: 16px 0;
  border: 1px solid var(--vp-c-divider);
  border-radius: 8px;
}
.emrys-tabs-list {
  display: flex;
  gap: 4px;
  padding: 0 12px;
  border-bottom: 1px solid var(--vp-c-divider);
  background-color: var(--vp-c-bg-soft);
  border-radius: 8px 8px 0 0;
}
.emrys-tabs-list button {
  padding: 10px 12px;
  border-bottom: 2px solid transparent;
  margin-bottom: -1px;
  font-size: 14px;
  font-weight: 500;
  color: var(--vp-c-text-2);
  transition: color 0.25s, border-color 0.25s;
}
.emrys-tabs-list button:hover {
  color: var(--vp-c-text-1);
}
.emrys-tabs-list button.active {
  color: var(--vp-c-text-1);
  border-bottom-color: var(--vp-c-brand-1);
}
.emrys-tabs-panel {
  padding: 0 20px;
}
</style>
