FROM ubuntu:26.04

ARG USERNAME=ubuntu
ARG UID=1000
ARG GID=1000

ENV DEBIAN_FRONTEND noninteractive

RUN apt update && apt -y upgrade && \
    apt install -y \
        build-essential \
        ca-certificates \
        curl \
        dotnet-sdk-10.0 \
        fd-find \
        git \
        libssl-dev \
        pkg-config \
        ripgrep \
        sudo \
        unzip \
        wget \
        zsh && \
    apt clean && \
    rm -rf /var/lib/apt/lists*

RUN apt update && \
    apt install -y \
        neovim \
        python3-dev \
        python3-pylsp \
        python3-pip \
        python3-venv \
    && rm -rf /var/lib/apt/lists*

RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs \
    && npm install -g\
        npm \
        neovim \
        typescript \
        typescript-language-server \
    && rm -rf /var/lib/apt/lists/*
RUN node --version && npm --version

ENV DENO_INSTALL=/usr/local/deno
ENV PATH=$DENO_INSTALL/bin:$PATH
RUN curl -fsSL https://deno.land/install.sh | sh \
    && deno --version

RUN if ! id -u ${USERNAME} > /dev/null 2>&1; then \
        groupadd -g ${GID} ${USERNAME} && \
        useradd -m -u ${UID} -g ${GID} -s /usr/bin/zsh ${USERNAME}; \
    fi

RUN echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME}

SHELL ["/usr/bin/zsh", "-c"]

USER ${USERNAME}

ENV RUSTUP_HOME=/home/${USERNAME}/.rustup \
    CARGO_HOME=/home/${USERNAME}/.cargo \
    PATH=/home/${USERNAME}/.cargo/bin:/home/${USERNAME}/.dotnet/tools:$PATH

ENV RUST_VERSION=1.89.0 \
    RUST_CHANNEL=1.89.0

RUN curl https://sh.rustup.rs -sSf | sh -s -- -y --no-modify-path \
    && rustup component add \
        rustfmt \
        clippy \
        rust-analyzer \
        rust-src \
    && cargo install \
        cargo-compete \
    && rustup toolchain install \
        1.42.0-x86_64-unknown-linux-gnu \
    && rustup toolchain install \
        ${RUST_CHANNEL}-x86_64-unknown-linux-gnu

# 0.29.0 and later need .NET 11. Update this together with dotnet-sdk above.
RUN dotnet tool install --global csharp-ls --version 0.28.0

# Tree-sitter parsers and their queries, in a directory nvim searches by default.
# Keep the revision equal to rev of nvim-treesitter in nvim/plugins/dein.toml.
ARG NVIM_TREESITTER_REV=90cd6580e720caedacb91fdd587b747a6e77d61f
ARG TREE_SITTER_VERSION=0.26.8
USER root
RUN curl -fsSL https://github.com/tree-sitter/tree-sitter/releases/download/v${TREE_SITTER_VERSION}/tree-sitter-linux-x64.gz \
        | gunzip > /usr/local/bin/tree-sitter \
    && chmod 755 /usr/local/bin/tree-sitter \
    && tree-sitter --version \
    && mkdir /tmp/ts \
    && curl -fsSL https://github.com/nvim-treesitter/nvim-treesitter/archive/${NVIM_TREESITTER_REV}.tar.gz \
        | tar xz -C /tmp/ts --strip-components=1 \
    && XDG_CACHE_HOME=/tmp/ts-cache XDG_STATE_HOME=/tmp/ts-state nvim --clean --headless \
        --cmd 'set rtp^=/tmp/ts' \
        -c "lua require('nvim-treesitter').setup({ install_dir = '/usr/local/share/nvim/site' })" \
        -c "lua local langs = vim.split('bash c_sharp comment css dockerfile html javascript jsdoc json python regex rust toml tsx typescript yaml zsh', ' '); local ok, done = pcall(function() return require('nvim-treesitter').install(langs):wait(600000) end); if not (ok and done) then print(done); vim.cmd('cquit') end" \
        -c 'qall' \
    && cp -rL /usr/local/share/nvim/site/queries /tmp/ts-queries \
    && rm -rf /usr/local/share/nvim/site/queries \
    && mv /tmp/ts-queries /usr/local/share/nvim/site/queries \
    && rm -rf /tmp/ts /tmp/ts-cache /tmp/ts-state

# Opened from nvim with <leader>gg (snacks.nvim).
RUN apt update && \
    apt install -y lazygit \
    && rm -rf /var/lib/apt/lists/*
USER ${USERNAME}

# Lean 4. Projects created with this toolchain need no further download.
# Mathlib has a tag with the same number for every Lean release.
ARG ELAN_VERSION=4.5.0
ARG ELAN_SHA256=797beeb1244d07a6887942f85b32b5c03339c5a69adbb24ffa6ca747eb6bd5e4
ARG LEAN_VERSION=4.37.1
# Mathlib's downloads. Mount a volume here to keep them without the container.
ENV PATH=/home/${USERNAME}/.elan/bin:$PATH \
    MATHLIB_CACHE_DIR=/home/${USERNAME}/.mathlib-cache
RUN mkdir /tmp/elan ${MATHLIB_CACHE_DIR} \
    && curl -fsSL -o /tmp/elan/elan.tar.gz https://github.com/leanprover/elan/releases/download/v${ELAN_VERSION}/elan-x86_64-unknown-linux-gnu.tar.gz \
    && echo "${ELAN_SHA256}  /tmp/elan/elan.tar.gz" | sha256sum -c \
    && tar xzf /tmp/elan/elan.tar.gz -C /tmp/elan \
    && /tmp/elan/elan-init -y --no-modify-path --default-toolchain leanprover/lean4:v${LEAN_VERSION} \
    && rm -rf /tmp/elan \
    && lean --version \
    && lake --version

WORKDIR /workspace

CMD ["/usr/bin/zsh"]
