# Second Brain - Personal Knowledge Management System
# Multi-stage Docker build for optimal image size and security

# Stage 1: Base Python environment
FROM python:3.11-slim as base

# Set environment variables
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Install system dependencies
RUN apt-get update && apt-get install -y \
    bash \
    curl \
    git \
    jq \
    nano \
    vim \
    findutils \
    coreutils \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user
RUN groupadd -r secondbrain && useradd -r -g secondbrain secondbrain

# Set working directory
WORKDIR /app

# Copy requirements first for better caching
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Stage 2: Development environment
FROM base as development

# Install development dependencies
RUN pip install --no-cache-dir \
    pytest \
    black \
    flake8 \
    pytest-cov

# Copy source code
COPY . .

# Create necessary directories
RUN mkdir -p Config Areas Projects Resources Knowledge Templates Scripts

# Set permissions
RUN chown -R secondbrain:secondbrain /app && \
    chmod +x Scripts/*.sh

# Switch to non-root user
USER secondbrain

# Expose port for potential web interface
EXPOSE 8000

# Default command
CMD ["bash"]

# Stage 3: Production environment
FROM base as production

# Copy only necessary files
COPY requirements.txt .
COPY Scripts/ ./Scripts/
COPY Templates/ ./Templates/
COPY Config/ ./Config/

# Create necessary directories
RUN mkdir -p Areas Projects Resources Knowledge

# Set permissions
RUN chown -R secondbrain:secondbrain /app && \
    chmod +x Scripts/*.sh

# Switch to non-root user
USER secondbrain

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD python3 Scripts/semantic_search.py --stats > /dev/null 2>&1 || exit 1

# Default command
CMD ["bash", "Scripts/setup.sh"]
