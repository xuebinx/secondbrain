#!/bin/bash

# Start Second Brain Web Dashboard
# Launches the Flask web server

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Configuration
DEFAULT_HOST="127.0.0.1"
DEFAULT_PORT="5000"
WEB_APP="web_app.py"

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --host HOST     Host to bind to (default: 127.0.0.1)"
    echo "  --port PORT     Port to bind to (default: 5000)"
    echo "  --debug         Enable debug mode"
    echo "  --no-browser    Don't auto-open browser"
    echo "  --help          Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                           # Start with defaults"
    echo "  $0 --port 8080              # Use custom port"
    echo "  $0 --debug                  # Enable debug mode"
    echo "  $0 --host 0.0.0.0           # Allow external access"
}

# Function to check dependencies
check_dependencies() {
    echo -e "${BLUE}🔍 Checking dependencies...${NC}"
    
    # Check Python
    if ! command -v python3 >/dev/null 2>&1; then
        echo -e "${RED}❌ Python 3 not found${NC}"
        echo -e "${YELLOW}💡 Install Python 3.8+ from python.org${NC}"
        exit 1
    fi
    
    # Check Flask
    if ! python3 -c "import flask" >/dev/null 2>&1; then
        echo -e "${YELLOW}⚠️  Flask not installed${NC}"
        echo -e "${BLUE}Installing Flask...${NC}"
        pip3 install flask flask-cors
        echo -e "${GREEN}✅ Flask installed${NC}"
    fi
    
    # Check other dependencies
    if ! python3 -c "import sentence_transformers" >/dev/null 2>&1; then
        echo -e "${YELLOW}⚠️  sentence-transformers not installed${NC}"
        echo -e "${YELLOW}💡 Install with: pip3 install sentence-transformers${NC}"
        echo -e "${YELLOW}💡 Or run: ./Scripts/check_dependencies.sh --fix${NC}"
    fi
    
    echo -e "${GREEN}✅ Dependencies checked${NC}"
    echo ""
}

# Function to start server
start_server() {
    local host="$1"
    local port="$2"
    local debug="$3"
    local no_browser="$4"
    
    echo -e "${PURPLE}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║          🧠 Second Brain Web Dashboard 🧠                  ║${NC}"
    echo -e "${PURPLE}╚════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${GREEN}🚀 Starting web server...${NC}"
    echo ""
    echo -e "${BLUE}  URL: ${YELLOW}http://${host}:${port}${NC}"
    echo -e "${BLUE}  Debug: ${YELLOW}${debug}${NC}"
    echo ""
    echo -e "${CYAN}💡 Press Ctrl+C to stop the server${NC}"
    echo -e "${CYAN}💡 Server logs are saved to logs/second_brain.log${NC}"
    echo ""
    echo -e "${PURPLE}════════════════════════════════════════════════════════════${NC}"
    echo ""
    
    # Build command
    local cmd="python3 $WEB_APP --host $host --port $port"
    
    if [ "$debug" = "true" ]; then
        cmd="$cmd --debug"
    fi
    
    if [ "$no_browser" = "true" ]; then
        cmd="$cmd --no-browser"
    fi
    
    # Run server
    eval "$cmd"
}

# Main function
main() {
    local host="$DEFAULT_HOST"
    local port="$DEFAULT_PORT"
    local debug="false"
    local no_browser="false"
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            --host)
                host="$2"
                shift 2
                ;;
            --port)
                port="$2"
                shift 2
                ;;
            --debug)
                debug="true"
                shift
                ;;
            --no-browser)
                no_browser="true"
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
    
    # Check dependencies
    check_dependencies
    
    # Start server
    start_server "$host" "$port" "$debug" "$no_browser"
}

# Run main function
main "$@"
