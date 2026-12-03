<template>
  <li v-if="isVisible || isExpanded">
    <i18n-t
      class="text-gray-500 dark:text-gray-400"
      keypath="titleSubtitle"
      tag="span"
    >
      <template #title>
        <component
          :is="titleUrl ? 'a' : 'span'"
          class="text-text-dark dark:text-text-bright"
          :href="titleUrl"
        >
          {{ title }}
        </component>
      </template>
      <template #subtitle>
        <i18n-t v-if="hasPlaceTime" keypath="placeTime">
          <template #place>
            <a v-if="subtitlePlaceUrl" :href="subtitlePlaceUrl">
              {{ subtitlePlace }}
            </a>
            <span v-else>{{ subtitlePlace }}</span>
          </template>
          <template #time>
            {{ subtitleTime }}
          </template>
        </i18n-t>
        <a v-else-if="subtitleTextUrl" :href="subtitleTextUrl">
          {{ subtitleText }}
        </a>
        <span v-else>{{ subtitleText }}</span>
      </template>
    </i18n-t>
  </li>
</template>

<script setup lang="ts">
const {
  isExpanded = undefined,
  isVisible = true,
  subtitlePlace = undefined,
  subtitlePlaceUrl = undefined,
  subtitleText = undefined,
  subtitleTextUrl = undefined,
  subtitleTime = undefined,
  title,
  titleUrl = undefined,
} = defineProps<{
  isExpanded?: boolean
  isVisible?: boolean
  subtitlePlace?: string
  subtitlePlaceUrl?: string
  subtitleText?: string
  subtitleTextUrl?: string
  subtitleTime?: string
  title: string
  titleUrl?: string
}>()

const hasPlaceTime = computed(
  () => subtitlePlace !== undefined || subtitleTime !== undefined,
)

// needs to be specified for i18n-t usage
const { t } = useI18n() // eslint-disable-line @typescript-eslint/no-unused-vars
</script>

<i18n lang="yaml">
de:
  placeTime: '{place}, {time}'
  titleSubtitle: "{title}\u00A0· {subtitle}"
en:
  placeTime: '{place}, {time}'
  titleSubtitle: "{title}\u00A0· {subtitle}"
</i18n>
