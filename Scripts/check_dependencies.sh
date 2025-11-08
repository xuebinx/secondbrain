#!/bin/bash

# Dependency Checker for Second Brain
# Comprehensive check for all required and optional dependencies

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Track issues
CRITICAL_ISSUES=0
WARNINGS=0
OPTIONAL_MISSING=0

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --fix           Attempt to install missing dependencies (requires sudo)"
    echo "  --verbose       Show detailed information"
    echo "  --python-only   Check only Python dependencies"
    echo "  --system-only   Check only system dependencies"
    echo "  --quiet         Minimal output, only show issues"
    echo "  --help          Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0              # Check all dependencies"
    echo "  $0 --fix        # Check and install missing dependencies"
    echo "  $0 --verbose    # Detailed dependency information"
    echo "  $0 --quiet      # Only show problems"
}

# Function to check command availability
check_command() {
    local cmd="$1"
    local name="$2"
    local type="$3"  # required, recommended, optional
    local install_hint="$4"
    local version_cmd="$5"
    
    if command -v "$cmd" >/dev/null 2>&1; then
        local version=""
        if [ -n "$version_cmd" ]; then
            version=$(eval "$version_cmd" 2>/dev/null | head -1 || echo "")
        fi
        
        if [ "$QUIET_MODE" != "true" ]; then
            echo -e "${GREEN}✅ $name${NC}"
            if [ -n "$version" ] && [ "$VERBOSE_MODE" = "true" ]; then
                echo -e "${CYAN}   Version: $version${NC}"
            fi
        fi
        return 0
    else
        case "$type" in
            "required")
                echo -e "${RED}❌ $name (REQUIRED)${NC}"
                if [ -n "$install_hint" ]; then
                    echo -e "${YELLOW}   💡 Install: $install_hint${NC}"
                fi
                ((CRITICAL_ISSUES++))
                return 1
                ;;
            "recommended")
                echo -e "${YELLOW}⚠️  $name (RECOMMENDED)${NC}"
                if [ -n "$install_hint" ]; then
                    echo -e "${YELLOW}   💡 Install: $install_hint${NC}"
                fi
                ((WARNINGS++))
                return 1
                ;;
            "optional")
                if [ "$QUIET_MODE" != "true" ]; then
                    echo -e "${CYAN}ℹ️  $name (optional, not installed)${NC}"
                    if [ -n "$install_hint" ] && [ "$VERBOSE_MODE" = "true" ]; then
                        echo -e "${CYAN}   💡 Install: $install_hint${NC}"
                    fi
                fi
                ((OPTIONAL_MISSING++))
                return 1
                ;;
        esac
    fi
}

# Function to check Python package
check_python_package() {
    local package="$1"
    local name="$2"
    local type="$3"  # required, recommended, optional
    local import_name="${4:-$package}"
    
    if python3 -c "import $import_name" >/dev/null 2>&1; then
        local version=""
        if [ "$VERBOSE_MODE" = "true" ]; then
            version=$(python3 -c "import $import_name; print(getattr($import_name, '__version__', 'unknown'))" 2>/dev/null || echo "")
        fi
        
        if [ "$QUIET_MODE" != "true" ]; then
            echo -e "${GREEN}✅ $name${NC}"
            if [ -n "$version" ] && [ "$version" != "unknown" ]; then
                echo -e "${CYAN}   Version: $version${NC}"
            fi
        fi
        return 0
    else
        case "$type" in
            "required")
                echo -e "${RED}❌ $name (REQUIRED)${NC}"
                echo -e "${YELLOW}   💡 Install: pip3 install $package${NC}"
                ((CRITICAL_ISSUES++))
                return 1
                ;;
            "recommended")
                echo -e "${YELLOW}⚠️  $name (RECOMMENDED)${NC}"
                echo -e "${YELLOW}   💡 Install: pip3 install $package${NC}"
                ((WARNINGS++))
                return 1
                ;;
            "optional")
                if [ "$QUIET_MODE" != "true" ]; then
                    echo -e "${CYAN}ℹ️  $name (optional, not installed)${NC}"
                    if [ "$VERBOSE_MODE" = "true" ]; then
                        echo -e "${CYAN}   💡 Install: pip3 install $package${NC}"
                    fi
                fi
                ((OPTIONAL_MISSING++))
                return 1
                ;;
        esac
    fi
}

