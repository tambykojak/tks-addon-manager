# Build from the repository root, because the site reads ../Addons at build time:
#   docker build -f Web/Dockerfile -t tkam-web .
FROM node:22-alpine AS build

ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0
RUN corepack enable && corepack prepare pnpm@12.23.0 --activate

WORKDIR /app/Web

COPY Web/package.json Web/pnpm-lock.yaml Web/pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile

COPY Addons /app/Addons
COPY Web ./
RUN pnpm build

FROM nginxinc/nginx-unprivileged:1.27-alpine

COPY Web/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/Web/dist /usr/share/nginx/html

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1
