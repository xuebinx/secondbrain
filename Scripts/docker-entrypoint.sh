#!/bin/bash

# Docker Entrypoint Script for Second Brain
# Handles initialization and startup tasks

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Function to initialize Second Brain
initialize_second_brain() {
    echo -e "${PURPLE}🧠 Initializing Second Brain...${NC}"
    
    # Create necessary directories
    mkdir -p Areas Projects Resources Knowledge Templates Config
    
    # Set up initial configuration if not exists
    if [ ! -f "Config/config.yaml" ]; then
        echo -e "${BLUE}📝 Creating initial configuration...${NC}"
        cat > Config/config.yaml << EOF
# Second Brain Configuration
name: "My Second Brain"
version: "1.0"
created: "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

# Search settings
search:
  max_results: 50
  semantic_enabled: true
  cache_enabled: true

# AI settings
ai:
  enabled: true
  model: "all-MiniLM-L6-v2"
  device: "auto"

# Editor settings
editor:
  default: "nano"
  auto_open: true
EOF
    fi
    
    # Initialize semantic search if not already done
    if [ ! -f "Config/embeddings_cache.pkl" ]; then
        echo -e "${BLUE}🧠 Initializing semantic search...${NC}"
        python3 Scripts/semantic_search.py --build
    fi
    
    echo -e "${GREEN}✅ Second Brain initialized${NC}"
}

# Function to check system health
check_health() {
    echo -e "${BLUE}🔍 Checking system health...${NC}"
    
    # Check Python
    if ! python3 --version >/dev/null 2>&1; then
        echo -e "${RED}❌ Python 3 not available${NC}"
        return 1
    fi
    
    # Check required packages
    if ! python3 -c "import sentence_transformers" >/dev/null 2>&1; then
        echo -e "${RED}❌ sentence-transformers not installed${NC}"
        return 1
    fi
    
    # Check file permissions
    if [ ! -w "." ]; then
        echo -e "${RED}❌ No write permission to current directory${NC}"
        return 1
    fi
    
    echo -e "${GREEN}✅ System health check passed${NC}"
    return 0
}

# Function to show welcome message
show_welcome() {
    echo -e "${PURPLE}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                    🧠 Second Brain 🧠                       ║"
    echo "║              Personal Knowledge Management                   ║"
    echo "║                     Docker Container                        ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo -e "${BLUE}📋 Available commands:${NC}"
    echo -e "${YELLOW}  • ./Scripts/search.sh -s \"your query\"     # Semantic search${NC}"
    echo -e "${YELLOW}  • ./Scripts/create_note.sh \"Title\" \"Area\" # Create note${NC}"
    echo -e "${YELLOW}  • ./Scripts/daily_note.sh                   # Daily note${NC}"
    echo -e "${YELLOW}  • ./Scripts/rebuild_index.sh                # Rebuild index${NC}"
    echo -e "${YELLOW}  • ./Scripts/check_compatibility.sh          # Check system${NC}"
    echo ""
    echo -e "${BLUE}📊 System Status:${NC}"
    python3 Scripts/semantic_search.py --stats 2>/dev/null || echo "Semantic search not ready"
    echo ""
}

# Function to handle signals
cleanup() {
    echo -e "${YELLOW}🛑 Shutting down Second Brain...${NC}"
    exit 0
}

# Set up signal handlers
trap cleanup SIGTERM SIGINT

# Main execution
main() {
    # Check system health
    if ! check_health; then
        echo -e "${RED}❌ Health check failed. Exiting.${NC}"
        exit 1
    fi
    
    # Initialize if needed
    initialize_second_brain
    
    # Show welcome message
    show_welcome
    
    # If command is provided, execute it
    if [ $# -gt 0 ]; then
        echo -e "${BLUE}🚀 Executing: $*${NC}"
        exec "$@"
    else
        # Keep container running
        echo -e "${GREEN}✅ Second Brain is ready!${NC}"
        echo -e "${YELLOW}💡 Use 'docker exec -it <container> bash' to access the shell${NC}"
        
        # Keep the container alive
        while true; do
            sleep 3600
        done
    fi
}

# Run main function
main "$@"
