#!/bin/bash

# Cross-platform compatibility checker for Second Brain
# Checks system requirements and provides installation guidance

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Function to check if command exists
check_command() {
    local cmd="$1"
    local name="$2"
    local install_hint="$3"
    
    if command -v "$cmd" >/dev/null 2>&1; then
        echo -e "${GREEN}✅ $name${NC}"
        return 0
    else
        echo -e "${RED}❌ $name${NC}"
        if [ -n "$install_hint" ]; then
            echo -e "${YELLOW}   💡 $install_hint${NC}"
        fi
        return 1
    fi
}

# Function to check Python package
check_python_package() {
    local package="$1"
    local name="$2"
    
    if python3 -c "import $package" >/dev/null 2>&1; then
        echo -e "${GREEN}✅ $name${NC}"
        return 0
    else
        echo -e "${RED}❌ $name${NC}"
        echo -e "${YELLOW}   💡 Install with: pip install $package${NC}"
        return 1
    fi
}

# Function to detect OS
detect_os() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macOS"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "Linux"
    elif [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "win32" ]]; then
        echo "Windows"
    else
        echo "Unknown"
    fi
}

# Main compatibility check
main() {
    echo -e "${PURPLE}🔍 Second Brain Compatibility Check${NC}"
    echo -e "${BLUE}System: $(detect_os) ($OSTYPE)${NC}"
    echo ""
    
    local issues=0
    
    # Check basic requirements
    echo -e "${BLUE}📋 Basic Requirements:${NC}"
    check_command "bash" "Bash Shell" || ((issues++))
    check_command "python3" "Python 3" "Install Python 3.8+ from python.org" || ((issues++))
    check_command "pip3" "pip3" "Usually comes with Python 3" || ((issues++))
    
    echo ""
    
    # Check optional but recommended tools
    echo -e "${BLUE}🛠️  Optional Tools:${NC}"
    check_command "jq" "jq (JSON processor)" "Install with your package manager" || ((issues++))
    check_command "git" "Git" "Install from git-scm.com" || ((issues++))
    
    echo ""
    
    # Check editors
    echo -e "${BLUE}📝 Editors:${NC}"
    local editor_found=false
    if check_command "code" "VS Code"; then
        editor_found=true
    fi
    if check_command "vim" "Vim"; then
        editor_found=true
    fi
    if check_command "nano" "Nano"; then
        editor_found=true
    fi
    if check_command "open" "macOS Open"; then
        editor_found=true
    fi
    if check_command "xdg-open" "Linux XDG Open"; then
        editor_found=true
    fi
    
    if [ "$editor_found" = false ]; then
        echo -e "${YELLOW}⚠️  No text editor found. Install VS Code, Vim, or Nano${NC}"
        ((issues++))
    fi
    
    echo ""
    
    # Check Python packages
    echo -e "${BLUE}🐍 Python Packages:${NC}"
    check_python_package "numpy" "NumPy" || ((issues++))
    check_python_package "sentence_transformers" "Sentence Transformers" || ((issues++))
    check_python_package "torch" "PyTorch" || ((issues++))
    
    echo ""
    
    # Check file permissions
    echo -e "${BLUE}📁 File Permissions:${NC}"
    if [ -w "." ]; then
        echo -e "${GREEN}✅ Write access to current directory${NC}"
    else
        echo -e "${RED}❌ No write access to current directory${NC}"
        ((issues++))
    fi
    
    if [ -r "." ]; then
        echo -e "${GREEN}✅ Read access to current directory${NC}"
    else
        echo -e "${RED}❌ No read access to current directory${NC}"
        ((issues++))
    fi
    
    echo ""
    
    # Summary
    if [ $issues -eq 0 ]; then
        echo -e "${GREEN}🎉 All compatibility checks passed!${NC}"
        echo -e "${GREEN}Your system is ready for Second Brain.${NC}"
        exit 0
    else
        echo -e "${YELLOW}⚠️  Found $issues compatibility issues.${NC}"
        echo -e "${YELLOW}Please address the issues above before using Second Brain.${NC}"
        echo ""
        echo -e "${BLUE}💡 Quick fixes:${NC}"
        echo -e "${YELLOW}  • Install Python packages: pip install -r requirements.txt${NC}"
        echo -e "${YELLOW}  • Install jq: $(Scripts/detect_package_manager.sh | grep 'Install jq' | cut -d: -f2- | xargs)${NC}"
        echo -e "${YELLOW}  • Install VS Code: https://code.visualstudio.com/${NC}"
        exit 1
    fi
}

# Run main function
main "$@"
