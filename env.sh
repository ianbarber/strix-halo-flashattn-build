# Source this before running probes in torch-build-gfx1151
# Provides ROCm runtime/library search paths for gfx1151 python-packaged ROCm.

CONDA=${CONDA:-$(command -v conda)}
ENV=${ENV:-torch-build-gfx1151}

SITE=$($CONDA run -n $ENV python -c "import site; print(site.getsitepackages()[0])")

export ROCM_SDK_CORE_LIB="$SITE/_rocm_sdk_core/lib"
export ROCM_SDK_LIBS_LIB="$SITE/_rocm_sdk_libraries_gfx1151/lib"
export ROCM_SDK_SYSDEPS_LIB="$SITE/_rocm_sdk_core/lib/rocm_sysdeps/lib"
export ROCM_SDK_HOSTMATH_LIB="$SITE/_rocm_sdk_core/lib/host-math/lib"
export TORCH_LIB="$SITE/torch/lib"

export LD_LIBRARY_PATH="$TORCH_LIB:$ROCM_SDK_LIBS_LIB:$ROCM_SDK_CORE_LIB:$ROCM_SDK_HOSTMATH_LIB:$ROCM_SDK_SYSDEPS_LIB:${LD_LIBRARY_PATH:-}"
