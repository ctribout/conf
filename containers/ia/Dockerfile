FROM ubuntu:24.04

ARG UID=1000
ARG GID=1000

# https://github.com/rtk-ai/rtk/releases
ARG RTK_VERSION=v1.4.0
# https://github.com/vercel-labs/skills/releases
ARG SKILLS_CLI_VERSION=1.13.0
# https://github.com/mattpocock/skills/releases
ARG MATTPOCOCK_SKILLS_REF=v1.3.2
# https://github.com/microsoft/playwright-cli/releases
ARG PLAYWRIGHT_CLI_VERSION=0.1.27
# https://github.com/hadolint/hadolint/releases
ARG HADOLINT_VERSION=2.18.0
# https://github.com/mikefarah/yq/releases
ARG YQ_VERSION=4.55.1
# https://github.com/mvdan/sh/releases
ARG SHFMT_VERSION=3.15.0
# https://gitlab.com/gitlab-org/cli/-/releases
ARG GLAB_VERSION=1.141.0
# https://github.com/neovim/neovim/releases
ARG NEOVIM_VERSION=0.13.0
# https://github.com/tree-sitter/tree-sitter/releases
ARG TREE_SITTER_VERSION=0.27.3

ENV DEBIAN_FRONTEND=noninteractive
ENV DEVCONTAINER=true
ENV LANG=C.UTF-8
ENV TZ=Europe/Paris
ENV DISABLE_AUTOUPDATER=1
ENV RTK_TELEMETRY_DISABLED=1
ENV HOME=/home/dev
ENV BROWSER=true
ENV XDG_CONFIG_HOME=/home/dev/.config
ENV NPM_CONFIG_PREFIX=/home/dev/.npm-global
ENV NPM_CONFIG_UPDATE_NOTIFIER=false
ENV PATH=/home/dev/.local/bin:/home/dev/.npm-global/bin:/home/dev/.cargo/bin:$PATH

