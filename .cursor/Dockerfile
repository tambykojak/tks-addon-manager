FROM public.ecr.aws/k0i0n2g5/cursorenvironments/universal:default-8e764ce

# That image ends as ubuntu. The installs below write to /etc and /usr.
USER root

ARG DEBIAN_FRONTEND=noninteractive
ARG NODE_MAJOR=20
ARG PNPM_VERSION=12.23.0

ENV COREPACK_HOME=/usr/local/share/corepack \
    COREPACK_INTEGRITY_KEYS=0 \
    TZ=America/New_York

# tzdata is already in the universal image, at the same version apt would install.
RUN ln -snf "/usr/share/zoneinfo/$TZ" /etc/localtime \
    && echo "$TZ" > /etc/timezone

# Solid desktop color from the GitHub repo name (see xfce4-desktop.xml). Locked system
# properties outrank the platform's per-user rewrite and desktop-init last-image.
COPY xfce4-desktop.xml /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml

# rsync for Scripts/wowf-addons-*.sh, and the WebKitGTK stack Tauri 2 links against.
# curl, git, gnupg, sudo, unzip, and the other base tools are already in the universal image.
RUN apt-get update && apt-get install -y --no-install-recommends \
      libayatana-appindicator3-dev \
      librsvg2-dev \
      libssl-dev \
      libwebkit2gtk-4.1-dev \
      libxdo-dev \
      rsync \
    && rm -rf /var/lib/apt/lists/*

# Node matches the TKAM build workflow. pnpm comes from corepack, never npm.
RUN install -m 0755 -d /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
      | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_${NODE_MAJOR}.x nodistro main" \
      > /etc/apt/sources.list.d/nodesource.list \
    && apt-get update && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/* \
    && corepack enable \
    && corepack prepare pnpm@${PNPM_VERSION} --activate \
    && chmod -R a+rwX "$COREPACK_HOME"

# Terraform for Web/infra (requires >= 1.5).
RUN curl -fsSL https://apt.releases.hashicorp.com/gpg \
      | gpg --dearmor -o /etc/apt/keyrings/hashicorp.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/hashicorp.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" \
      > /etc/apt/sources.list.d/hashicorp.list \
    && apt-get update && apt-get install -y --no-install-recommends terraform \
    && rm -rf /var/lib/apt/lists/*

# AWS CLI v2 for Web/scripts/deploy.mjs.
RUN arch="$(uname -m)" \
    && curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-${arch}.zip" -o /tmp/awscliv2.zip \
    && unzip -q /tmp/awscliv2.zip -d /tmp \
    && /tmp/aws/install \
    && rm -rf /tmp/aws /tmp/awscliv2.zip

USER ubuntu
ENV PATH=/home/ubuntu/.cargo/bin:$PATH

# Stable Rust, as in the TKAM build workflow.
RUN curl -fsSL https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain stable \
      --component clippy,rustfmt

# pnpm 12 fetches its native binary into the user cache on first run.
RUN pnpm --version

WORKDIR /home/ubuntu
