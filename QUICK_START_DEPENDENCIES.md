# 🚀 Quick Start: Dependency Setup

## One-Command Setup

```bash
# Check all dependencies and get installation guidance
./Scripts/check_dependencies.sh

# Auto-install missing Python dependencies
./Scripts/check_dependencies.sh --fix
```

## Step-by-Step Setup

### 1. Check Current Status
```bash
./Scripts/check_dependencies.sh
```

### 2. Install System Dependencies

**macOS:**
```bash
brew install python3 jq git
```

**Ubuntu/Debian:**
```bash
sudo apt install python3 python3-pip jq git
```

**CentOS/RHEL:**
```bash
sudo yum install python3 python3-pip jq git
```

### 3. Install Python Packages
```bash
# Option A: Auto-install
./Scripts/check_dependencies.sh --fix

# Option B: Manual install
pip3 install -r requirements.txt

# Option C: Individual packages
pip3 install sentence-transformers torch numpy
```

### 4. Verify Installation
```bash
./Scripts/check_dependencies.sh
```

## Common Scenarios

### Fresh Install
```bash
# 1. Check what's needed
./Scripts/check_dependencies.sh

# 2. Auto-fix
./Scripts/check_dependencies.sh --fix

# 3. Verify
./Scripts/check_dependencies.sh
```

### Only Python Packages Missing
```bash
pip3 install -r requirements.txt
```

### Using Docker (No Dependencies Needed!)
```bash
./Scripts/docker-setup.sh setup
```

## Troubleshooting

### "Command not found" errors
```bash
# Install system dependencies for your platform
# See platform-specific instructions above
```

### "ModuleNotFoundError" errors
```bash
# Install Python packages
pip3 install -r requirements.txt

# Or use the fixer
./Scripts/check_dependencies.sh --fix
```

### Permission errors
```bash
# Use --user flag
pip3 install --user -r requirements.txt

# Or use virtual environment
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

## Next Steps

After dependencies are installed:

```bash
# Build semantic search index
./Scripts/rebuild_index.sh

# Try a search
./Scripts/search.sh -s "test query"

# Create a note
./Scripts/create_note.sh "My First Note" "Personal"
```

## Need Help?

- **Detailed Guide**: See [DEPENDENCIES.md](DEPENDENCIES.md)
- **Full Documentation**: See [README.md](README.md)
- **Compatibility Info**: See [CROSS_PLATFORM_COMPATIBILITY.md](CROSS_PLATFORM_COMPATIBILITY.md)
- **Docker Guide**: See [DOCKER_GUIDE.md](DOCKER_GUIDE.md)

---

**Estimated Setup Time**: 5-10 minutes  
**Last Updated**: October 16, 2025