# Function to check system dependencies
check_system_dependencies() {
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${PURPLE}🖥️  System Dependencies${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""
    
    # Required
    echo -e "${BLUE}📋 Required:${NC}"
    check_command "bash" "Bash Shell" "required" "Usually pre-installed" "bash --version | head -1"
    check_command "python3" "Python 3" "required" "https://www.python.org/downloads/" "python3 --version"
    check_command "pip3" "pip3 (Python package manager)" "required" "python3 -m ensurepip" "pip3 --version"
    echo ""
    
    # Recommended
    echo -e "${BLUE}🔧 Recommended:${NC}"
    check_command "jq" "jq (JSON processor)" "recommended" "$(get_install_hint jq)" "jq --version"
    check_command "git" "Git" "recommended" "https://git-scm.com/downloads" "git --version"
    check_command "curl" "curl" "recommended" "Usually pre-installed" "curl --version | head -1"
    echo ""
    
    # Optional
    echo -e "${BLUE}⭐ Optional:${NC}"
    check_command "code" "VS Code" "optional" "https://code.visualstudio.com/" "code --version | head -1"
    check_command "vim" "Vim" "optional" "Usually pre-installed" "vim --version | head -1"
    check_command "nano" "Nano" "optional" "Usually pre-installed" "nano --version | head -1"
    check_command "docker" "Docker" "optional" "https://www.docker.com/get-started" "docker --version"
    echo ""
}

# Function to check Python dependencies
check_python_dependencies() {
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${PURPLE}🐍 Python Dependencies${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""
    
    # Check Python version
    if command -v python3 >/dev/null 2>&1; then
        local python_version=$(python3 --version 2>&1 | awk '{print $2}')
        local major=$(echo "$python_version" | cut -d. -f1)
        local minor=$(echo "$python_version" | cut -d. -f2)
        
        if [ "$major" -ge 3 ] && [ "$minor" -ge 8 ]; then
            if [ "$QUIET_MODE" != "true" ]; then
                echo -e "${GREEN}✅ Python version: $python_version (sufficient)${NC}"
            fi
        else
            echo -e "${YELLOW}⚠️  Python version: $python_version (3.8+ recommended)${NC}"
            ((WARNINGS++))
        fi
        echo ""
    fi
    
    # Required packages
    echo -e "${BLUE}📦 Required Packages:${NC}"
    check_python_package "sentence-transformers" "Sentence Transformers" "required" "sentence_transformers"
    check_python_package "torch" "PyTorch" "required" "torch"
    check_python_package "numpy" "NumPy" "required" "numpy"
    echo ""
    
    # Recommended packages
    echo -e "${BLUE}🔧 Recommended Packages:${NC}"
    check_python_package "nltk" "NLTK" "recommended" "nltk"
    check_python_package "requests" "Requests" "recommended" "requests"
    check_python_package "pyyaml" "PyYAML" "recommended" "yaml"
    echo ""
    
    # Development/Optional packages
    echo -e "${BLUE}⭐ Development/Testing Packages:${NC}"
    check_python_package "pytest" "pytest" "optional" "pytest"
    check_python_package "black" "black (code formatter)" "optional" "black"
    check_python_package "flake8" "flake8 (linter)" "optional" "flake8"
    echo ""
}

# Function to check file permissions
check_file_permissions() {
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${PURPLE}📁 File Permissions & Structure${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""
    
    # Check write permissions
    if [ -w "." ]; then
        if [ "$QUIET_MODE" != "true" ]; then
            echo -e "${GREEN}✅ Write access to current directory${NC}"
        fi
    else
        echo -e "${RED}❌ No write access to current directory${NC}"
        ((CRITICAL_ISSUES++))
    fi
    
    # Check key directories
    local dirs=("Scripts" "Config" "Areas" "Projects" "Resources" "Templates")
    local missing_dirs=()
    
    for dir in "${dirs[@]}"; do
        if [ -d "$dir" ]; then
            if [ "$VERBOSE_MODE" = "true" ]; then
                echo -e "${GREEN}✅ Directory: $dir${NC}"
            fi
        else
            missing_dirs+=("$dir")
        fi
    done
    
    if [ ${#missing_dirs[@]} -gt 0 ]; then
        echo -e "${YELLOW}⚠️  Missing directories: ${missing_dirs[*]}${NC}"
        echo -e "${YELLOW}   💡 Run: ./Scripts/setup.sh to create structure${NC}"
        ((WARNINGS++))
    fi
    
    # Check script permissions
    local scripts=("Scripts/search.sh" "Scripts/semantic_search.py" "Scripts/rebuild_index.sh")
    local non_executable=()
    
    for script in "${scripts[@]}"; do
        if [ -f "$script" ]; then
            if [ -x "$script" ]; then
                if [ "$VERBOSE_MODE" = "true" ]; then
                    echo -e "${GREEN}✅ Executable: $script${NC}"
                fi
            else
                non_executable+=("$script")
            fi
        fi
    done
    
    if [ ${#non_executable[@]} -gt 0 ]; then
        echo -e "${YELLOW}⚠️  Non-executable scripts: ${non_executable[*]}${NC}"
        echo -e "${YELLOW}   💡 Fix with: chmod +x Scripts/*.sh Scripts/*.py${NC}"
        ((WARNINGS++))
    fi
    echo ""
}

# Function to check system resources
check_system_resources() {
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${PURPLE}💻 System Resources${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""
    
    # Check available memory
    if command -v free >/dev/null 2>&1; then
        local total_mem=$(free -m | awk 'NR==2{printf "%.0f", $2}')
        local available_mem=$(free -m | awk 'NR==2{printf "%.0f", $7}')
        
        if [ "$total_mem" -ge 4096 ]; then
            echo -e "${GREEN}✅ Total Memory: ${total_mem}MB${NC}"
        else
            echo -e "${YELLOW}⚠️  Total Memory: ${total_mem}MB (4GB+ recommended)${NC}"
            ((WARNINGS++))
        fi
        
        if [ "$available_mem" -ge 2048 ]; then
            echo -e "${GREEN}✅ Available Memory: ${available_mem}MB${NC}"
        else
            echo -e "${YELLOW}⚠️  Available Memory: ${available_mem}MB (2GB+ recommended)${NC}"
            ((WARNINGS++))
        fi
    elif command -v vm_stat >/dev/null 2>&1; then
        # macOS
        local total_mem=$(sysctl -n hw.memsize | awk '{print int($1/1024/1024)}')
        
        if [ "$total_mem" -ge 4096 ]; then
            echo -e "${GREEN}✅ Total Memory: ${total_mem}MB${NC}"
        else
            echo -e "${YELLOW}⚠️  Total Memory: ${total_mem}MB (4GB+ recommended)${NC}"
            ((WARNINGS++))
        fi
    else
        if [ "$VERBOSE_MODE" = "true" ]; then
            echo -e "${CYAN}ℹ️  Could not determine available memory${NC}"
        fi
    fi
    
    # Check disk space
    local available_space=$(df -h . | awk 'NR==2 {print $4}')
    local available_gb=$(df -k . | awk 'NR==2 {print int($4/1024/1024)}')
    
    if [ -n "$available_gb" ] && [ "$available_gb" -ge 2 ]; then
        echo -e "${GREEN}✅ Disk Space: $available_space available${NC}"
    else
        echo -e "${YELLOW}⚠️  Disk Space: $available_space (2GB+ recommended)${NC}"
        ((WARNINGS++))
    fi
    
    # Check CPU cores
    if command -v nproc >/dev/null 2>&1; then
        local cpu_cores=$(nproc)
        echo -e "${GREEN}✅ CPU Cores: $cpu_cores${NC}"
    elif command -v sysctl >/dev/null 2>&1; then
        # macOS
        local cpu_cores=$(sysctl -n hw.ncpu)
        echo -e "${GREEN}✅ CPU Cores: $cpu_cores${NC}"
    fi
    echo ""
}

# Function to get install hint based on package manager
get_install_hint() {
    local package="$1"
    
    if command -v brew >/dev/null 2>&1; then
        echo "brew install $package"
    elif command -v apt >/dev/null 2>&1; then
        echo "sudo apt install $package"
    elif command -v yum >/dev/null 2>&1; then
        echo "sudo yum install $package"
    elif command -v dnf >/dev/null 2>&1; then
        echo "sudo dnf install $package"
    elif command -v pacman >/dev/null 2>&1; then
        echo "sudo pacman -S $package"
    else
        echo "Install $package for your system"
    fi
}

# Function to attempt fixing dependencies
attempt_fix() {
    echo -e "${PURPLE}🔧 Attempting to install missing dependencies...${NC}"
    echo ""
    
    # Install Python packages if pip3 is available
    if command -v pip3 >/dev/null 2>&1; then
        echo -e "${BLUE}Installing Python packages...${NC}"
        
        # Check if requirements.txt exists
        if [ -f "requirements.txt" ]; then
            echo -e "${CYAN}Installing from requirements.txt...${NC}"
            pip3 install -r requirements.txt
        else
            # Install individual packages
            local packages=("sentence-transformers" "torch" "numpy" "nltk" "requests" "pyyaml")
            for package in "${packages[@]}"; do
                if ! python3 -c "import ${package//-/_}" >/dev/null 2>&1; then
                    echo -e "${CYAN}Installing $package...${NC}"
                    pip3 install "$package"
                fi
            done
        fi
        echo ""
    fi
    
    # Fix script permissions
    if [ -d "Scripts" ]; then
        echo -e "${BLUE}Fixing script permissions...${NC}"
        chmod +x Scripts/*.sh Scripts/*.py 2>/dev/null || true
        echo ""
    fi
    
    echo -e "${GREEN}✅ Auto-fix completed${NC}"
    echo -e "${YELLOW}💡 Re-run this script to verify all dependencies${NC}"
    echo ""
}

# Function to show summary
show_summary() {
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${PURPLE}📊 Summary${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""
    
    if [ $CRITICAL_ISSUES -eq 0 ] && [ $WARNINGS -eq 0 ]; then
        echo -e "${GREEN}🎉 All dependencies are satisfied!${NC}"
        echo -e "${GREEN}✅ Your system is ready to use Second Brain${NC}"
        echo ""
        echo -e "${BLUE}💡 Next steps:${NC}"
        echo -e "${YELLOW}  • Run semantic search: ./Scripts/search.sh -s \"query\"${NC}"
        echo -e "${YELLOW}  • Create a note: ./Scripts/create_note.sh \"Title\" \"Area\"${NC}"
        echo -e "${YELLOW}  • Build embeddings: ./Scripts/rebuild_index.sh${NC}"
    else
        if [ $CRITICAL_ISSUES -gt 0 ]; then
            echo -e "${RED}❌ Critical Issues: $CRITICAL_ISSUES${NC}"
            echo -e "${RED}   These must be resolved before using Second Brain${NC}"
            echo ""
        fi
        
        if [ $WARNINGS -gt 0 ]; then
            echo -e "${YELLOW}⚠️  Warnings: $WARNINGS${NC}"
            echo -e "${YELLOW}   System will work but some features may be limited${NC}"
            echo ""
        fi
        
        if [ $OPTIONAL_MISSING -gt 0 ]; then
            if [ "$VERBOSE_MODE" = "true" ]; then
                echo -e "${CYAN}ℹ️  Optional dependencies not installed: $OPTIONAL_MISSING${NC}"
                echo -e "${CYAN}   These are not required but provide additional features${NC}"
                echo ""
            fi
        fi
        
        echo -e "${BLUE}💡 Recommended actions:${NC}"
        if [ $CRITICAL_ISSUES -gt 0 ]; then
            echo -e "${YELLOW}  1. Install missing required dependencies${NC}"
            echo -e "${YELLOW}  2. Re-run this script to verify${NC}"
            echo -e "${YELLOW}  3. Or try: $0 --fix (auto-install)${NC}"
        else
            echo -e "${YELLOW}  • Install recommended dependencies for full functionality${NC}"
            echo -e "${YELLOW}  • Or try: $0 --fix (auto-install)${NC}"
        fi
    fi
    echo ""
}

# Main function
main() {
    local CHECK_SYSTEM=true
    local CHECK_PYTHON=true
    local FIX_MODE=false
    VERBOSE_MODE=false
    QUIET_MODE=false
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            --fix)
                FIX_MODE=true
                shift
                ;;
            --verbose)
                VERBOSE_MODE=true
                shift
                ;;
            --python-only)
                CHECK_SYSTEM=false
                shift
                ;;
            --system-only)
                CHECK_PYTHON=false
                shift
                ;;
            --quiet)
                QUIET_MODE=true
                shift
                ;;
            --help|-h)
                show_usage
                exit 0
                ;;
            *)
                echo -e "${RED}Unknown option: $1${NC}"
                show_usage
                exit 1
                ;;
        esac
    done
    
    # Show header
    if [ "$QUIET_MODE" != "true" ]; then
        echo ""
        echo -e "${PURPLE}╔══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${PURPLE}║          🧠 Second Brain - Dependency Checker          ║${NC}"
        echo -e "${PURPLE}╚══════════════════════════════════════════════════════════╝${NC}"
        echo ""
    fi
    
    # Run checks
    if [ "$CHECK_SYSTEM" = true ]; then
        check_system_dependencies
    fi
    
    if [ "$CHECK_PYTHON" = true ]; then
        check_python_dependencies
    fi
    
    if [ "$CHECK_SYSTEM" = true ]; then
        check_file_permissions
        check_system_resources
    fi
    
    # Show summary
    show_summary
    
    # Attempt fix if requested
    if [ "$FIX_MODE" = true ]; then
        attempt_fix
    fi
    
    # Exit with appropriate code
    if [ $CRITICAL_ISSUES -gt 0 ]; then
        exit 1
    else
        exit 0
    fi
}

# Run main function
main "$@"
