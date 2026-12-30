# Base image supports Nvidia CUDA but does not require it and can also run on the CPU
FROM nvidia/cuda:12.6.2-base-ubuntu22.04

USER root
ENV BS_ROFORMER_MODELS_PATH=/data/models
ENV TORCH_HOME=/data/models
ENV OMP_NUM_THREADS=1

# Install required tools
RUN apt update && apt install -y --no-install-recommends \
    build-essential \
    ffmpeg \
    git \
    python3 \
    python3-dev \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

# Install bs-roformer-infer from a pinned commit for reproducibility
ARG BS_ROFORMER_INFER_REF=c2bbac922fc693e470d0d29e0b1fc346bf050afc
RUN python3 -m pip install --no-cache-dir \
    "bs-roformer-infer @ git+https://github.com/openmirlab/bs-roformer-infer.git@${BS_ROFORMER_INFER_REF}"

# Pre-download the recommended multi-stem model so the first real run needs no extra
# downloads (and so the build validates the install).
RUN mkdir -p /data/models && \
    bs-roformer-download --model roformer-model-bs-roformer-sw-by-jarredou --output-dir /data/models

# Apply local patches to upstream warnings that are not yet fixed in the pinned commit.
COPY patches/apply_patches.py /tmp/apply_patches.py
RUN python3 /tmp/apply_patches.py

COPY run.sh /run.sh
RUN chmod +x /run.sh

RUN mkdir -p /data/input /data/output

VOLUME /data/input
VOLUME /data/output
VOLUME /data/models

ENTRYPOINT ["/bin/bash", "--login", "-c"]
