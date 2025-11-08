#!/bin/bash

# Docker Setup Script for Second Brain
# Sets up and manages Docker containers for the Second Brain system

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Configuration
COMPOSE_FILE="$COMPOSE_CMD.yml"
IMAGE_NAME="second-brain"
CONTAINER_NAME="second-brain"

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
    echo "Commands:"
    echo "  build           Build Docker images"
    echo "  start           Start Second Brain container"
    echo "  stop            Stop Second Brain container"
    echo "  restart         Restart Second Brain container"
    echo "  shell           Open shell in running container"
    echo "  logs            Show container logs"
    echo "  dev             Start development environment"
    echo "  test            Run tests in container"
    echo "  clean           Clean up containers and images"
    echo "  status          Show container status"
    echo "  setup           Complete setup (build + start)"
    echo "  help            Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 setup        # Complete setup"
    echo "  $0 dev          # Start development environment"
    echo "  $0 shell        # Open shell in container"
    echo "  $0 test         # Run tests"
}

# Function to check if Docker is installed
check_docker() {
    if ! command -v docker >/dev/null 2>&1; then
        echo -e "${RED}❌ Docker is not installed${NC}"
        echo -e "${YELLOW}Please install Docker:${NC}"
        echo -e "${YELLOW}  macOS: brew install docker${NC}"
        echo -e "${YELLOW}  Ubuntu: sudo apt install docker.io${NC}"
        echo -e "${YELLOW}  Or download from: https://www.docker.com/get-started${NC}"
        exit 1
    fi

    # Check for Docker Compose (modern versions use 'docker compose')
    if ! docker compose version >/dev/null 2>&1 && ! command -v $COMPOSE_CMD >/dev/null 2>&1; then
        echo -e "${RED}❌ Docker Compose is not available${NC}"
        echo -e "${YELLOW}Please install Docker Compose or use Docker Desktop${NC}"
        echo -e "${YELLOW}  Modern Docker: docker compose (included)${NC}"
        echo -e "${YELLOW}  Legacy: $COMPOSE_CMD (separate install)${NC}"
        exit 1
    fi

    echo -e "${GREEN}✅ Docker and Docker Compose are available${NC}"
}

# Function to build images
build_images() {
    echo -e "${BLUE}🔨 Building Docker images...${NC}"
    
    # Build production image
    $COMPOSE_CMD build second-brain
    
    # Build development image
    $COMPOSE_CMD build second-brain-dev
    
    echo -e "${GREEN}✅ Images built successfully${NC}"
}

# Function to start container
start_container() {
    echo -e "${BLUE}🚀 Starting Second Brain container...${NC}"
    
    # Start the container
    $COMPOSE_CMD up -d second-brain
    
    # Wait for container to be ready
    echo -e "${YELLOW}⏳ Waiting for container to be ready...${NC}"
    sleep 5
    
    # Check if container is running
    if $COMPOSE_CMD ps | grep -q "second-brain.*Up"; then
        echo -e "${GREEN}✅ Container started successfully${NC}"
        echo -e "${BLUE}📋 Container status:${NC}"
        $COMPOSE_CMD ps
    else
        echo -e "${RED}❌ Failed to start container${NC}"
        echo -e "${YELLOW}Check logs with: $0 logs${NC}"
        exit 1
    fi
}

# Function to stop container
stop_container() {
    echo -e "${BLUE}🛑 Stopping Second Brain container...${NC}"
    $COMPOSE_CMD down
    echo -e "${GREEN}✅ Container stopped${NC}"
}

# Function to restart container
restart_container() {
    echo -e "${BLUE}🔄 Restarting Second Brain container...${NC}"
    $COMPOSE_CMD restart second-brain
    echo -e "${GREEN}✅ Container restarted${NC}"
}

# Function to open shell in container
open_shell() {
    echo -e "${BLUE}🐚 Opening shell in container...${NC}"
    
    if $COMPOSE_CMD ps | grep -q "second-brain.*Up"; then
        $COMPOSE_CMD exec second-brain bash
    else
        echo -e "${RED}❌ Container is not running${NC}"
        echo -e "${YELLOW}Start it with: $0 start${NC}"
        exit 1
    fi
}

# Function to show logs
show_logs() {
    echo -e "${BLUE}📋 Showing container logs...${NC}"
    $COMPOSE_CMD logs -f second-brain
}

# Function to start development environment
start_dev() {
    echo -e "${BLUE}🛠️  Starting development environment...${NC}"
    
    # Start development container
    $COMPOSE_CMD --profile dev up -d second-brain-dev
    
    echo -e "${GREEN}✅ Development environment started${NC}"
    echo -e "${BLUE}📋 Available services:${NC}"
    $COMPOSE_CMD --profile dev ps
}

# Function to run tests
run_tests() {
    echo -e "${BLUE}🧪 Running tests in container...${NC}"
    
    # Run tests
    $COMPOSE_CMD --profile test run --rm second-brain-test
    
    echo -e "${GREEN}✅ Tests completed${NC}"
}

# Function to clean up
clean_up() {
    echo -e "${BLUE}🧹 Cleaning up Docker resources...${NC}"
    
    # Stop and remove containers
    $COMPOSE_CMD down --volumes --remove-orphans
    
    # Remove images
    $COMPOSE_CMD down --rmi all
    
    # Clean up unused resources
    docker system prune -f
    
    echo -e "${GREEN}✅ Cleanup completed${NC}"
}

# Function to show status
show_status() {
    echo -e "${BLUE}📊 Container Status:${NC}"
    echo ""
    
    if $COMPOSE_CMD ps | grep -q "second-brain"; then
        $COMPOSE_CMD ps
        echo ""
        echo -e "${BLUE}📋 Container Details:${NC}"
        $COMPOSE_CMD exec second-brain python3 Scripts/semantic_search.py --stats 2>/dev/null || echo "Semantic search not ready"
    else
        echo -e "${YELLOW}⚠️  No containers running${NC}"
        echo -e "${YELLOW}Start with: $0 start${NC}"
    fi
}

# Function to complete setup
complete_setup() {
    echo -e "${PURPLE}🎯 Complete Second Brain Docker Setup${NC}"
    echo ""
    
    # Check Docker
    check_docker
    
    # Build images
    build_images
    
    # Start container
    start_container
    
    # Initialize semantic search
    echo -e "${BLUE}🧠 Initializing semantic search...${NC}"
    $COMPOSE_CMD exec second-brain bash Scripts/rebuild_index.sh
    
    echo ""
    echo -e "${GREEN}🎉 Setup completed successfully!${NC}"
    echo ""
    echo -e "${BLUE}💡 Next steps:${NC}"
    echo -e "${YELLOW}  • Open shell: $0 shell${NC}"
    echo -e "${YELLOW}  • View status: $0 status${NC}"
    echo -e "${YELLOW}  • Run tests: $0 test${NC}"
    echo -e "${YELLOW}  • View logs: $0 logs${NC}"
}

# Main function
main() {
    case "${1:-help}" in
        "build")
            check_docker
            build_images
            ;;
        "start")
            check_docker
            start_container
            ;;
        "stop")
            check_docker
            stop_container
            ;;
        "restart")
            check_docker
            restart_container
            ;;
        "shell")
            check_docker
            open_shell
            ;;
        "logs")
            check_docker
            show_logs
            ;;
        "dev")
            check_docker
            start_dev
            ;;
        "test")
            check_docker
            run_tests
            ;;
        "clean")
            check_docker
            clean_up
            ;;
        "status")
            check_docker
            show_status
            ;;
        "setup")
            complete_setup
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