# fail RUN pipelines if any stage fails (also enables bash features)
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# ubuntu:24.04 ships a built-in 'ubuntu' user at UID/GID 1000; remove it first.
# Pre-create /home/dev/.config so docker's bind-mount auto-creation (in ia.sh)
# doesn't make it root-owned and lock dev-run tools out of it.
RUN userdel -r ubuntu \
    && groupadd -g ${GID} dev \
    && useradd -l -m -u ${UID} -g ${GID} -s /bin/bash dev \
    && install -d -o dev -g dev -m 0755 /home/dev/.config

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash-completion \
    bc \
    bubblewrap \
    build-essential \
    cmake \
    curl \
    fd-find \
    git \
    graphviz \
    imagemagick \
    jq \
    less \
    ltrace \
    lua-check \
    ncat \
    ninja-build \
    pandoc \
    pipx \
    poppler-utils \
    python-is-python3 \
    python3 \
    python3-openpyxl \
    python3-venv \
    ripgrep \
    shellcheck \
    socat \
    sqlite3 \
    strace \
    tesseract-ocr \
    tree \
    tzdata \
    unzip \
    wget \
    zip \
    && ln -s /usr/bin/fdfind /usr/local/bin/fd \
    && rm -rf /var/lib/apt/lists/*

# Node from NodeSource: the agent CLIs need a newer Node than the distro ships.
RUN install -d -m 0755 /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
        -o /etc/apt/keyrings/nodesource.asc \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.asc] https://deb.nodesource.com/node_24.x nodistro main" \
    > /etc/apt/sources.list.d/nodesource.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

ENV PLAYWRIGHT_MCP_BROWSER=chromium
ENV PLAYWRIGHT_MCP_OUTPUT_DIR=/tmp/playwright-cli
ENV PLAYWRIGHT_MCP_ALLOW_UNRESTRICTED_FILE_ACCESS=true
# npm runs as dev because root would leave root-owned files in dev's home.
RUN apt-get update && apt-get install -y --no-install-recommends \
    fonts-liberation \
    fonts-noto-color-emoji \
    libasound2t64 \
    libatk-bridge2.0-0t64 \
    libatk1.0-0t64 \
    libatspi2.0-0t64 \
    libcairo2 \
    libcups2t64 \
    libdbus-1-3 \
    libdrm2 \
    libgbm1 \
    libglib2.0-0t64 \
    libnspr4 \
    libnss3 \
    libpango-1.0-0 \
    libx11-6 \
    libxcb1 \
    libxcomposite1 \
    libxdamage1 \
    libxext6 \
    libxfixes3 \
    libxkbcommon0 \
    libxrandr2 \
    && runuser -u dev -- npm install -g "@playwright/cli@${PLAYWRIGHT_CLI_VERSION}" \
    && runuser -u dev -- playwright-cli install-browser chromium --no-shell \
    && rm -rf /var/lib/apt/lists/*

RUN ARCH=$(dpkg --print-architecture) \
    && case "$ARCH" in \
         amd64) HADOLINT_ARCH=x86_64 ;; \
         arm64) HADOLINT_ARCH=arm64 ;; \
         *) echo "unsupported arch: $ARCH" >&2; exit 1 ;; \
       esac \
    && curl -fsSL "https://github.com/hadolint/hadolint/releases/download/v${HADOLINT_VERSION}/hadolint-linux-${HADOLINT_ARCH}" \
        -o /usr/local/bin/hadolint \
    && chmod 0755 /usr/local/bin/hadolint

RUN ARCH=$(dpkg --print-architecture) \
    && curl -fsSL "https://github.com/mikefarah/yq/releases/download/v${YQ_VERSION}/yq_linux_${ARCH}" \
        -o /usr/local/bin/yq \
    && curl -fsSL "https://github.com/mvdan/sh/releases/download/v${SHFMT_VERSION}/shfmt_v${SHFMT_VERSION}_linux_${ARCH}" \
        -o /usr/local/bin/shfmt \
    && chmod +x /usr/local/bin/yq /usr/local/bin/shfmt

RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    -o /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
    > /etc/apt/sources.list.d/github-cli.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends gh \
    && rm -rf /var/lib/apt/lists/*

RUN ARCH=$(dpkg --print-architecture) \
    && curl -fsSL "https://gitlab.com/gitlab-org/cli/-/releases/v${GLAB_VERSION}/downloads/glab_${GLAB_VERSION}_linux_${ARCH}.deb" \
        -o /tmp/glab.deb \
    && dpkg -i /tmp/glab.deb \
    && rm /tmp/glab.deb

RUN ARCH=$(dpkg --print-architecture) \
    && case "$ARCH" in \
         amd64) NVIM_ARCH=x86_64 ;; \
         arm64) NVIM_ARCH=arm64 ;; \
         *) echo "unsupported arch: $ARCH" >&2; exit 1 ;; \
       esac \
    && curl -fsSL "https://github.com/neovim/neovim/releases/download/v${NEOVIM_VERSION}/nvim-linux-${NVIM_ARCH}.tar.gz" \
        -o /tmp/nvim.tar.gz \
    && tar -C /opt -xzf /tmp/nvim.tar.gz \
    && ln -s "/opt/nvim-linux-${NVIM_ARCH}/bin/nvim" /usr/local/bin/nvim \
    && rm /tmp/nvim.tar.gz

# tree-sitter CLI: nvim-treesitter (main branch) compiles parsers with it
RUN ARCH=$(dpkg --print-architecture) \
    && case "$ARCH" in \
         amd64) TS_ARCH=x64 ;; \
         arm64) TS_ARCH=arm64 ;; \
         *) echo "unsupported arch: $ARCH" >&2; exit 1 ;; \
       esac \
    && curl -fsSL "https://github.com/tree-sitter/tree-sitter/releases/download/v${TREE_SITTER_VERSION}/tree-sitter-linux-${TS_ARCH}.gz" \
        | gunzip > /usr/local/bin/tree-sitter \
    && chmod +x /usr/local/bin/tree-sitter

USER dev

RUN pipx ensurepath && \
    pipx install \
    ansible-lint \
    poetry \
    pre-commit \
    prek \
    uv \
    yamllint

RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path

# IA_DOCKERFILE_LOCAL

ARG NPM_CACHEBUST
RUN npm install -g --allow-scripts=@anthropic-ai/claude-code @anthropic-ai/claude-code \
    && ln -s /home/dev/.npm-global/bin/claude /home/dev/.local/bin/claude
RUN npm install -g @openai/codex
RUN npm install -g @github/copilot
RUN curl -fsSL "https://raw.githubusercontent.com/rtk-ai/rtk/refs/tags/${RTK_VERSION}/install.sh" \
    | RTK_VERSION="${RTK_VERSION}" sh
RUN DISABLE_TELEMETRY=1 npx --yes "skills@${SKILLS_CLI_VERSION}" add \
    "mattpocock/skills#${MATTPOCOCK_SKILLS_REF}" \
    --global \
    --agent codex github-copilot claude-code \
    --skill grill-me grilling grill-with-docs domain-modeling \
            handoff teach to-questionnaire \
            codebase-design diagnosing-bugs prototype improve-codebase-architecture \
            to-spec to-tickets retro \
    --copy \
    --yes

COPY entrypoint.sh /usr/local/bin/ia-entrypoint
COPY container-instructions.md codex-container-instructions.py /usr/local/share/ia/

WORKDIR /workspace
ENTRYPOINT ["/usr/local/bin/ia-entrypoint"]
