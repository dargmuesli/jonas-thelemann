import { VIO_NUXT_BASE_CONFIG } from '@dargmuesli/nuxt-vio/node/static/index.ts'
import { defu } from 'defu'

import { PRODUCTION_HOST, SITE_NAME } from './shared/utils/constants.ts'

export default defineNuxtConfig(
  defu(
    {
      css: ['~/assets/css/jonas-thelemann.css'],
      extends: ['@dargmuesli/nuxt-vio'],
      modules: ['@nuxt/scripts', '@nuxtjs/partytown'],
      nitro: {
        prerender: {
          autoSubfolderIndex: false, // prevents Cloudflare Pages' redirection issue (https://community.cloudflare.com/t/removing-trailing-slash-on-static-websites/583429/4)
        },
      },
      runtimeConfig: {
        public: {
          scripts: {
            cloudflareWebAnalytics: {
              token: '90b5d82844c34a298218edef4ec9b163',
            },
          },
          turnstile: {
            siteKey: '0x4AAAAAAAQiMSbON1vdesv0',
          },
        },
      },
      vite: {
        optimizeDeps: {
          include: [
            '@dargmuesli/nuxt-vio/shared/utils/constants',
            '@intlify/core-base',
            '@intlify/shared',
            '@vuelidate/core',
            '@vuelidate/validators',
            'consola',
          ],
        },
      },

      // modules
      colorMode: {
        preference: 'light',
      },
      gtag: {
        id: 'G-K4R41W62BR',
      },
      htmlValidator: {
        enabled: false, //TODO: enable once Nuxt image links are properly escaped (https://github.com/nuxt/image/issues/1378)
      },
      linkChecker: {
        excludeLinks: [
          'https://www.studienstiftung.de/', // incorrect 404
          'https://www.linkedin.com/in/jonas-thelemann/', // incorrect 404
        ],
      },
      site: {
        id: 'jonas-thelemann',
        identity: {
          type: 'Person',
        },
        twitter: '@dargmuesli',
      },
      skewProtection: {}, // vio disables it, the dockerfile carries its storage from image to image

      $production: {
        scripts: {
          assets: {
            integrity: true,
          },
          firstParty: true,
          partytown: ['cloudflareWebAnalytics'],
          registry: {
            cloudflareWebAnalytics: {
              trigger: 'onNuxtReady',
            },
          },
        },
        security: {
          headers: {
            crossOriginEmbedderPolicy: 'require-corp', // breaks nuxt devtools // TODO: remove when vio sets this
          },
        },
      },
    },
    VIO_NUXT_BASE_CONFIG({
      services: {
        backend: { hasSubdomain: true, port: 3000 },
      },
      siteName: SITE_NAME,
      stagingHost: PRODUCTION_HOST,
    }),
  ),
)
