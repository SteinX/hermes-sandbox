# syntax=docker/dockerfile:1.7

ARG BASE_IMAGE=python:3.12-bookworm

FROM ${BASE_IMAGE} AS base
ARG BUILD_DATE=unknown
ARG VCS_REF=unknown
ARG SANDBOX_VERSION=0.1.0
ENV HERMES_SANDBOX_IMAGE=hermes-sandbox \
    HERMES_SANDBOX_VERSION=${SANDBOX_VERSION} \
    HERMES_SANDBOX_BUILD_DATE=${BUILD_DATE} \
    HERMES_SANDBOX_VCS_REF=${VCS_REF} \
    HERMES_SANDBOX_LAYERS=base \
    DEBIAN_FRONTEND=noninteractive \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIPX_HOME=/opt/pipx \
    PIPX_BIN_DIR=/usr/local/bin \
    PYTHONUNBUFFERED=1 \
    UV_LINK_MODE=copy \
    COREPACK_HOME=/opt/corepack \
    MCPORTER_CONFIG=/opt/hermes-sandbox/config/mcporter.json \
    PATH=/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/root/.local/bin
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
COPY docker/install-base.sh /tmp/install-base.sh
RUN chmod +x /tmp/install-base.sh \
    && /tmp/install-base.sh \
    && rm -f /tmp/install-base.sh
COPY bin/hermes-sandbox-version /usr/local/bin/hermes-sandbox-version
COPY bin/hermes-sandbox-doctor /usr/local/bin/hermes-sandbox-doctor
RUN chmod +x /usr/local/bin/hermes-sandbox-version /usr/local/bin/hermes-sandbox-doctor \
    && mkdir -p /workspace /root/.cache \
    && chmod 755 /workspace
WORKDIR /workspace
CMD ["bash"]

FROM base AS search
ENV HERMES_SANDBOX_LAYERS=base,search
COPY docker/install-search.sh /tmp/install-search.sh
RUN chmod +x /tmp/install-search.sh \
    && /tmp/install-search.sh \
    && rm -f /tmp/install-search.sh

FROM base AS docs
ENV HERMES_SANDBOX_LAYERS=base,docs
COPY docker/install-docs.sh /tmp/install-docs.sh
RUN chmod +x /tmp/install-docs.sh \
    && /tmp/install-docs.sh \
    && rm -f /tmp/install-docs.sh

FROM base AS dev
ENV HERMES_SANDBOX_LAYERS=base,dev
COPY docker/install-dev.sh /tmp/install-dev.sh
RUN chmod +x /tmp/install-dev.sh \
    && /tmp/install-dev.sh \
    && rm -f /tmp/install-dev.sh

FROM dev AS all
ENV HERMES_SANDBOX_LAYERS=base,search,docs,dev
COPY docker/install-search.sh /tmp/install-search.sh
COPY docker/install-docs.sh /tmp/install-docs.sh
RUN chmod +x /tmp/install-search.sh /tmp/install-docs.sh \
    && /tmp/install-search.sh \
    && /tmp/install-docs.sh \
    && rm -f /tmp/install-search.sh /tmp/install-docs.sh
