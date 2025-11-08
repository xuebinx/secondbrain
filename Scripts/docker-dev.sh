#!/bin/bash

# Docker Development Script for Second Brain
# Provides development-specific Docker commands and utilities

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Function to get Docker Compose command
get_compose_cmd() {
    if docker compose version >/dev/null 2>&1; then
        echo "docker compose"
    elif command -v $COMPOSE_CMD >/dev/null 2>&1; then
        echo "$COMPOSE_CMD"
    else
        echo ""
    fi
}

# Set compose command
COMPOSE_CMD=$(get_compose_cmd)

# Function to show usage
show_usage() {
    echo "Usage: $0 [COMMAND]"
    echo ""
    echo "Development Commands:"
    echo "  shell           Open development shell"
    echo "  test            Run all tests"
    echo "  test-unit       Run unit tests only"
    echo "  test-integration Run integration tests"
    echo "  lint            Run code linting"
    echo "  format          Format code with black"
    echo "  coverage        Generate coverage report"
    echo "  rebuild         Rebuild development image"
    echo "  logs            Show development logs"
    echo "  clean           Clean development containers"
    echo "  help            Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 shell        # Open development shell"
    echo "  $0 test         # Run all tests"
    echo "  $0 lint         # Check code quality"
}

# Function to open development shell
open_dev_shell() {
    echo -e "${BLUE}🛠️  Opening development shell...${NC}"
    
    if $COMPOSE_CMD --profile dev ps | grep -q "second-brain-dev.*Up"; then
        $COMPOSE_CMD --profile dev exec second-brain-dev bash
    else
        echo -e "${YELLOW}⚠️  Development container not running. Starting it...${NC}"
        $COMPOSE_CMD --profile dev up -d second-brain-dev
        sleep 3
        $COMPOSE_CMD --profile dev exec second-brain-dev bash
    fi
}

# Function to run tests
run_tests() {
    echo -e "${BLUE}🧪 Running all tests...${NC}"
    
    $COMPOSE_CMD --profile dev exec second-brain-dev bash -c "
        echo 'Running unit tests...' &&
        python3 -m pytest tests/ -m 'unit and not slow' -v &&
        echo 'Running integration tests...' &&
        python3 -m pytest tests/ -m integration -v
    "
    
    echo -e "${GREEN}✅ All tests completed${NC}"
}

# Function to run unit tests only
run_unit_tests() {
    echo -e "${BLUE}🧪 Running unit tests...${NC}"
    
    $COMPOSE_CMD --profile dev exec second-brain-dev bash -c "
        python3 -m pytest tests/ -m 'unit and not slow' -v
    "
    
    echo -e "${GREEN}✅ Unit tests completed${NC}"
}

# Function to run integration tests
run_integration_tests() {
    echo -e "${BLUE}🧪 Running integration tests...${NC}"
    
    $COMPOSE_CMD --profile dev exec second-brain-dev bash -c "
        python3 -m pytest tests/ -m integration -v
    "
    
    echo -e "${GREEN}✅ Integration tests completed${NC}"
}

# Function to run linting
run_linting() {
    echo -e "${BLUE}🔍 Running code linting...${NC}"
    
    $COMPOSE_CMD --profile dev exec second-brain-dev bash -c "
        echo 'Running flake8...' &&
        flake8 Scripts/ tests/ --max-line-length=100 --ignore=E203,W503 &&
        echo 'Running black check...' &&
        black --check Scripts/ tests/ &&
        echo 'Linting completed successfully!'
    "
    
    echo -e "${GREEN}✅ Linting completed${NC}"
}

# Function to format code
format_code() {
    echo -e "${BLUE}🎨 Formatting code...${NC}"
    
    $COMPOSE_CMD --profile dev exec second-brain-dev bash -c "
        black Scripts/ tests/ --line-length=100
    "
    
    echo -e "${GREEN}✅ Code formatted${NC}"
}

# Function to generate coverage report
generate_coverage() {
    echo -e "${BLUE}📊 Generating coverage report...${NC}"
    
    $COMPOSE_CMD --profile dev exec second-brain-dev bash -c "
        python3 -m pytest tests/ -m 'unit and not slow' --cov=Scripts --cov-report=html --cov-report=term-missing
    "
    
    echo -e "${GREEN}✅ Coverage report generated${NC}"
    echo -e "${YELLOW}📋 View report: open htmlcov/index.html${NC}"
}

# Function to rebuild development image
rebuild_dev_image() {
    echo -e "${BLUE}🔨 Rebuilding development image...${NC}"
    
    $COMPOSE_CMD --profile dev build --no-cache second-brain-dev
    
    echo -e "${GREEN}✅ Development image rebuilt${NC}"
}

# Function to show development logs
show_dev_logs() {
    echo -e "${BLUE}📋 Showing development logs...${NC}"
    $COMPOSE_CMD --profile dev logs -f second-brain-dev
}

# Function to clean development containers
clean_dev_containers() {
    echo -e "${BLUE}🧹 Cleaning development containers...${NC}"
    
    $COMPOSE_CMD --profile dev down --volumes --remove-orphans
    
    echo -e "${GREEN}✅ Development containers cleaned${NC}"
}

# Function to start development environment
start_dev_environment() {
    echo -e "${BLUE}🚀 Starting development environment...${NC}"
    
    # Build and start development container
    $COMPOSE_CMD --profile dev up -d --build second-brain-dev
    
    # Wait for container to be ready
    echo -e "${YELLOW}⏳ Waiting for container to be ready...${NC}"
    sleep 5
    
    # Check if container is running
    if $COMPOSE_CMD --profile dev ps | grep -q "second-brain-dev.*Up"; then
        echo -e "${GREEN}✅ Development environment started${NC}"
        echo -e "${BLUE}📋 Available services:${NC}"
        $COMPOSE_CMD --profile dev ps
        echo ""
        echo -e "${BLUE}💡 Next steps:${NC}"
        echo -e "${YELLOW}  • Open shell: $0 shell${NC}"
        echo -e "${YELLOW}  • Run tests: $0 test${NC}"
        echo -e "${YELLOW}  • View logs: $0 logs${NC}"
    else
        echo -e "${RED}❌ Failed to start development environment${NC}"
        echo -e "${YELLOW}Check logs with: $0 logs${NC}"
        exit 1
    fi
}

# Main function
main() {
    case "${1:-help}" in
        "shell")
            open_dev_shell
            ;;
        "test")
            run_tests
            ;;
        "test-unit")
            run_unit_tests
            ;;
        "test-integration")
            run_integration_tests
            ;;
        "lint")
            run_linting
            ;;
        "format")
            format_code
            ;;
        "coverage")
            generate_coverage
            ;;
        "rebuild")
            rebuild_dev_image
            ;;
        "logs")
            show_dev_logs
            ;;
        "clean")
            clean_dev_containers
            ;;
        "start")
            start_dev_environment
            ;;
        "help"|"-h"|"--help")
            show_usage
            ;;
        *)
            echo -e "${RED}Unknown command: $1${NC}"
            show_usage
            exit 1
            ;;
    esac
}

# Run main function
main "$@"
