import { cleanupCsp } from '@dargmuesli/nuxt-vio/server/plugins/security'
import { useSiteUrl } from '@dargmuesli/nuxt-vio/server/utils/site'
import { defu } from 'defu'
import { definePlugin } from 'nitro'

import { GET_CSP } from '../utils/constants'

export default definePlugin((nitroApp) => {
  // TODO: remove once nuxt-security types its hooks for Nitro v3 (https://github.com/Baroshem/nuxt-security/issues/782)
  ;(
    nitroApp.hooks as unknown as {
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      hook: (name: string, handler: (routeRules: any) => Promise<void>) => void
    }
  ).hook('nuxt-security:routeRules', async (routeRules) => {
    const { siteUrlTyped: siteUrl } = useSiteUrl()

    routeRules['/**'] = cleanupCsp(
      defu(
        {
          headers: {
            contentSecurityPolicy: GET_CSP({ siteUrl }),
          },
        },
        routeRules['/**'],
      ),
    )
  })
})
