#!/usr/bin/env bash
set -euo pipefail

# Builds ROCm/aotriton and installs the python package (pyaotriton) into the build env.

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
CONDA=${CONDA:-/home/ianbarber/miniforge/bin/conda}
ENV_NAME=${ENV_NAME:-torch-build-gfx1151}

AOTRITON_REPO=${AOTRITON_REPO:-https://github.com/ROCm/aotriton.git}
AOTRITON_REF=${AOTRITON_REF:-main}

SRC_DIR="$ROOT_DIR/src/aotriton"
BUILD_DIR="$ROOT_DIR/build/aotriton"
INSTALL_DIR="$ROOT_DIR/install/aotriton"
LOG_DIR="$ROOT_DIR/logs"
mkdir -p "$ROOT_DIR/src" "$ROOT_DIR/build" "$ROOT_DIR/install" "$LOG_DIR"

if [ ! -d "$SRC_DIR/.git" ]; then
  git clone "$AOTRITON_REPO" "$SRC_DIR"
fi

cd "$SRC_DIR"
git fetch --all --tags
# allow ref to be branch/tag/sha
( git checkout "$AOTRITON_REF" ) || ( git checkout -b buildref "$AOTRITON_REF" )
git submodule sync

git submodule update --init --recursive --force

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# AOTriton build. We install into a local prefix, not /opt/rocm.
# Note: AOTRITON_GPU_BUILD_TIMEOUT=0 disables per-kernel build timeout.
#
# ROCm root to build against.
# Prefer using the system ROCm install (no sudo required to read).
ROCM_ROOT=${ROCM_ROOT:-/opt/rocm-7.2.0}

if [ ! -d "$ROCM_ROOT" ]; then
  echo "ERROR: ROCM_ROOT '$ROCM_ROOT' does not exist" >&2
  exit 1
fi

$CONDA run -n "$ENV_NAME" bash -lc "\
  set -euo pipefail; \
  cd '$BUILD_DIR'; \
  export ROCM_PATH='$ROCM_ROOT'; \
  export HIP_PATH='$ROCM_ROOT'; \
  export PATH='$ROCM_ROOT/bin':\"$PATH\"; \
  export CMAKE_PREFIX_PATH='$ROCM_ROOT':\"${CMAKE_PREFIX_PATH:-}\"; \
  export LD_LIBRARY_PATH='$ROCM_ROOT/lib':\"${LD_LIBRARY_PATH:-}\"; \
  cmake '$SRC_DIR' \
    -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX='$INSTALL_DIR' \
    -DAOTRITON_GPU_BUILD_TIMEOUT=0 \
    -DAOTRITON_TARGET_ARCH='gfx1151'; \
  ninja -v install \
" |& tee "$LOG_DIR/aotriton-build.log"

# Install python bindings into the env.
# The repo layout has changed over time; try common locations.

PYTHON_PACKAGE_DIR=""
if [ -f "$SRC_DIR/python/setup.py" ]; then
  PYTHON_PACKAGE_DIR="$SRC_DIR/python"
elif [ -f "$SRC_DIR/setup.py" ]; then
  PYTHON_PACKAGE_DIR="$SRC_DIR"
fi

if [ -z "$PYTHON_PACKAGE_DIR" ]; then
  echo "ERROR: Could not find aotriton python package (setup.py)." >&2
  exit 1
fi

# Point python build at our local install.
$CONDA run -n "$ENV_NAME" bash -lc "\
  set -euo pipefail; \
  export AOTRITON_INSTALLED_PREFIX='$INSTALL_DIR'; \
  export CMAKE_PREFIX_PATH='$INSTALL_DIR':\"${CMAKE_PREFIX_PATH:-}\"; \
  export LD_LIBRARY_PATH='$INSTALL_DIR/lib':\"${LD_LIBRARY_PATH:-}\"; \
  cd '$PYTHON_PACKAGE_DIR'; \
  python -m pip install -v -U . \
" |& tee "$LOG_DIR/aotriton-python-install.log"

$CONDA run -n "$ENV_NAME" python -c "import importlib.util; print('pyaotriton spec:', importlib.util.find_spec('pyaotriton'))"

echo "AOTriton installed into env: $ENV_NAME"
