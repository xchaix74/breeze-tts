# Breeze-TTS-2 STD (GPU)
# STD uses owner Breeze TTS 2, bilingual English + Chinese, single model.
# Server: owner FastAPI, GET /v1/model, POST /v1/audio/speech, port 9163 in container.
# Central DC: host 9163 to container 9163, Traefik PathPrefix /tts/breeze-tts-std, Sablier.
# CG PRIMARY, internet SECONDARY only for pip transitive (pip job, not CG job).
# Template from CG Dockerfile, adapted for Breeze-TTS-2 project.
# dev.sh is generic, do NOT change dev.sh. Dockerfile follows dev.sh decision.
# dev.sh passes wheels via build-context -> COPY .cg-local-pool/ /tmp/cg-wheels/
# Local pool is 1 place only per project during build: .cg-local-pool/
# After build succeeds, delete .cg-local-pool/ on host. It is temporary, not permanent storage.
# Base follows owner tested CUDA environment: pytorch 2.9.1 cuda12.8 cudnn9 devel.
# GPU target: Blackwell sm_120 RTX 5060 Ti 16GB, Owner-approved 2026-12-08.
# FLASH_ATTN_CUDA_ARCHS=120 for sm_120. Do NOT use owner default 90 on this node.
# Model is NOT copied into image. Model is mounted read-only by central DC to /models/breeze.
# Fallback rule for Breeze: requirements.txt owner has >= pins, so dev.sh may skip CG fetch.
# If CG_AVAILABLE=1 but no .whl in /tmp/cg-wheels, fallback to pip internet, do NOT exit 1.
ARG CG_VERSION=1.0.0
ARG CG_AVAILABLE=0
ARG FLASH_ATTN_CUDA_ARCHS=120
FROM pytorch/pytorch:2.9.1-cuda12.8-cudnn9-devel
ARG CG_VERSION
ARG CG_AVAILABLE
ARG FLASH_ATTN_CUDA_ARCHS
LABEL maintainer="xchaix74"
LABEL version="${CG_VERSION}"
LABEL description="Breeze-TTS-2 STD GPU - Breeze TTS 2, EN + ZH, sm_120, port 9163"
ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1
ENV SERVICE_PORT=9163
ENV FLASH_ATTN_CUDA_ARCHS=${FLASH_ATTN_CUDA_ARCHS}
WORKDIR /app
COPY .cg-local-pool/ /tmp/cg-wheels/
COPY requirements.txt requirements-tmp.txt
RUN apt-get update && apt-get install -y --no-install-recommends build-essential ffmpeg git libsndfile1 ninja-build && rm -rf /var/lib/apt/lists/* && if [ "${CG_AVAILABLE}" = "1" ]; then if ls /tmp/cg-wheels/*.whl 1>/dev/null 2>&1; then echo "CG PRIMARY: CG_AVAILABLE=1, direct from CG wheels, transitive via pip"; echo "CG PRIMARY: step 1 pip install direct from CG --no-deps"; pip install --no-index --find-links /tmp/cg-wheels -r requirements-tmp.txt --no-deps || exit 1; echo "CG PRIMARY: step 2 pip resolves transitive from PyPI, direct already satisfied"; pip install --no-cache-dir -r requirements-tmp.txt || exit 1; else echo "CG FALLBACK: CG_AVAILABLE=1 but no .whl in /tmp/cg-wheels, dev.sh skipped fetch because requirements.txt has non-exact pins, fallback to pip internet"; pip install --no-cache-dir -r requirements-tmp.txt || exit 1; fi; else echo "BOOTSTRAP: CG_AVAILABLE=0, internet pip allowed."; pip install --no-cache-dir -r requirements-tmp.txt || exit 1; fi && echo "FLASH-ATTN: install flash-attn 2.8.3 sm_120"; pip install --no-cache-dir --no-build-isolation --no-deps flash-attn==2.8.3 || exit 1; echo "VERIFY: imports"; python3 -c "import sys; print(sys.version); import torch, transformers, qwen_tts, flash_attn, fastapi; print('VERIFY OK torch', torch.__version__)" || exit 1; pip check || exit 1; echo "PIP OK + VERIFY OK"
COPY breeze_infer/ /app/breeze_infer/
COPY models/ /app/models/
COPY configs/ /app/configs/
COPY assets/ /app/assets/
COPY infer.py /app/infer.py
COPY README.md /app/README.md
COPY LICENSE /app/LICENSE
EXPOSE 9163
CMD ["python3", "-u", "-m", "breeze_infer.api", "/models/breeze", "--host", "0.0.0.0", "--port", "9163"]
