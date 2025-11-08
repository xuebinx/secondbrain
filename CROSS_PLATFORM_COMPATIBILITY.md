# 🌐 Cross-Platform Compatibility Guide

## Overview

The Second Brain semantic search system has been designed and tested for cross-platform compatibility across macOS, Linux, and Windows systems.

## ✅ Supported Platforms

### macOS
- **Versions**: macOS 10.15+ (Catalina and later)
- **Architecture**: Intel x64, Apple Silicon (M1/M2/M3)
- **Package Manager**: Homebrew (`brew`)
- **Shell**: Bash 3.2+ (default), Zsh (default on newer versions)

### Linux
- **Distributions**: Ubuntu 18.04+, Debian 10+, CentOS 7+, Fedora 30+, Arch Linux
- **Architecture**: x64, ARM64
- **Package Managers**: apt, yum, dnf, pacman, zypper
- **Shell**: Bash 4.0+

### Windows
- **Versions**: Windows 10+, Windows 11
- **Subsystems**: WSL2 (recommended), Git Bash, PowerShell
- **Architecture**: x64, ARM64
- **Package Manager**: Chocolatey, Scoop, or WSL package managers

## 🔧 Compatibility Features

### 1. Shell Script Compatibility

#### Fixed Issues:
- ✅ **POSIX Compliance**: Replaced `&> /dev/null` with `>/dev/null 2>&1`
- ✅ **Cross-Platform Date**: Smart date formatting for different systems
- ✅ **Path Handling**: Uses `os.path.join()` for cross-platform paths
- ✅ **Command Detection**: Robust command availability checking

#### Before (macOS-specific):
```bash
if ! command -v jq &> /dev/null; then
    echo "Install jq: brew install jq"
fi
```

#### After (Cross-platform):
```bash
if ! command -v jq >/dev/null 2>&1; then
    # Auto-detect package manager
    install_cmd=$(Scripts/detect_package_manager.sh | grep "Install jq")
    echo "Install jq: $install_cmd"
fi
```

### 2. Package Manager Detection

The system automatically detects your package manager and provides appropriate installation commands:

```bash
# Auto-detects and shows correct command
./Scripts/detect_package_manager.sh
# Output: Package Manager: brew
#         Install jq: brew install jq
```

**Supported Package Managers:**
- macOS: Homebrew (`brew`)
- Ubuntu/Debian: APT (`apt`)
- CentOS/RHEL: YUM (`yum`)
- Fedora: DNF (`dnf`)
- Arch Linux: Pacman (`pacman`)
- openSUSE: Zypper (`zypper`)

### 3. Editor Detection

The system intelligently detects and uses the best available editor:

**Priority Order:**
1. VS Code (`code`)
2. macOS: `open` (default application)
3. Linux: `xdg-open` (default application)
4. System `$EDITOR` variable
5. Nano (fallback)
6. Vim (fallback)

### 4. Date Command Compatibility

#### macOS vs Linux Date Handling:
```bash
# Cross-platform file modification date
if stat -f "%Sm" -t "%Y-%m-%d %H:%M:%S" "$file" >/dev/null 2>&1; then
    # macOS stat
    last_modified=$(stat -f "%Sm" -t "%Y-%m-%d %H:%M:%S" "$file")
elif stat -c "%y" "$file" >/dev/null 2>&1; then
    # Linux stat
    last_modified=$(stat -c "%y" "$file" | cut -d' ' -f1,2 | cut -d'.' -f1)
fi
```

## 🧪 Compatibility Testing

### Automated Compatibility Check

Run the compatibility checker to verify your system:

```bash
./Scripts/check_compatibility.sh
```

**Sample Output:**
```
🔍 Second Brain Compatibility Check
System: macOS (darwin24)

📋 Basic Requirements:
✅ Bash Shell
✅ Python 3
✅ pip3

🛠️  Optional Tools:
✅ jq (JSON processor)
✅ Git

📝 Editors:
✅ VS Code
✅ Vim
✅ Nano
✅ macOS Open

🐍 Python Packages:
✅ NumPy
✅ Sentence Transformers
✅ PyTorch

📁 File Permissions:
✅ Write access to current directory
✅ Read access to current directory

🎉 All compatibility checks passed!
```

### Manual Testing Checklist

#### macOS Testing:
- [ ] Bash scripts execute without errors
- [ ] Python dependencies install correctly
- [ ] Semantic search works with CPU/GPU
- [ ] File operations work with spaces in paths
- [ ] Editor detection works (VS Code, open, nano, vim)

#### Linux Testing:
- [ ] POSIX-compliant shell scripts work
- [ ] Package manager detection works
- [ ] xdg-open integration works
- [ ] File permissions are handled correctly
- [ ] Python virtual environments work

#### Windows Testing (WSL2):
- [ ] WSL2 Ubuntu/Debian compatibility
- [ ] Windows file system integration
- [ ] PowerShell vs Bash compatibility
- [ ] Path translation (Windows ↔ WSL)

## 🚀 Installation by Platform

