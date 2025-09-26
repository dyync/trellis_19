FROM nvidia/cuda:11.8.0-cudnn8-devel-ubuntu22.04

# Set CUDA architecture
ENV TORCH_CUDA_ARCH_LIST="8.9+PTX"
ENV PYTHONUNBUFFERED=1

# Install system dependencies
RUN apt-get update && \
    apt-get install -y \
    git \
    python3-pip \
    python3-dev \
    build-essential \
    wget \
    cmake \
    libgl1-mesa-glx \
    libxml2-dev \
    zlib1g-dev \
    ninja-build \
    libglm-dev \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy requirements file
COPY requirements.txt .

# Install Python dependencies
RUN pip install --upgrade pip
RUN pip install -r requirements.txt

# Set CUDA paths
ENV CUDA_HOME=/usr/local/cuda
ENV PATH=${CUDA_HOME}/bin:${PATH}
ENV LD_LIBRARY_PATH=${CUDA_HOME}/lib64:${LD_LIBRARY_PATH}

# Copy application code
COPY app.py .

# Create cache directory
RUN mkdir -p /root/.cache

# Expose port
EXPOSE 7860

# Health check (optional)
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
  CMD python -c "import torch; print(torch.cuda.is_available())"

# Run the application
CMD ["python", "app.py"]