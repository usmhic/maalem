# syntax=docker/dockerfile:1
# Production image of the Maalem web app (SvelteKit, adapter-node).
# Build: docker build -t maalem-web:local apps/web   (or `docker compose build` from the repository root)
FROM node:25-slim AS base
ENV PNPM_HOME=/pnpm PATH=/pnpm:$PATH
RUN npm install --global --no-fund --no-audit pnpm@11.20.0
WORKDIR /app
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./

# Dependencies first, so code changes don't reinstall them; pnpm's store is
# kept between builds.
FROM base AS build
RUN --mount=type=cache,id=pnpm-store,target=/pnpm/store \
    pnpm install --frozen-lockfile --store-dir /pnpm/store
COPY . .
RUN pnpm build

FROM base AS deps
# adapter-node bundles devDependencies; runtime `dependencies` are installed separately.
RUN --mount=type=cache,id=pnpm-store,target=/pnpm/store \
    pnpm install --frozen-lockfile --prod --ignore-scripts --store-dir /pnpm/store

FROM node:25-slim
LABEL org.opencontainers.image.title="maalem-web" \
      org.opencontainers.image.description="Maalem web app: SvelteKit server for customers, professionals and staff" \
      org.opencontainers.image.source="https://github.com/usmhic/maalem" \
      org.opencontainers.image.documentation="https://github.com/usmhic/maalem/blob/main/docs/deployment.md" \
      org.opencontainers.image.licenses="AGPL-3.0-or-later"
WORKDIR /app
# BODY_SIZE_LIMIT lets profile and portfolio pictures (up to 5 MB) through the server.
ENV NODE_ENV=production PORT=3000 HOST=0.0.0.0 BODY_SIZE_LIMIT=6M
COPY --from=deps --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/build ./build
COPY --chown=node:node package.json ./
USER node
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s \
  CMD node -e "fetch('http://127.0.0.1:'+process.env.PORT+'/login').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"
CMD ["node", "build"]
