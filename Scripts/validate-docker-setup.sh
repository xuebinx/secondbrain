#!/bin/bash

# Docker Setup Validation Script
# Validates Docker configuration without requiring Docker to be running

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --check-files    Check if Docker files exist and are valid"
    echo "  --check-docker   Check if Docker is installed and running"
    echo "  --check-all      Check everything (default)"
    echo "  --help           Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0               # Check everything"
    echo "  $0 --check-files # Check only Docker files"
    echo "  $0 --check-docker # Check only Docker installation"
}

# Function to check Docker files
check_docker_files() {
    echo -e "${BLUE}📁 Checking Docker files...${NC}"
    
    local files_ok=true
    
    # Check required files
    local required_files=(
        "Dockerfile"
        "docker-compose.yml"
        ".dockerignore"
        "Scripts/docker-setup.sh"
        "Scripts/docker-dev.sh"
        "Scripts/docker-entrypoint.sh"
        "Scripts/docker-healthcheck.sh"
    )
    
    for file in "${required_files[@]}"; do
        if [ -f "$file" ]; then
            echo -e "${GREEN}✅ $file${NC}"
        else
            echo -e "${RED}❌ $file (missing)${NC}"
            files_ok=false
        fi
    done
    
    # Check file permissions
    echo -e "${BLUE}🔐 Checking file permissions...${NC}"
    local script_files=(
        "Scripts/docker-setup.sh"
        "Scripts/docker-dev.sh"
        "Scripts/docker-entrypoint.sh"
        "Scripts/docker-healthcheck.sh"
    )
    
    for file in "${script_files[@]}"; do
        if [ -f "$file" ]; then
            if [ -x "$file" ]; then
                echo -e "${GREEN}✅ $file (executable)${NC}"
            else
                echo -e "${YELLOW}⚠️  $file (not executable)${NC}"
                echo -e "${YELLOW}   Fix with: chmod +x $file${NC}"
            fi
        fi
    done
    
    # Validate Dockerfile syntax
    echo -e "${BLUE}🔍 Validating Dockerfile syntax...${NC}"
    if command -v docker >/dev/null 2>&1; then
        if docker build --dry-run . >/dev/null 2>&1; then
            echo -e "${GREEN}✅ Dockerfile syntax is valid${NC}"
        else
            echo -e "${YELLOW}⚠️  Dockerfile syntax check failed${NC}"
            echo -e "${YELLOW}   This might be due to Docker not running${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  Docker not available for syntax check${NC}"
    fi
    
    # Validate docker-compose.yml syntax
    echo -e "${BLUE}🔍 Validating docker-compose.yml syntax...${NC}"
    if command -v docker >/dev/null 2>&1; then
        if docker compose config >/dev/null 2>&1; then
            echo -e "${GREEN}✅ docker-compose.yml syntax is valid${NC}"
        else
            echo -e "${YELLOW}⚠️  docker-compose.yml syntax check failed${NC}"
            echo -e "${YELLOW}   This might be due to Docker not running${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  Docker not available for syntax check${NC}"
    fi
    
    if [ "$files_ok" = true ]; then
        echo -e "${GREEN}✅ All Docker files are present${NC}"
        return 0
    else
        echo -e "${RED}❌ Some Docker files are missing${NC}"
        return 1
    fi
}

# Function to check Docker installation
check_docker_installation() {
    echo -e "${BLUE}🐳 Checking Docker installation...${NC}"
    
    local docker_ok=true
    
    # Check Docker command
    if command -v docker >/dev/null 2>&1; then
        local docker_version=$(docker --version 2>/dev/null || echo "unknown")
        echo -e "${GREEN}✅ Docker installed: $docker_version${NC}"
    else
        echo -e "${RED}❌ Docker not installed${NC}"
        echo -e "${YELLOW}   Install from: https://www.docker.com/get-started${NC}"
        docker_ok=false
    fi
    
    # Check Docker Compose
    if docker compose version >/dev/null 2>&1; then
        local compose_version=$(docker compose version 2>/dev/null | head -1 || echo "unknown")
        echo -e "${GREEN}✅ Docker Compose available: $compose_version${NC}"
    elif command -v docker-compose >/dev/null 2>&1; then
        local compose_version=$(docker-compose --version 2>/dev/null || echo "unknown")
        echo -e "${GREEN}✅ Docker Compose installed: $compose_version${NC}"
    else
        echo -e "${RED}❌ Docker Compose not available${NC}"
        echo -e "${YELLOW}   Modern Docker includes 'docker compose'${NC}"
        echo -e "${YELLOW}   Legacy: install docker-compose separately${NC}"
        docker_ok=false
    fi
    
    # Check Docker daemon
    echo -e "${BLUE}🔍 Checking Docker daemon...${NC}"
    if docker info >/dev/null 2>&1; then
        echo -e "${GREEN}✅ Docker daemon is running${NC}"
        
        # Check available resources
        local memory=$(docker system info --format '{{.MemTotal}}' 2>/dev/null || echo "unknown")
        local cpus=$(docker system info --format '{{.NCPU}}' 2>/dev/null || echo "unknown")
        echo -e "${BLUE}   Memory: $memory${NC}"
        echo -e "${BLUE}   CPUs: $cpus${NC}"
    else
        echo -e "${YELLOW}⚠️  Docker daemon is not running${NC}"
        echo -e "${YELLOW}   Start Docker Desktop or Docker service${NC}"
        echo -e "${YELLOW}   macOS/Windows: Start Docker Desktop app${NC}"
        echo -e "${YELLOW}   Linux: sudo systemctl start docker${NC}"
    fi
    
    if [ "$docker_ok" = true ]; then
        echo -e "${GREEN}✅ Docker installation is complete${NC}"
        return 0
    else
        echo -e "${RED}❌ Docker installation has issues${NC}"
        return 1
    fi
}

