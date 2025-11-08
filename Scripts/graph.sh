#!/bin/bash

# Note Graph Generator Script
# Generates graph visualizations of note connections

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
FORMAT="json"
OUTPUT=""
ROOT_DIR="."

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -f, --format FORMAT    Output format: json, dot (default: json)"
    echo "  -o, --output FILE      Output file (default: stdout)"
    echo "  -r, --root DIR         Root directory to scan (default: current)"
    echo "  --orphaned             Show only orphaned notes"
    echo "  --cycles               Find cycles in the graph"
    echo "  --stats                Show graph statistics"
    echo "  -h, --help             Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                                    # Generate JSON graph"
    echo "  $0 -f dot -o graph.dot               # Generate DOT file"
    echo "  $0 --orphaned                        # Show orphaned notes"
    echo "  $0 --cycles                          # Find cycles"
    echo "  $0 --stats                           # Show statistics"
    echo ""
    echo "DOT files can be visualized with:"
    echo "  - Graphviz: dot -Tpng graph.dot -o graph.png"
    echo "  - Online: https://dreampuf.github.io/GraphvizOnline/"
    echo "  - VS Code: Graphviz (jo) extension"
}

# Function to check dependencies
check_dependencies() {
    if ! command -v python3 >/dev/null 2>&1; then
        echo -e "${RED}Error: Python 3 is required${NC}"
        exit 1
    fi
    
    if [ ! -f "Scripts/note_graph.py" ]; then
        echo -e "${RED}Error: note_graph.py not found${NC}"
        exit 1
    fi
}

# Function to generate graph
generate_graph() {
    local format="$1"
    local output="$2"
    local root="$3"
    local extra_args="$4"
    
    echo -e "${BLUE}🔍 Scanning notes in: $root${NC}"
    
    if [ -n "$output" ]; then
        echo -e "${BLUE}📁 Output file: $output${NC}"
        python3 Scripts/note_graph.py --root "$root" --format "$format" --output "$output" $extra_args
        echo -e "${GREEN}✅ Graph generated successfully!${NC}"
    else
        python3 Scripts/note_graph.py --root "$root" --format "$format" $extra_args
    fi
}

# Function to show orphaned notes
show_orphaned() {
    local root="$1"
    
    echo -e "${YELLOW}🔍 Finding orphaned notes...${NC}"
    python3 Scripts/note_graph.py --root "$root" --orphaned
}

# Function to find cycles
find_cycles() {
    local root="$1"
    
    echo -e "${YELLOW}🔄 Finding cycles in note graph...${NC}"
    python3 Scripts/note_graph.py --root "$root" --cycles
}

# Function to show statistics
show_stats() {
    local root="$1"
    
    echo -e "${YELLOW}📊 Generating graph statistics...${NC}"
    python3 Scripts/note_graph.py --root "$root" --stats
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -f|--format)
            FORMAT="$2"
            shift 2
            ;;
        -o|--output)
            OUTPUT="$2"
            shift 2
            ;;
        -r|--root)
            ROOT_DIR="$2"
            shift 2
            ;;
        --orphaned)
            ORPHANED=true
            shift
            ;;
        --cycles)
            CYCLES=true
            shift
            ;;
        --stats)
            STATS=true
            shift
            ;;
        -h|--help)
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

# Validate format
if [[ "$FORMAT" != "json" && "$FORMAT" != "dot" ]]; then
    echo -e "${RED}Error: Invalid format. Use 'json' or 'dot'${NC}"
    exit 1
fi

# Show header
echo -e "${GREEN}🧠 Second Brain - Note Graph Generator${NC}"
echo -e "${BLUE}=====================================${NC}"

# Execute based on options
if [ "$ORPHANED" = true ]; then
    show_orphaned "$ROOT_DIR"
elif [ "$CYCLES" = true ]; then
    find_cycles "$ROOT_DIR"
elif [ "$STATS" = true ]; then
    show_stats "$ROOT_DIR"
else
    generate_graph "$FORMAT" "$OUTPUT" "$ROOT_DIR"
fi

echo -e "${GREEN}🎉 Done!${NC}"
