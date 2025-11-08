# 🐳 Docker Guide for Second Brain

## Overview

This guide covers Docker containerization for the Second Brain semantic search system, providing easy deployment and development across different environments.

## 🏗️ Architecture

### Multi-Stage Build
- **Base Stage**: Common Python environment with system dependencies
- **Development Stage**: Includes development tools and hot reload
- **Production Stage**: Optimized for deployment with minimal size

### Services
- **second-brain**: Production container
- **second-brain-dev**: Development container with hot reload
- **second-brain-test**: Testing container

## 🚀 Quick Start

### Prerequisites
- Docker 20.10+ (with Docker Desktop or Docker Engine running)
- Docker Compose 2.0+ (included in modern Docker)
- 4GB+ RAM
- 2GB+ free disk space

### Start Docker
Before using Docker commands, ensure Docker is running:

**macOS/Windows (Docker Desktop):**
- Start Docker Desktop application
- Wait for Docker to be ready (green icon in system tray)

**Linux (Docker Engine):**
```bash
# Start Docker service
sudo systemctl start docker
sudo systemctl enable docker

# Add user to docker group (one-time setup)
sudo usermod -aG docker $USER
# Log out and back in for changes to take effect
```

### Installation
```bash
# Clone or download the Second Brain repository
git clone <repository-url>
cd second-brain

# Complete setup (build + start)
./Scripts/docker-setup.sh setup
```

### Basic Usage
```bash
# Open shell in container
./Scripts/docker-setup.sh shell

# Run semantic search
./Scripts/search.sh -s "your query"

# Create a note
./Scripts/create_note.sh "My Note" "Personal"

# View container status
./Scripts/docker-setup.sh status
```

## 🛠️ Development Environment

### Start Development Container
```bash
# Start development environment
./Scripts/docker-dev.sh start

# Open development shell
./Scripts/docker-dev.sh shell
```

### Development Commands
```bash
# Run tests
./Scripts/docker-dev.sh test

# Run unit tests only
./Scripts/docker-dev.sh test-unit

# Run integration tests
./Scripts/docker-dev.sh test-integration

# Check code quality
./Scripts/docker-dev.sh lint

# Format code
./Scripts/docker-dev.sh format

# Generate coverage report
./Scripts/docker-dev.sh coverage
```

## 📋 Available Commands

### Docker Setup Script (`./Scripts/docker-setup.sh`)

| Command | Description |
|---------|-------------|
| `setup` | Complete setup (build + start) |
| `build` | Build Docker images |
| `start` | Start production container |
| `stop` | Stop all containers |
| `restart` | Restart containers |
| `shell` | Open shell in container |
| `logs` | Show container logs |
| `status` | Show container status |
| `clean` | Clean up containers and images |

### Docker Development Script (`./Scripts/docker-dev.sh`)

| Command | Description |
|---------|-------------|
| `start` | Start development environment |
| `shell` | Open development shell |
| `test` | Run all tests |
| `test-unit` | Run unit tests only |
| `test-integration` | Run integration tests |
| `lint` | Run code linting |
| `format` | Format code with black |
| `coverage` | Generate coverage report |
| `rebuild` | Rebuild development image |
| `logs` | Show development logs |
| `clean` | Clean development containers |

## 🔧 Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `PYTHONPATH` | Python path | `/app` |
| `EDITOR` | Default editor | `nano` |
| `PYTHONUNBUFFERED` | Python output | `1` |
| `PIP_NO_CACHE_DIR` | Disable pip cache | `1` |

### Volume Mounts

| Host Path | Container Path | Description |
|-----------|----------------|-------------|
| `./` | `/app` | Source code and data |
| `second-brain-cache` | `/app/Config` | Persistent cache |

### Ports

| Port | Service | Description |
|------|---------|-------------|
| `8000` | Web Interface | Future web UI |
| `8001` | Dev Server | Development server |

## 📁 File Structure

```
Second Brain/
├── Dockerfile                 # Multi-stage Docker build
├── docker-compose.yml         # Docker Compose configuration
├── .dockerignore             # Docker ignore file
├── Scripts/
│   ├── docker-setup.sh       # Production Docker management
│   ├── docker-dev.sh         # Development Docker management
│   └── docker-entrypoint.sh  # Container entrypoint
└── DOCKER_GUIDE.md           # This guide
```

## 🧪 Testing

### Run Tests in Container
```bash
# Run all tests
./Scripts/docker-setup.sh test

# Or use development script
./Scripts/docker-dev.sh test
```

### Test Coverage
```bash
# Generate coverage report
./Scripts/docker-dev.sh coverage

# View report
open htmlcov/index.html
```

## 🔍 Troubleshooting

### Common Issues

#### Container Won't Start
```bash
# Check logs
./Scripts/docker-setup.sh logs

# Check Docker status
docker ps -a

# Rebuild images
./Scripts/docker-setup.sh build
```