# Function to check system requirements
check_system_requirements() {
    echo -e "${BLUE}💻 Checking system requirements...${NC}"
    
    # Check available memory
    if command -v free >/dev/null 2>&1; then
        local total_mem=$(free -m | awk 'NR==2{printf "%.0f", $2}')
        if [ "$total_mem" -ge 4096 ]; then
            echo -e "${GREEN}✅ Memory: ${total_mem}MB (sufficient)${NC}"
        else
            echo -e "${YELLOW}⚠️  Memory: ${total_mem}MB (recommend 4GB+)${NC}"
        fi
    elif command -v vm_stat >/dev/null 2>&1; then
        # macOS
        local total_mem=$(sysctl -n hw.memsize | awk '{print int($1/1024/1024)}')
        if [ "$total_mem" -ge 4096 ]; then
            echo -e "${GREEN}✅ Memory: ${total_mem}MB (sufficient)${NC}"
        else
            echo -e "${YELLOW}⚠️  Memory: ${total_mem}MB (recommend 4GB+)${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  Could not determine available memory${NC}"
    fi
    
    # Check available disk space
    local available_space=$(df -h . | awk 'NR==2 {print $4}' | sed 's/[^0-9.]//g')
    if [ -n "$available_space" ] && [ "$(echo "$available_space > 2" | bc -l 2>/dev/null || echo 0)" = "1" ]; then
        echo -e "${GREEN}✅ Disk space: $(df -h . | awk 'NR==2 {print $4}') available${NC}"
    else
        echo -e "${YELLOW}⚠️  Disk space: $(df -h . | awk 'NR==2 {print $4}') (recommend 2GB+)${NC}"
    fi
}

# Function to show next steps
show_next_steps() {
    echo -e "${PURPLE}🎯 Next Steps:${NC}"
    echo ""
    
    if docker info >/dev/null 2>&1; then
        echo -e "${GREEN}✅ Docker is ready! You can now:${NC}"
        echo -e "${YELLOW}  • Build images: ./Scripts/docker-setup.sh build${NC}"
        echo -e "${YELLOW}  • Complete setup: ./Scripts/docker-setup.sh setup${NC}"
        echo -e "${YELLOW}  • Start development: ./Scripts/docker-dev.sh start${NC}"
    else
        echo -e "${YELLOW}⚠️  Start Docker first:${NC}"
        echo -e "${YELLOW}  • macOS/Windows: Start Docker Desktop${NC}"
        echo -e "${YELLOW}  • Linux: sudo systemctl start docker${NC}"
        echo ""
        echo -e "${YELLOW}Then run: ./Scripts/docker-setup.sh setup${NC}"
    fi
}

# Main function
main() {
    local check_files=false
    local check_docker=false
    local check_all=true
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            --check-files)
                check_files=true
                check_all=false
                shift
                ;;
            --check-docker)
                check_docker=true
                check_all=false
                shift
                ;;
            --check-all)
                check_all=true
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
    
    echo -e "${PURPLE}🔍 Docker Setup Validation${NC}"
    echo ""
    
    local overall_status=0
    
    if [ "$check_all" = true ] || [ "$check_files" = true ]; then
        if ! check_docker_files; then
            overall_status=1
        fi
        echo ""
    fi
    
    if [ "$check_all" = true ] || [ "$check_docker" = true ]; then
        if ! check_docker_installation; then
            overall_status=1
        fi
        echo ""
    fi
    
    if [ "$check_all" = true ]; then
        check_system_requirements
        echo ""
    fi
    
    show_next_steps
    
    if [ $overall_status -eq 0 ]; then
        echo -e "${GREEN}🎉 Docker setup validation completed successfully!${NC}"
    else
        echo -e "${YELLOW}⚠️  Docker setup validation completed with warnings${NC}"
    fi
    
    exit $overall_status
}

# Run main function
main "$@"
