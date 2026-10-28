<template>
  <li v-if="isVisible || isExpanded" class="flex items-start gap-2">
    <!-- Bullet slot: one line-height tall so the logo or dot aligns with the first text line. -->
    <span class="flex h-[1.5em] shrink-0 items-center">
      <span v-if="logoSrc" class="grid place-items-center">
        <NuxtImg
          alt=""
          :class="[logoImgClass, hasLogoDark && 'dark:hidden']"
          :nonce="nonce"
          :src="logoSrc"
        />
        <NuxtImg
          v-if="hasLogoDark"
          alt=""
          :class="[logoImgClass, 'hidden dark:block']"
          :nonce="nonce"
          :src="logoSrcDark"
        />
      </span>
      <span v-else class="size-1.5 rounded-full bg-gray-500 dark:bg-gray-400" />
    </span>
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
  logoClass = undefined,
  logoSrc = undefined,
  logoSrcDark = undefined,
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
  // extra CSS classes for the logo, e.g. invert filters for theme handling
  logoClass?: string
  logoSrc?: string
  // logo variant for the dark theme, if the light theme one is not readable there
  logoSrcDark?: string
  subtitlePlace?: string
  subtitlePlaceUrl?: string
  subtitleText?: string
  subtitleTextUrl?: string
  subtitleTime?: string
  title: string
  titleUrl?: string
}>()

const nonce = useNonce()

const hasLogoDark = computed(() => logoSrcDark !== undefined)

const logoImgClass = computed(() =>
  [`h-4 w-auto max-w-16 shrink-0`, logoClass].filter(Boolean).join(' '),
)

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
