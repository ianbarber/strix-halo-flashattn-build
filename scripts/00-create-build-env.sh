#!/usr/bin/env bash
set -euo pipefail

# Creates a dedicated conda env with ROCm SDK headers/libs via python packages.
# This avoids sudo/system installs.

CONDA=${CONDA:-/home/ianbarber/miniforge/bin/conda}
ENV_NAME=${ENV_NAME:-torch-build-gfx1151}
INDEX_URL=${INDEX_URL:-https://rocm.nightlies.amd.com/v2/gfx1151/}

# Pick a known-available ROCm SDK version from the gfx1151 index.
# You can override ROCMVER if needed.
ROCMVER=${ROCMVER:-7.11.0a20260106}

$CONDA env remove -n "$ENV_NAME" -y >/dev/null 2>&1 || true
$CONDA create -n "$ENV_NAME" -y python=3.11

$CONDA run -n "$ENV_NAME" python -m pip install -U pip

# Toolchain + build tools
$CONDA run -n "$ENV_NAME" python -m pip install -U \
  cmake ninja setuptools wheel packaging \
  psutil \
  "numpy<2.4"

# ROCm SDK (headers, libs) in the env
$CONDA run -n "$ENV_NAME" python -m pip install --pre \
  "rocm[devel,libraries]==${ROCMVER}" \
  --index-url "$INDEX_URL" \
  --extra-index-url https://pypi.org/simple

echo "Created env: $ENV_NAME"
$CONDA run -n "$ENV_NAME" python -c "import sys; print('python',sys.version)"
$CONDA run -n "$ENV_NAME" python -c "import rocm_sdk_devel, rocm_sdk_libraries_gfx1151; print('rocm sdk ok')"
