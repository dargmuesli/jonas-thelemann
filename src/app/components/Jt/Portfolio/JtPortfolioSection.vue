<template>
  <section>
    <h2 class="text-2xl">{{ title }}</h2>
    <ul class="mt-2 flex flex-col gap-3">
      <slot />
    </ul>
  </section>
</template>

<script setup lang="ts">
const { title } = defineProps<{
  title: string
}>()
</script>