#### Permission Issues
```bash
# Fix file permissions
chmod +x Scripts/*.sh

# Check container permissions
docker-compose exec second-brain ls -la
```

#### Out of Memory
```bash
# Check Docker memory limits
docker stats

# Increase Docker memory in Docker Desktop
# Settings > Resources > Memory
```

#### Port Conflicts
```bash
# Check port usage
lsof -i :8000

# Change ports in docker-compose.yml
ports:
  - "8001:8000"  # Use different host port
```

### Debugging

#### Access Container Shell
```bash
# Production container
./Scripts/docker-setup.sh shell

# Development container
./Scripts/docker-dev.sh shell
```

#### Check Container Health
```bash
# Container status
./Scripts/docker-setup.sh status

# Health check
docker-compose exec second-brain python3 Scripts/semantic_search.py --stats
```

#### View Logs
```bash
# Production logs
./Scripts/docker-setup.sh logs

# Development logs
./Scripts/docker-dev.sh logs

# All logs
docker-compose logs
```

## 🚀 Deployment

### Production Deployment

#### Single Container
```bash
# Build and start
./Scripts/docker-setup.sh setup

# Check status
./Scripts/docker-setup.sh status
```

#### Docker Compose
```bash
# Start all services
docker-compose up -d

# Check status
docker-compose ps
```

### Cloud Deployment

#### AWS ECS
```yaml
# ecs-task-definition.json
{
  "family": "second-brain",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "1024",
  "memory": "2048",
  "containerDefinitions": [
    {
      "name": "second-brain",
      "image": "your-registry/second-brain:latest",
      "portMappings": [
        {
          "containerPort": 8000,
          "protocol": "tcp"
        }
      ]
    }
  ]
}
```

#### Google Cloud Run
```bash
# Build and push
docker build -t gcr.io/your-project/second-brain .
docker push gcr.io/your-project/second-brain

# Deploy
gcloud run deploy second-brain \
  --image gcr.io/your-project/second-brain \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated
```

#### Azure Container Instances
```bash
# Deploy
az container create \
  --resource-group myResourceGroup \
  --name second-brain \
  --image your-registry/second-brain:latest \
  --ports 8000 \
  --dns-name-label second-brain
```

## 🔒 Security

### Best Practices
- ✅ Non-root user in container
- ✅ Minimal base image
- ✅ No secrets in image
- ✅ Health checks enabled
- ✅ Resource limits set

### Security Scanning
```bash
# Scan image for vulnerabilities
docker scan second-brain:latest

# Use security-focused base image
FROM python:3.11-slim-bullseye
```

## 📊 Monitoring

### Health Checks
```bash
# Built-in health check
docker-compose exec second-brain python3 Scripts/semantic_search.py --stats

# Custom health check
curl -f http://localhost:8000/health || exit 1
```

### Logging
```bash
# View logs
docker-compose logs -f second-brain

# Log to file
docker-compose logs second-brain > logs/second-brain.log
```

### Metrics
```bash
# Container stats
docker stats second-brain

# Resource usage
docker-compose exec second-brain top
```

## 🔄 CI/CD Integration

### GitHub Actions
```yaml
# .github/workflows/docker.yml
name: Docker Build and Test

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build and test
        run: |
          ./Scripts/docker-setup.sh build
          ./Scripts/docker-setup.sh test
```

### GitLab CI
```yaml
# .gitlab-ci.yml
stages:
  - test
  - build
  - deploy

test:
  stage: test
  script:
    - ./Scripts/docker-setup.sh build
    - ./Scripts/docker-setup.sh test

build:
  stage: build
  script:
    - docker build -t $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA .
    - docker push $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA
```

## 📈 Performance

### Optimization Tips
- Use multi-stage builds to reduce image size
- Leverage Docker layer caching
- Use .dockerignore to exclude unnecessary files
- Set appropriate resource limits
- Use health checks for better reliability

### Resource Limits
```yaml
# docker-compose.yml
services:
  second-brain:
    deploy:
      resources:
        limits:
          cpus: '2.0'
          memory: 4G
        reservations:
          cpus: '1.0'
          memory: 2G
```

## 🎯 Use Cases

### Development
- Consistent development environment
- Easy onboarding for new developers
- Isolated testing environment
- Hot reload for rapid development

### Production
- Consistent deployment across environments
- Easy scaling and orchestration
- Simplified dependency management
- Better resource utilization

### CI/CD
- Reproducible builds
- Automated testing
- Easy deployment pipelines
- Environment parity

## 📚 Additional Resources

### Documentation
- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Second Brain Documentation](README.md)

### Community
- [Docker Community](https://www.docker.com/community)
- [GitHub Issues](https://github.com/your-repo/issues)
- [Discord Community](https://discord.gg/your-server)

---

**Last Updated**: October 14, 2025  
**Docker Version**: 20.10+  
**Status**: ✅ Production Ready
