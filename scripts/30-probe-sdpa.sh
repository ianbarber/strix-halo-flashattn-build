#!/usr/bin/env bash
set -euo pipefail

CONDA=${CONDA:-/home/ianbarber/miniforge/bin/conda}
ENV_NAME=${ENV_NAME:-torch-build-gfx1151}

echo "== Baseline =="
$CONDA run -n "$ENV_NAME" python -c "import torch,os,warnings,importlib.util; import torch.nn.functional as F; warnings.simplefilter('default'); print('torch',torch.__version__); print('hip',getattr(torch.version,'hip',None)); print('cuda',torch.cuda.is_available()); print('dev',torch.cuda.get_device_name(0)); print('aot',os.environ.get('TORCH_ROCM_AOTRITON_ENABLE_EXPERIMENTAL')); print('pyaotriton', importlib.util.find_spec('pyaotriton')); q=torch.randn(2,8,1024,128,device='cuda',dtype=torch.bfloat16); k=torch.randn_like(q); v=torch.randn_like(q); torch.cuda.synchronize(); y=F.scaled_dot_product_attention(q,k,v); torch.cuda.synchronize(); print('ok',y.shape)"

echo

echo "== AOTriton enabled =="
TORCH_ROCM_AOTRITON_ENABLE_EXPERIMENTAL=1 $CONDA run -n "$ENV_NAME" python -c "import torch,os,warnings,importlib.util; import torch.nn.functional as F; warnings.simplefilter('default'); print('torch',torch.__version__); print('hip',getattr(torch.version,'hip',None)); print('cuda',torch.cuda.is_available()); print('dev',torch.cuda.get_device_name(0)); print('aot',os.environ.get('TORCH_ROCM_AOTRITON_ENABLE_EXPERIMENTAL')); print('pyaotriton', importlib.util.find_spec('pyaotriton')); q=torch.randn(2,8,1024,128,device='cuda',dtype=torch.bfloat16); k=torch.randn_like(q); v=torch.randn_like(q); torch.cuda.synchronize(); y=F.scaled_dot_product_attention(q,k,v); torch.cuda.synchronize(); print('ok',y.shape)"
