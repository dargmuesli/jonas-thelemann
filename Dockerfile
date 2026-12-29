# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183

# the image whose skew protection storage seeds this build
ARG SKEW_PROTECTION_SOURCE_IMAGE=ghcr.io/dargmuesli/jonas-thelemann:latest

FROM ${SKEW_PROTECTION_SOURCE_IMAGE} AS skew-protection-source

#############
# Create base image.

FROM node:26.14.0-alpine3.23@sha256:b8c56f4bf34a261b6f580d6b0bc56cee3bd0271208a8457935d47d5778b411cc AS base-image

# The `CI` environment variable must be set for pnpm to run in headless mode
ENV CI=true

WORKDIR /srv/app/

# renovate: datasource=repology depName=alpine_edge/mkcert
ARG MKCERT_VERSION="1.4.4-r31"
RUN --mount=type=cache,id=apk-cache,target=/var/cache/apk \
    apk add --repository=https://dl-cdn.alpinelinux.org/alpine/edge/testing \
      mkcert="${MKCERT_VERSION}" \
    && npm i -g pnpm


#############
# Serve Nuxt in development mode.

FROM base-image AS development

ENV CI=false

RUN mkdir \
        /srv/.pnpm-store \
        /srv/app/node_modules \
    && chown node:node \
        /srv/.pnpm-store \
        /srv/app/node_modules

VOLUME /srv/.pnpm-store
VOLUME /srv/app
VOLUME /srv/app/node_modules

# hadolint ignore=DL3066
USER node

ENTRYPOINT ["/srv/app/docker-entrypoint.sh"]
CMD ["pnpm", "run", "--dir", "src", "dev", "--host", "0.0.0.0"]
EXPOSE 3000

# TODO: support healthcheck while starting (https://github.com/nuxt/framework/issues/6915)
# HEALTHCHECK --interval=10s --start-period=60s CMD wget -O /dev/null http://localhost:3000/api/healthcheck || exit 1


########################
# Prepare Nuxt.

FROM base-image AS prepare

COPY ./pnpm-lock.yaml ./package.json ./pnpm-workspace.yaml ./
COPY ./patches ./patches

RUN --mount=type=cache,id=pnpm-store,target=/root/.local/share/pnpm/store \
    pnpm fetch

COPY ./ ./

RUN pnpm install --offline


########################
# Build for Node deployment.

FROM prepare AS build-node

ENV NODE_ENV=production

# restore previous builds' assets from the source image and keep this build's assets for the next one
RUN --mount=type=bind,from=skew-protection-source,source=/srv/app,target=/tmp/skew-protection-source \
    if [ -d /tmp/skew-protection-source/.skew-protection ]; then \
      mkdir -p src/node_modules/.cache/nuxt-seo \
      && cp -r /tmp/skew-protection-source/.skew-protection src/node_modules/.cache/nuxt-seo/skew-protection; \
    fi \
    && pnpm run --dir src build:node \
    && mkdir -p src/node_modules/.cache/nuxt-seo/skew-protection


# ########################
# # Build for cloudflare pages.

# FROM prepare AS build-cloudflare_pages

# ENV NODE_ENV=production
# RUN pnpm run --dir src build:cloudflare_pages


########################
# Build for static deployment.

FROM prepare AS build-static

ARG NUXT_PUBLIC_I18N_BASE_URL=https://jonas-thelemann.de
ENV NUXT_PUBLIC_I18N_BASE_URL=${NUXT_PUBLIC_I18N_BASE_URL}

ARG NUXT_PUBLIC_SENTRY_ENVIRONMENT=production
ENV NUXT_PUBLIC_SENTRY_ENVIRONMENT=${NUXT_PUBLIC_SENTRY_ENVIRONMENT}
# replays record visitors' sessions, which the privacy policy does not cover
ENV NUXT_PUBLIC_SENTRY_FEATURES_REPLAY=false
ENV NUXT_PUBLIC_SENTRY_HOST=o4507259039973376.ingest.de.sentry.io
ENV NUXT_PUBLIC_SENTRY_PROJECT_ID=4507260561653840
# sent to every browser, not a secret
ENV NUXT_PUBLIC_SENTRY_PROJECT_PUBLIC_KEY=1e53178c1dba9b39147de4a21853a3e3

ENV NODE_ENV=production
RUN pnpm run --dir src build:static


########################
# Build for static e2e test.

FROM prepare AS build-static-test

ARG NUXT_PUBLIC_I18N_BASE_URL=https://app.localhost:3002
ENV NUXT_PUBLIC_I18N_BASE_URL=${NUXT_PUBLIC_I18N_BASE_URL}

ENV NODE_ENV=test
RUN pnpm run --dir src build:static:test


########################
# Nuxt: lint

FROM prepare AS lint

RUN pnpm -r run lint


# ########################
# # Nuxt: test (unit)

# FROM prepare AS test-unit

# RUN pnpm -r run test


########################
# Nuxt: test (e2e, base-image)

FROM mcr.microsoft.com/playwright:v1.66.1 AS test-e2e-base-image

# The `CI` environment variable must be set for pnpm to run in headless mode
ENV CI=true
ENV PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1

