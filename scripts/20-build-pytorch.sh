#!/usr/bin/env bash
set -euo pipefail

# Builds PyTorch from source with USE_AOTRITON enabled for gfx1151.
# This script is conservative: it clones sources and prints the next manual steps
# if we hit missing deps or a patch mismatch.

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
CONDA=${CONDA:-/home/ianbarber/miniforge/bin/conda}
ENV_NAME=${ENV_NAME:-torch-build-gfx1151}

PYTORCH_REPO=${PYTORCH_REPO:-https://github.com/pytorch/pytorch.git}
PYTORCH_REF=${PYTORCH_REF:-main}

AOTRITON_PREFIX=${AOTRITON_PREFIX:-$ROOT_DIR/install/aotriton}

SRC_DIR="$ROOT_DIR/src/pytorch"
LOG_DIR="$ROOT_DIR/logs"
WHEEL_DIR="$ROOT_DIR/wheels"
mkdir -p "$ROOT_DIR/src" "$LOG_DIR" "$WHEEL_DIR"

if [ ! -d "$SRC_DIR/.git" ]; then
  git clone --recursive "$PYTORCH_REPO" "$SRC_DIR"
fi

cd "$SRC_DIR"
git fetch --all --tags
( git checkout "$PYTORCH_REF" ) || ( git checkout -b buildref "$PYTORCH_REF" )
git submodule sync

git submodule update --init --recursive --force

echo "Using pytorch ref: $(git rev-parse HEAD)"

echo "NOTE: lhl mentions a composable_kernel guard tweak for gfx1151."

echo "Building wheel into $WHEEL_DIR"

$CONDA run -n "$ENV_NAME" bash -lc "\
  set -euo pipefail; \
  cd '$SRC_DIR'; \
  export USE_ROCM=1; \
  export USE_CUDA=0; \
  export USE_AOTRITON=1; \
  export BUILD_AOTRITON=0; \
  export AOTRITON_INSTALLED_PREFIX='$AOTRITON_PREFIX'; \
  export PYTORCH_ROCM_ARCH='gfx1151'; \
  export CMAKE_PREFIX_PATH='$AOTRITON_PREFIX':\"$CMAKE_PREFIX_PATH\"; \
  export LD_LIBRARY_PATH='$AOTRITON_PREFIX/lib':\"$LD_LIBRARY_PATH\"; \
  export MAX_JOBS=${MAX_JOBS:-$(nproc)}; \
  python -m pip install -r requirements.txt; \
  python setup.py bdist_wheel -d '$WHEEL_DIR' \
" |& tee "$LOG_DIR/pytorch-build.log"

ls -ლა "$WHEEL_DIR"

echo "Built wheels are in: $WHEEL_DIR"