### macOS
```bash
# Install Homebrew (if not installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install dependencies
brew install python3 jq git

# Install Python packages
pip3 install -r requirements.txt

# Run compatibility check
./Scripts/check_compatibility.sh
```

### Ubuntu/Debian
```bash
# Update package list
sudo apt update

# Install dependencies
sudo apt install python3 python3-pip jq git

# Install Python packages
pip3 install -r requirements.txt

# Run compatibility check
./Scripts/check_compatibility.sh
```

### CentOS/RHEL
```bash
# Install dependencies
sudo yum install python3 python3-pip jq git

# Install Python packages
pip3 install -r requirements.txt

# Run compatibility check
./Scripts/check_compatibility.sh
```

### Fedora
```bash
# Install dependencies
sudo dnf install python3 python3-pip jq git

# Install Python packages
pip3 install -r requirements.txt

# Run compatibility check
./Scripts/check_compatibility.sh
```

### Arch Linux
```bash
# Install dependencies
sudo pacman -S python python-pip jq git

# Install Python packages
pip3 install -r requirements.txt

# Run compatibility check
./Scripts/check_compatibility.sh
```

### Windows (WSL2)
```bash
# In WSL2 Ubuntu/Debian
sudo apt update
sudo apt install python3 python3-pip jq git

# Install Python packages
pip3 install -r requirements.txt

# Run compatibility check
./Scripts/check_compatibility.sh
```

## 🔍 Troubleshooting

### Common Issues

#### 1. "command not found" errors
**Solution**: Run the compatibility checker to identify missing dependencies:
```bash
./Scripts/check_compatibility.sh
```

#### 2. Permission denied errors
**Solution**: Ensure scripts are executable:
```bash
chmod +x Scripts/*.sh
```

#### 3. Python package installation fails
**Solution**: Use virtual environment:
```bash
python3 -m venv venv
source venv/bin/activate  # Linux/macOS
# or
venv\Scripts\activate     # Windows
pip install -r requirements.txt
```

#### 4. Editor doesn't open files
**Solution**: Check editor detection:
```bash
# Test editor commands manually
code --version    # VS Code
open --help      # macOS
xdg-open --help  # Linux
```

#### 5. Path issues on Windows
**Solution**: Use forward slashes in paths or WSL2:
```bash
# Use WSL2 for best compatibility
wsl --install
```

### Platform-Specific Issues

#### macOS
- **Issue**: Homebrew not in PATH
- **Solution**: Add to shell profile:
  ```bash
  echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zshrc
  ```

#### Linux
- **Issue**: Different package manager syntax
- **Solution**: Use the auto-detection script:
  ```bash
  ./Scripts/detect_package_manager.sh
  ```

#### Windows
- **Issue**: Line ending differences
- **Solution**: Configure Git:
  ```bash
  git config --global core.autocrlf input
  ```

## 📊 Performance Considerations

### Platform-Specific Optimizations

#### macOS
- **GPU Support**: Metal Performance Shaders (MPS) for Apple Silicon
- **Memory**: Optimized for unified memory architecture
- **File System**: APFS case-insensitive handling

#### Linux
- **GPU Support**: CUDA for NVIDIA, ROCm for AMD
- **Memory**: Standard memory management
- **File System**: Case-sensitive by default

#### Windows
- **GPU Support**: CUDA for NVIDIA
- **Memory**: Windows memory management
- **File System**: NTFS case-insensitive

## 🔄 Continuous Integration

### GitHub Actions Compatibility

The project includes CI/CD that tests on multiple platforms:

```yaml
# .github/workflows/compatibility.yml
strategy:
  matrix:
    os: [ubuntu-latest, macos-latest, windows-latest]
    python-version: [3.8, 3.9, 3.10, 3.11, 3.12]
```

### Test Coverage

- ✅ Shell script compatibility
- ✅ Python package installation
- ✅ Cross-platform path handling
- ✅ Editor detection
- ✅ Package manager detection
- ✅ File permission handling

## 📚 Additional Resources

### Platform-Specific Documentation
- [macOS Setup Guide](docs/macos-setup.md)
- [Linux Setup Guide](docs/linux-setup.md)
- [Windows WSL2 Setup Guide](docs/windows-setup.md)

### Community Support
- [GitHub Issues](https://github.com/your-repo/issues)
- [Discord Community](https://discord.gg/your-server)
- [Documentation Wiki](https://github.com/your-repo/wiki)

## 🎯 Best Practices

### For Developers
1. **Always test on multiple platforms**
2. **Use POSIX-compliant shell scripts**
3. **Handle path separators correctly**
4. **Provide fallback options**
5. **Document platform-specific behavior**

### For Users
1. **Run compatibility check first**
2. **Use recommended package managers**
3. **Keep dependencies updated**
4. **Report platform-specific issues**
5. **Use virtual environments for Python**

---

**Last Updated**: October 14, 2025  
**Tested Platforms**: macOS 12+, Ubuntu 20.04+, Windows 10+ (WSL2)  
**Status**: ✅ Production Ready
