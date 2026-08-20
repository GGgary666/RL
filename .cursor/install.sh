#!/usr/bin/env bash
# Cloud Agent install script for NeMo-RL.
#
# Prepares a CPU-only development environment suitable for editing, linting,
# type-checking, and running the CPU-runnable portion of the test suite.
# GPU-only backends (vllm, sglang, mcore, automodel, fsdp) are intentionally
# NOT installed here; agents can pull them on demand with `uv run --extra <backend>`
# on GPU hardware. This script is idempotent and safe to re-run.
set -euo pipefail

# 1. Ensure uv is available (project-mandated package manager). uv installs to
#    ~/.local/bin, which is already on the default login PATH.
export PATH="$HOME/.local/bin:$PATH"
if ! command -v uv >/dev/null 2>&1; then
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$PATH"
fi
uv --version

# 2. Initialize submodules. The uv workspace resolves members under 3rdparty/
#    (e.g. Gym), so they must be present on disk for `uv sync` to succeed.
git submodule update --init --recursive

# 3. Install the base dependency set from the lockfile (default dev + build
#    groups plus the CPU-only test group so `pytest` is ready without an extra
#    sync). No GPU-only extras. --locked fails loudly if the lockfile is stale
#    rather than silently rewriting it.
uv sync --locked --group test
