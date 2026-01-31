# Strix Halo (gfx1151) PyTorch + AOTriton (Flash SDPA) build kit

Goal: produce a **repeatable** local build of PyTorch for **AMD Strix Halo (gfx1151)** with AOTriton enabled so that `torch.nn.functional.scaled_dot_product_attention` can use flash/mem-efficient kernels (or at least not be blocked by missing `pyaotriton`).

This repo is intended to be rerunnable and to leave the existing working envs (`qwen-tts-amd`, etc.) untouched.

## Why
The stock gfx1151 wheels we tested (AMD stable + AMD nightlies) run SDPA in math mode and do not ship `pyaotriton`, so enabling `TORCH_ROCM_AOTRITON_ENABLE_EXPERIMENTAL=1` doesn’t actually enable flash attention.

## Layout
- `scripts/` — build scripts
- `patches/` — any patches applied to upstream repos
- `logs/` — build logs

## Quick start
1) Create build env:

```bash
./scripts/00-create-build-env.sh
```

2) Build & install AOTriton (produces `pyaotriton`):

```bash
./scripts/10-build-aotriton.sh
```

3) Build PyTorch with AOTriton enabled:

```bash
./scripts/20-build-pytorch.sh
```

4) Probe SDPA backends:

```bash
./scripts/30-probe-sdpa.sh
```

## Notes
- We avoid `sudo` and system-wide installs. We rely on ROCm SDK python packages (from AMD gfx1151 indexes) inside the build env.
- Expect large downloads and long compiles.

## References
- lhl Strix Halo testing repo: https://github.com/lhl/strix-halo-testing/
- TheRock issue (gfx1151 flash attention not compiled): https://github.com/ROCm/TheRock/issues/1364
