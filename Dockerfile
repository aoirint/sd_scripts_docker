# syntax=docker/dockerfile:1

ARG CUDA_RUNTIME_IMAGE=nvidia/cuda:12.9.1-cudnn-runtime-ubuntu24.04@sha256:d02c4310b6d57ca0b16cd80298bdb33a74187baafe2eccd8a6a16180ddc90802
ARG UV_IMAGE=ghcr.io/astral-sh/uv:0.13.1@sha256:4a1f3666816dafadd20ceb71eac9a7d56d7ef30279f7d64048519ab901ada336
ARG PYTHON_VERSION=3.12.15
# Maintainer-approved cooldown exception for this snapshot to retain security fixes.
ARG UBUNTU_SNAPSHOT=20261126T000000Z
ARG SD_SCRIPTS_URL=https://github.com/kohya-ss/sd-scripts
ARG SD_SCRIPTS_VERSION=88ff6b5391e89822d0463df8769591273d0d28b1

FROM ${UV_IMAGE} AS uv

FROM ${CUDA_RUNTIME_IMAGE} AS ubuntu-snapshot
ARG UBUNTU_SNAPSHOT
RUN <<SH
    set -eu
    mkdir -p /snapshot
    # Historical archives retain signed metadata after its original expiry.
    sed -E \
        -e "s@^URIs: .*@URIs: https://snapshot.ubuntu.com/ubuntu/${UBUNTU_SNAPSHOT}/@" \
        -e '/^Suites: /s/ noble-backports//' \
        -e 's/^Components: .*/Components: main/' \
        -e '/^URIs: /a Check-Valid-Until: no' \
        /etc/apt/sources.list.d/ubuntu.sources > /snapshot/ubuntu.sources
    printf '%s\n' \
        'Dir::Etc::sourcelist "/run/ubuntu-snapshot/ubuntu.sources";' \
        'Dir::Etc::sourceparts "-";' > /snapshot/apt.conf
SH

FROM ${CUDA_RUNTIME_IMAGE} AS builder
SHELL ["/bin/bash", "-euo", "pipefail", "-c"]

ARG PYTHON_VERSION
ARG SD_SCRIPTS_URL
ARG SD_SCRIPTS_VERSION

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_NO_PROGRESS=1 \
    UV_CACHE_DIR=/root/.cache/uv \
    UV_PYTHON_INSTALL_DIR=/opt/python \
    UV_PROJECT_ENVIRONMENT=/opt/python-venv \
    PATH=/opt/python-venv/bin:/opt/python/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

# Ubuntu dependencies are pinned by the signed archive snapshot.
# hadolint ignore=DL3008
RUN --mount=type=bind,from=ubuntu-snapshot,source=/snapshot,target=/run/ubuntu-snapshot \
    --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked <<'SH'
    apt-get -c /run/ubuntu-snapshot/apt.conf update --error-on=any

    apt-get -c /run/ubuntu-snapshot/apt.conf install -y --no-install-recommends \
        ca-certificates \
        git
SH

COPY --from=uv /uv /usr/local/bin/uv

WORKDIR /opt/sd-scripts-venv-build

COPY pyproject.toml uv.lock ./

RUN --mount=type=cache,target=/root/.cache/uv,sharing=locked <<SH
    uv python install "${PYTHON_VERSION}"
    uv sync --frozen --no-dev --no-editable --no-install-project --python "${PYTHON_VERSION}"
SH

WORKDIR /opt/sd-scripts

RUN <<SH
    git init
    git remote add origin "${SD_SCRIPTS_URL}"
    git fetch --depth 1 origin "${SD_SCRIPTS_VERSION}"
    git checkout --detach FETCH_HEAD
    git submodule update --init --recursive
SH


FROM ${CUDA_RUNTIME_IMAGE} AS runtime
SHELL ["/bin/bash", "-euo", "pipefail", "-c"]

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    UV_LINK_MODE=copy \
    UV_NO_PROGRESS=1 \
    UV_CACHE_DIR=/root/.cache/uv \
    UV_PYTHON_INSTALL_DIR=/opt/python \
    UV_PROJECT_ENVIRONMENT=/opt/python-venv \
    PATH=/opt/python-venv/bin:/opt/python/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    HF_HOME=/huggingface

# Ubuntu dependencies are pinned by the signed archive snapshot.
# hadolint ignore=DL3008
RUN --mount=type=bind,from=ubuntu-snapshot,source=/snapshot,target=/run/ubuntu-snapshot \
    --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked <<'SH'
    apt-get -c /run/ubuntu-snapshot/apt.conf update --error-on=any

    apt-get -c /run/ubuntu-snapshot/apt.conf install -y --no-install-recommends \
        ca-certificates \
        libgl1 \
        libglib2.0-0t64 \
        tk
SH

COPY --from=builder /usr/local/bin/uv /usr/local/bin/uv
COPY --from=builder /opt/python /opt/python
COPY --from=builder /opt/python-venv /opt/python-venv
COPY --from=builder /opt/sd-scripts /opt/sd-scripts

WORKDIR /opt/sd-scripts

# libnvrtc.so workaround
# https://github.com/aoirint/sd-scripts-docker/issues/19
RUN <<'SH'
    ln -s \
        /usr/local/cuda-12.9/targets/x86_64-linux/lib/libnvrtc.so.12 \
        /usr/local/cuda-12.9/targets/x86_64-linux/lib/libnvrtc.so
SH

# Install project and Pre-compile Python bytecode
RUN --mount=type=cache,target=/root/.cache/uv,sharing=locked <<'SH'
    uv pip install --no-deps --no-build-isolation --editable .
    python -m compileall .
SH

RUN <<'SH'
    groupadd -o -g 1000 trainer
    useradd -m -o -u 1000 -g 1000 -s /bin/bash trainer
    mkdir -p /huggingface
    mkdir -p /huggingface/accelerate

    tee /huggingface/accelerate/default_config.yaml <<EOT
command_file: null
commands: null
compute_environment: LOCAL_MACHINE
deepspeed_config: {}
distributed_type: 'NO'
downcast_bf16: 'no'
dynamo_backend: 'NO'
fsdp_config: {}
gpu_ids: all
machine_rank: 0
main_process_ip: null
main_process_port: null
main_training_function: main
megatron_lm_config: {}
mixed_precision: fp16
num_machines: 1
num_processes: 1
rdzv_backend: static
same_network: true
tpu_name: null
tpu_zone: null
use_cpu: false
EOT

    chown -R trainer:trainer /huggingface /opt/sd-scripts
SH

USER 1000:1000

ENTRYPOINT ["accelerate", "launch"]