WORKDIR /srv/app/

# renovate: datasource=deb distro=ubuntu depName=mkcert suite=resolute
ENV MKCERT_VERSION="1.4.4-1ubuntu2"
RUN npm i -g pnpm \
  && apt-get update && apt-get install --no-install-recommends -y mkcert="${MKCERT_VERSION}" \
  && rm -rf /var/lib/apt/lists/*


########################
# Nuxt: test (e2e)

FROM test-e2e-base-image AS test-e2e_development

ARG USER_NAME=e2e
ARG USER_ID=1000
ARG GROUP_ID=1000

RUN groupadd -g $GROUP_ID -o $USER_NAME \
    && useradd -m -l -u $USER_ID -g $GROUP_ID -o -s /bin/bash $USER_NAME \
    && mkdir \
        /srv/.pnpm-store \
        /srv/app/node_modules \
    && chown $USER_ID:$GROUP_ID \
        /srv/.pnpm-store \
        /srv/app/node_modules

USER $USER_NAME

VOLUME /srv/.pnpm-store
VOLUME /srv/app
VOLUME /srv/app/node_modules

ENTRYPOINT ["/srv/app/docker-entrypoint.sh"]


########################
# Nuxt: test (e2e, preparation)

FROM test-e2e-base-image AS test-e2e-prepare

COPY --from=prepare /srv/app/ ./


# ########################
# # Nuxt: test (e2e, development)

# FROM test-e2e-prepare AS test-e2e-dev

# # a rebuild is necessary because the node image we're pulling dependencies from uses alpine linux while here we use debian
# RUN pnpm -r rebuild

# ENV NODE_ENV=development

# RUN pnpm run --dir tests test:e2e:server:dev


# ########################
# # Nuxt: test (e2e, node)

# FROM test-e2e-prepare AS test-e2e-node

# COPY --from=build-node /srv/app/src/.output ./src/.output

# RUN pnpm run --dir tests test:e2e:server:node


########################
# Nuxt: test (e2e, static)

FROM test-e2e-prepare AS test-e2e-static

COPY --from=build-static-test /srv/app/src/.output/public ./src/.output/public

RUN pnpm run --dir tests test:e2e:server:static


#######################
# Collect build, lint and test results.

FROM base-image AS collect

RUN chown node:node .

COPY --from=build-node --chown=node /srv/app/src/.output ./src/.output
COPY --from=build-node --chown=node /srv/app/src/node_modules/.cache/nuxt-seo/skew-protection ./.skew-protection
COPY --from=build-node --chown=node /srv/app/src/node/server/node.mjs ./src/node/server/node.mjs
COPY --from=build-node --chown=node /srv/app/src/package.json ./src/package.json
COPY --from=build-node --chown=node /srv/app/docker-entrypoint.sh ./docker-entrypoint.sh
COPY --from=build-node --chown=node /srv/app/package.json ./package.json
# COPY --from=build-cloudflare_pages /srv/app/package.json /dev/null
# COPY --from=build-static /srv/app/src/.output/public ./.output/public
COPY --from=build-static /srv/app/package.json /dev/null
COPY --from=lint /srv/app/package.json /dev/null
# COPY --from=test-unit /srv/app/package.json /dev/null
# COPY --from=test-e2e-dev /srv/app/package.json /dev/null
# COPY --from=test-e2e-node /srv/app/package.json /dev/null
COPY --from=test-e2e-static /srv/app/package.json /dev/null


# #######################
# # Provide a web server.

# FROM nginx:1.25.2-alpine AS production

# WORKDIR /usr/share/nginx/html

# COPY ./docker/nginx.conf /etc/nginx/nginx.conf

# COPY --from=collect /srv/app/.output/public/ ./

# HEALTHCHECK --interval=10s CMD wget -O /dev/null http://localhost:3000/api/healthcheck || exit 1
# EXPOSE 3000
# LABEL org.opencontainers.image.source="https://github.com/dargmuesli/jonas-thelemann"
# LABEL org.opencontainers.image.description="Jonas Thelemann's website."


#######################
# Provide a web server.
# Requires node (cannot be static) as the server acts as backend too.

FROM collect AS production

ENV CI=false
ENV NODE_ENV=production

# Update dependencies, and remove the build tools, which the server never runs and whose packages would only add vulnerabilities to the image.
RUN --mount=type=cache,id=apk-cache,target=/var/cache/apk \
    apk upgrade \
    && apk del mkcert \
    && npm rm -g pnpm \
    && rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx

# hadolint ignore=DL3066
USER node

# The server ran from `src` through `pnpm --dir src` before, so it keeps that working directory.
WORKDIR /srv/app/src

ENTRYPOINT ["/srv/app/docker-entrypoint.sh"]
CMD ["node", "node/server/node.mjs"]
HEALTHCHECK --interval=10s CMD ["wget", "-O", "/dev/null", "http://localhost:3000/api/healthcheck"]
EXPOSE 3000
LABEL org.opencontainers.image.source="https://github.com/dargmuesli/jonas-thelemann"
LABEL org.opencontainers.image.description="Jonas Thelemann's website."
