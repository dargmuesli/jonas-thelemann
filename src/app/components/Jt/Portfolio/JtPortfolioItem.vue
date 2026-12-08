<template>
  <!-- Not v-if: collapsed items must be in the prerendered HTML, or their logos are never generated and 404. Not v-show: the CSP blocks its inline style until hydration, so all items would show and then collapse. -->
  <li :class="['gap-3', isVisible || isExpanded ? 'flex' : 'hidden']">
    <!-- Equal segments above and below center the icon; each reaches half the list gap (gap-3) to meet its neighbor's. -->
    <span class="flex w-8 shrink-0 flex-col items-center">
      <span
        :class="[
          '-mt-1.5 w-0.5 flex-1',
          isGroupContinued && 'bg-gray-400 dark:bg-gray-500',
        ]"
      />
      <span
        v-if="isGroupContinued"
        class="size-3 shrink-0 rounded-full bg-gray-400 dark:bg-gray-500"
      />
      <NuxtImg
        v-else-if="logoSrc"
        alt=""
        :class="['size-8 shrink-0 object-contain', logoClass]"
        :nonce="nonce"
        :src="logoSrc"
      />
      <span
        v-else
        class="size-1.5 shrink-0 rounded-full bg-gray-500 dark:bg-gray-400"
      />
      <span
        :class="[
          '-mb-1.5 w-0.5 flex-1',
          hasGroupNext && 'bg-gray-400 dark:bg-gray-500',
        ]"
      />
    </span>
    <span class="flex min-w-0 flex-col">
      <component
        :is="titleUrl ? 'a' : 'span'"
        class="text-text-dark dark:text-text-bright"
        :href="titleUrl"
      >
        {{ title }}
      </component>
      <span class="text-sm text-gray-500 dark:text-gray-400">
        <span v-if="hasPlaceTime && isGroupContinued">
          <span class="sr-only">
            {{ t('placeTime', { place: subtitlePlace, time: '' }) }}
          </span>
          {{ subtitleTime }}
        </span>
        <i18n-t v-else-if="hasPlaceTime" keypath="placeTime" tag="span">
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
      </span>
    </span>
  </li>
</template>

<script setup lang="ts">
const {
  hasGroupNext = false,
  isExpanded = undefined,
  isGroupContinued = false,
  isVisible = true,
  logoClass = undefined,
  logoSrc = undefined,
  subtitlePlace = undefined,
  subtitlePlaceUrl = undefined,
  subtitleText = undefined,
  subtitleTextUrl = undefined,
  subtitleTime = undefined,
  title,
  titleUrl = undefined,
} = defineProps<{
  // the next shown item belongs to the same organization, so draw the timeline connector
  hasGroupNext?: boolean
  isExpanded?: boolean
  // the previous item belongs to the same organization, so show a timeline dot instead of the logo
  isGroupContinued?: boolean
  isVisible?: boolean
  // extra CSS classes for the logo, e.g. invert filters for theme handling
  logoClass?: string
  logoSrc?: string
  subtitlePlace?: string
  subtitlePlaceUrl?: string
  subtitleText?: string
  subtitleTextUrl?: string
  subtitleTime?: string
  title: string
  titleUrl?: string
}>()

const nonce = useNonce()

const hasPlaceTime = computed(
  () => subtitlePlace !== undefined || subtitleTime !== undefined,
)

const { t } = useI18n()
</script>

<i18n lang="yaml">
de:
  placeTime: '{place}, {time}'
en:
  placeTime: '{place}, {time}'
</i18n>
