#!/bin/bash

# Create Deployment Package Script
# Creates a deployment-ready archive excluding data files

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Creates a deployment package of the Second Brain application (without data)"
    echo ""
    echo "Options:"
    echo "  -o, --output FILE    Output filename (default: second-brain-app.tar.gz)"
    echo "  -d, --dir DIR        Output directory (default: current directory)"
    echo "  --include-data       Include data directories (Areas, Projects, etc.)"
    echo "  --include-cache      Include search cache and indexes"
    echo "  -h, --help          Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                                    # Create standard package"
    echo "  $0 -o backup.tar.gz                  # Custom filename"
    echo "  $0 --include-data                    # Include all data"
    echo "  $0 -d ~/Desktop --include-cache      # Save to Desktop with cache"
}

# Default values
OUTPUT_FILE="second-brain-app.tar.gz"
OUTPUT_DIR="."
INCLUDE_DATA=false
INCLUDE_CACHE=false

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -o|--output)
            OUTPUT_FILE="$2"
            shift 2
            ;;
        -d|--dir)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        --include-data)
            INCLUDE_DATA=true
            shift
            ;;
        --include-cache)
            INCLUDE_CACHE=true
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

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Change to project root
cd "$PROJECT_ROOT"

echo -e "${BLUE}📦 Creating Deployment Package${NC}"
echo -e "${BLUE}════════════════════════════════${NC}"
echo ""
echo -e "Project root: ${YELLOW}$PROJECT_ROOT${NC}"
echo -e "Output file: ${YELLOW}$OUTPUT_DIR/$OUTPUT_FILE${NC}"
echo -e "Include data: ${YELLOW}$INCLUDE_DATA${NC}"
echo -e "Include cache: ${YELLOW}$INCLUDE_CACHE${NC}"
echo ""

# Build exclude list
EXCLUDE_ARGS=(
    "--exclude='__pycache__'"
    "--exclude='*.pyc'"
    "--exclude='*.pyo'"
    "--exclude='.git'"
    "--exclude='htmlcov'"
    "--exclude='coverage.xml'"
    "--exclude='.pytest_cache'"
    "--exclude='.DS_Store'"
    "--exclude='*.swp'"
    "--exclude='*.swo'"
    "--exclude='.vscode'"
    "--exclude='.idea'"
)

# Exclude data directories if not including
if [ "$INCLUDE_DATA" = false ]; then
    EXCLUDE_ARGS+=(
        "--exclude='Areas'"
        "--exclude='Projects'"
        "--exclude='Resources'"
        "--exclude='Knowledge'"
        "--exclude='Archive'"
    )
fi

# Exclude cache and indexes if not including
if [ "$INCLUDE_CACHE" = false ]; then
    EXCLUDE_ARGS+=(
        "--exclude='Config/embeddings_cache.pkl'"
        "--exclude='Config/embeddings_metadata.json'"
        "--exclude='Config/search_index.json'"
        "--exclude='Config/search_history.txt'"
        "--exclude='logs'"
    )
fi

# Show what will be included
echo -e "${BLUE}📋 Package Contents:${NC}"
echo ""

# Check for key directories
if [ -d "Scripts" ]; then
    echo -e "  ✅ Scripts/ ($(find Scripts -type f | wc -l | tr -d ' ') files)"
fi

if [ -d "web" ]; then
    echo -e "  ✅ web/ ($(find web -type f | wc -l | tr -d ' ') files)"
fi

if [ -d "Templates" ]; then
    echo -e "  ✅ Templates/ ($(find Templates -type f | wc -l | tr -d ' ') files)"
fi

if [ -d "Config" ]; then
    echo -e "  ✅ Config/ ($(find Config -type f -not -name '*.pkl' -not -name '*.json' | wc -l | tr -d ' ') files)"
fi

if [ -f "web_app.py" ]; then
    echo -e "  ✅ web_app.py"
fi

if [ -f "requirements.txt" ]; then
    echo -e "  ✅ requirements.txt"
fi

if [ -f "Dockerfile" ]; then
    echo -e "  ✅ Dockerfile"
fi

if [ -f "docker-compose.yml" ]; then
    echo -e "  ✅ docker-compose.yml"
fi

# Documentation files
DOC_COUNT=$(find . -maxdepth 1 -name "*.md" -type f | wc -l | tr -d ' ')
if [ "$DOC_COUNT" -gt 0 ]; then
    echo -e "  ✅ Documentation ($DOC_COUNT files)"
fi

echo ""

# Calculate approximate size
echo -e "${BLUE}📊 Calculating package size...${NC}"
if [ "$INCLUDE_DATA" = true ]; then
    ESTIMATED_SIZE=$(du -sh . | cut -f1)
else
    ESTIMATED_SIZE=$(du -sh Scripts web Templates Config 2>/dev/null | awk '{s+=$1} END {print s}' || echo "N/A")
fi
echo -e "Estimated size: ${YELLOW}$ESTIMATED_SIZE${NC}"
echo ""

# Confirmation
read -p "Create deployment package? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Package creation cancelled.${NC}"
    exit 0
fi

# Create temporary directory for staging
TEMP_DIR=$(mktemp -d)
echo -e "${BLUE}📦 Staging files...${NC}"

# Copy files to temp directory
mkdir -p "$TEMP_DIR/Second Brain"

# Copy with exclusions
eval "tar ${EXCLUDE_ARGS[*]} --exclude='create_deployment_package.sh' -cf - . | tar -x -C '$TEMP_DIR/Second Brain'"

# Create archive
echo -e "${BLUE}🗜️  Creating archive...${NC}"
cd "$TEMP_DIR"
tar -czf "$OUTPUT_DIR/$OUTPUT_FILE" "Second Brain"

# Cleanup
rm -rf "$TEMP_DIR"

# Calculate final size
FINAL_SIZE=$(du -h "$OUTPUT_DIR/$OUTPUT_FILE" | cut -f1)

echo ""
echo -e "${GREEN}✅ Package created successfully!${NC}"
echo ""
echo -e "  File: ${YELLOW}$OUTPUT_DIR/$OUTPUT_FILE${NC}"
echo -e "  Size: ${YELLOW}$FINAL_SIZE${NC}"
echo ""

# Show next steps
echo -e "${BLUE}📋 Next Steps:${NC}"
echo ""
echo "1. Transfer the package to your new computer:"
echo -e "   ${YELLOW}scp '$OUTPUT_DIR/$OUTPUT_FILE' new-computer:/tmp/${NC}"
echo ""
echo "2. On the new computer, extract:"
echo -e "   ${YELLOW}tar -xzf $OUTPUT_FILE${NC}"
echo ""
echo "3. Install dependencies:"
echo -e "   ${YELLOW}cd Second\\ Brain && pip3 install -r requirements.txt${NC}"
echo ""
echo "4. Run setup:"
echo -e "   ${YELLOW}./Scripts/setup.sh${NC}"
echo ""
echo "5. (Optional) Sync your data separately via cloud storage"
echo ""
echo -e "See ${BLUE}DEPLOYMENT_GUIDE.md${NC} for detailed instructions."

