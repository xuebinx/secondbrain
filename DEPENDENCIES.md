# 📦 Dependencies Guide for Second Brain

## Overview

This guide provides detailed information about all dependencies required for the Second Brain semantic search system.

## 🔍 Quick Dependency Check

```bash
# Check all dependencies
./Scripts/check_dependencies.sh

# Check and auto-install missing dependencies
./Scripts/check_dependencies.sh --fix

# Check only Python packages
./Scripts/check_dependencies.sh --python-only

# Check only system dependencies
./Scripts/check_dependencies.sh --system-only

# Verbose output with version information
./Scripts/check_dependencies.sh --verbose

# Minimal output, only show issues
./Scripts/check_dependencies.sh --quiet
```

## 📋 Required Dependencies

These dependencies **must** be installed for Second Brain to function:

### System Requirements

| Dependency | Version | Purpose | Installation |
|------------|---------|---------|--------------|
| **Bash** | 4.0+ | Script execution | Usually pre-installed |
| **Python 3** | 3.8+ | Core runtime | [python.org](https://www.python.org/downloads/) |
| **pip3** | Latest | Python package manager | Comes with Python |

### Python Packages

| Package | Version | Purpose | Installation |
|---------|---------|---------|--------------|
| **sentence-transformers** | 2.2.0+ | Semantic embeddings | `pip3 install sentence-transformers` |
| **torch** | Latest | ML framework | `pip3 install torch` |
| **numpy** | 1.24.0+ | Numerical operations | `pip3 install numpy` |

## 🔧 Recommended Dependencies

These dependencies are **highly recommended** for full functionality:

### System Tools

| Tool | Purpose | Installation |
|------|---------|--------------|
| **jq** | JSON processing for search index | `brew install jq` (macOS)<br>`sudo apt install jq` (Ubuntu) |
| **git** | Version control | [git-scm.com](https://git-scm.com/downloads) |
| **curl** | HTTP requests | Usually pre-installed |

### Python Packages

| Package | Purpose | Installation |
|---------|---------|--------------|
| **nltk** | Natural language processing | `pip3 install nltk` |
| **requests** | HTTP library | `pip3 install requests` |
| **pyyaml** | YAML configuration | `pip3 install pyyaml` |

## ⭐ Optional Dependencies

These dependencies provide **additional features** but aren't required:

### Editors

| Editor | Purpose | Installation |
|--------|---------|--------------|
| **VS Code** | Recommended text editor | [code.visualstudio.com](https://code.visualstudio.com/) |
| **Vim** | Terminal text editor | Usually pre-installed |
| **Nano** | Simple terminal editor | Usually pre-installed |

### Development Tools

| Tool | Purpose | Installation |
|------|---------|--------------|
| **Docker** | Containerization | [docker.com](https://www.docker.com/get-started) |
| **pytest** | Testing framework | `pip3 install pytest` |
| **black** | Code formatter | `pip3 install black` |
| **flake8** | Code linter | `pip3 install flake8` |

### Advanced Features

| Package | Purpose | Installation |
|---------|---------|--------------|
| **CUDA** | GPU acceleration (NVIDIA) | [developer.nvidia.com](https://developer.nvidia.com/cuda-downloads) |
| **textblob** | Advanced NLP | `pip3 install textblob` |
| **spacy** | NLP library | `pip3 install spacy` |
| **pandas** | Data analysis | `pip3 install pandas` |

## 🚀 Installation Guides

### Complete Installation (All Dependencies)

```bash
# Clone repository
git clone <repository-url>
cd second-brain

# Check current status
./Scripts/check_dependencies.sh

# Auto-install Python dependencies
./Scripts/check_dependencies.sh --fix

# Or manually install from requirements.txt
pip3 install -r requirements.txt
```

### Platform-Specific Installation

#### macOS
```bash
# Install Homebrew (if not installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install system dependencies
brew install python3 jq git

# Install Python packages
pip3 install -r requirements.txt

# Verify installation
./Scripts/check_dependencies.sh
```

#### Ubuntu/Debian
```bash
# Update package list
sudo apt update

# Install system dependencies
sudo apt install python3 python3-pip jq git curl

# Install Python packages
pip3 install -r requirements.txt

# Verify installation
./Scripts/check_dependencies.sh
```

#### CentOS/RHEL
```bash
# Install system dependencies
sudo yum install python3 python3-pip jq git curl

# Install Python packages
pip3 install -r requirements.txt

# Verify installation
./Scripts/check_dependencies.sh
```

#### Windows (WSL2)
```bash
# In WSL2 Ubuntu/Debian terminal
sudo apt update
sudo apt install python3 python3-pip jq git curl

# Install Python packages
pip3 install -r requirements.txt

# Verify installation
./Scripts/check_dependencies.sh
```

### Docker Installation (Recommended)

```bash
# Install Docker Desktop
# macOS: https://docs.docker.com/desktop/install/mac-install/
# Windows: https://docs.docker.com/desktop/install/windows-install/
# Linux: https://docs.docker.com/engine/install/

# Complete Docker setup
./Scripts/docker-setup.sh setup

# All dependencies are included in the container!
```

## 🔧 Dependency Management

### Virtual Environments (Recommended)

Using Python virtual environments prevents dependency conflicts:

```bash
# Create virtual environment
python3 -m venv venv

# Activate virtual environment
source venv/bin/activate  # macOS/Linux
venv\Scripts\activate     # Windows

# Install dependencies
pip install -r requirements.txt

# Deactivate when done
deactivate
```

### Updating Dependencies

```bash
# Update all Python packages
pip3 install --upgrade -r requirements.txt

# Update specific package
pip3 install --upgrade sentence-transformers

# Check for outdated packages
pip3 list --outdated
```

### Freezing Dependencies

```bash
# Generate current dependency list
pip3 freeze > requirements-frozen.txt

# Install exact versions
pip3 install -r requirements-frozen.txt
```

## 🧪 Dependency Verification

### Automated Checks

```bash
# Full dependency check
./Scripts/check_dependencies.sh

# Check with detailed output
./Scripts/check_dependencies.sh --verbose

# Check specific components
./Scripts/check_dependencies.sh --system-only
./Scripts/check_dependencies.sh --python-only
```

### Manual Verification

```bash
# Check Python version
python3 --version  # Should be 3.8+

# Check pip version
pip3 --version

# Check specific package
python3 -c "import sentence_transformers; print(sentence_transformers.__version__)"

# Check system tools
jq --version
git --version
```

## 🐛 Troubleshooting

### Common Issues

#### Python Import Errors
```bash
# Problem: "ModuleNotFoundError: No module named 'sentence_transformers'"
# Solution:
pip3 install sentence-transformers

# If that doesn't work, check Python path:
which python3
which pip3

# Ensure pip is installing to the correct Python:
python3 -m pip install sentence-transformers
```

#### Permission Errors
```bash
# Problem: "Permission denied" when installing packages
# Solution (Option 1): Use --user flag
pip3 install --user sentence-transformers

# Solution (Option 2): Use virtual environment
python3 -m venv venv
source venv/bin/activate
pip install sentence-transformers
```

#### Version Conflicts
```bash
# Problem: Package version incompatibilities
# Solution: Use virtual environment
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

#### GPU/CUDA Issues
```bash
# Problem: CUDA not detected
# Check CUDA availability:
python3 -c "import torch; print(torch.cuda.is_available())"

# Force CPU usage:
./Scripts/semantic_search.py --cpu
```

### Platform-Specific Issues

#### macOS
- **Homebrew not in PATH**: `echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zshrc`
- **Command Line Tools**: `xcode-select --install`

#### Linux
- **Python 3.8+ not available**: Use deadsnakes PPA on Ubuntu
  ```bash
  sudo add-apt-repository ppa:deadsnakes/ppa
  sudo apt update
  sudo apt install python3.9
  ```

#### Windows (WSL2)
- **WSL2 not installed**: `wsl --install` in PowerShell (as admin)
- **Python not found**: Install within WSL, not Windows

## 📊 System Requirements

### Minimum Requirements
- **OS**: macOS 10.15+, Ubuntu 18.04+, Windows 10+ (WSL2)
- **CPU**: 2 cores
- **RAM**: 4GB
- **Disk**: 2GB free space
- **Python**: 3.8+

### Recommended Requirements
- **OS**: Latest stable version
- **CPU**: 4+ cores
- **RAM**: 8GB+
- **Disk**: 5GB+ free space
- **Python**: 3.9+
- **GPU**: NVIDIA GPU with CUDA support (optional)

## 🔒 Security Considerations

### Dependency Security

```bash
# Check for security vulnerabilities
pip3 install safety
safety check

# Update vulnerable packages
pip3 install --upgrade <package-name>
```

### Best Practices
- ✅ Use virtual environments
- ✅ Keep dependencies updated
- ✅ Review dependency licenses
- ✅ Use pinned versions in production
- ✅ Regularly check for security updates

## 📚 Additional Resources

### Official Documentation
- [Python Documentation](https://docs.python.org/3/)
- [Sentence Transformers](https://www.sbert.net/)
- [PyTorch](https://pytorch.org/docs/)
- [NumPy](https://numpy.org/doc/)

### Package Managers
- [Homebrew](https://brew.sh/) (macOS)
- [APT](https://wiki.debian.org/Apt) (Debian/Ubuntu)
- [pip](https://pip.pypa.io/) (Python)

### Community Support
- [GitHub Issues](https://github.com/your-repo/issues)
- [Discord Community](https://discord.gg/your-server)
- [Stack Overflow](https://stackoverflow.com/questions/tagged/second-brain)

---

**Last Updated**: October 16, 2025  
**Dependency Checker Version**: 1.0  
**Status**: ✅ Production Ready
