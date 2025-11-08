#!/bin/bash

# Rebuild Search Index Script
# Rebuilds both the JSON search index and semantic embeddings

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Configuration
SEMANTIC_SEARCH_SCRIPT="Scripts/semantic_search.py"
SEARCH_INDEX_FILE="Config/search_index.json"
EMBEDDINGS_CACHE_FILE="Config/embeddings_cache.pkl"

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -s, --semantic-only    Rebuild only semantic embeddings"
    echo "  -j, --json-only        Rebuild only JSON search index"
    echo "  -f, --force            Force rebuild (ignore cache)"
    echo "  --stats                Show index statistics"
    echo "  -h, --help             Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                     # Rebuild both indexes"
    echo "  $0 -s                  # Rebuild semantic embeddings only"
    echo "  $0 -f                  # Force complete rebuild"
    echo "  $0 --stats             # Show statistics"
}

# Function to rebuild JSON search index
rebuild_json_index() {
    echo -e "${BLUE}🔍 Rebuilding JSON search index...${NC}"
    
    # Create config directory if it doesn't exist
    mkdir -p "$(dirname "$SEARCH_INDEX_FILE")"
    
    # Initialize index
    cat > "$SEARCH_INDEX_FILE" << EOF
{
  "indexed_at": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "files": []
}
EOF
    
    local file_count=0
    local search_dirs=("Areas" "Projects" "Resources" "Knowledge" "Templates")
    
    # Check if jq is available
    if ! command -v jq >/dev/null 2>&1; then
        echo -e "${YELLOW}⚠️  Warning: jq not installed. JSON index will be basic.${NC}"
        
        # Try to detect package manager and provide appropriate install command
        if [ -f "Scripts/detect_package_manager.sh" ]; then
            local install_cmd=$(Scripts/detect_package_manager.sh | grep "Install jq" | cut -d: -f2- | xargs)
            echo -e "${YELLOW}Install jq: $install_cmd${NC}"
        else
            echo -e "${YELLOW}Install jq for your system:${NC}"
            echo -e "${YELLOW}  macOS: brew install jq${NC}"
            echo -e "${YELLOW}  Ubuntu/Debian: sudo apt install jq${NC}"
            echo -e "${YELLOW}  CentOS/RHEL: sudo yum install jq${NC}"
            echo -e "${YELLOW}  Fedora: sudo dnf install jq${NC}"
        fi
        return
    fi
    
    # Index all markdown files
    for dir in "${search_dirs[@]}"; do
        if [ -d "$dir" ]; then
            while IFS= read -r -d '' file; do
                if [[ "$file" == *.md ]]; then
                    local relative_path="${file#./}"
                    local filename=$(basename "$file")
                    local dirname=$(dirname "$file")
                    local content=$(cat "$file" 2>/dev/null || echo "")
                    local tags=$(echo "$content" | grep -o '#[^[:space:]]*' | tr '\n' ' ')
                    local word_count=$(echo "$content" | wc -w | tr -d ' ')
                    
                    # Add to index
                    jq --arg path "$relative_path" \
                       --arg filename "$filename" \
                       --arg dirname "$dirname" \
                       --arg content "$content" \
                       --arg tags "$tags" \
                       --arg word_count "$word_count" \
                       '.files += [{"path": $path, "filename": $filename, "dirname": $dirname, "content": $content, "tags": $tags, "word_count": $word_count}]' \
                       "$SEARCH_INDEX_FILE" > "${SEARCH_INDEX_FILE}.tmp" && mv "${SEARCH_INDEX_FILE}.tmp" "$SEARCH_INDEX_FILE"
                    
                    ((file_count++))
                    
                    if [ $((file_count % 10)) -eq 0 ]; then
                        echo -e "   ⚡ Indexed $file_count files..."
                    fi
                fi
            done < <(find "$dir" -type f -name "*.md" -print0 2>/dev/null)
        fi
    done
    
    echo -e "${GREEN}✅ JSON index rebuilt with $file_count files${NC}"
}

# Function to rebuild semantic embeddings
rebuild_semantic_embeddings() {
    local force_flag="$1"
    
    echo -e "${PURPLE}🧠 Rebuilding semantic embeddings...${NC}"
    
    # Check if Python is available
    if ! command -v python3 >/dev/null 2>&1; then
        echo -e "${RED}❌ Error: Python 3 not found${NC}"
        echo -e "${YELLOW}Install Python 3 to use semantic search${NC}"
        return 1
    fi
    
    # Check if semantic search script exists
    if [ ! -f "$SEMANTIC_SEARCH_SCRIPT" ]; then
        echo -e "${RED}❌ Error: $SEMANTIC_SEARCH_SCRIPT not found${NC}"
        return 1
    fi
    
    # Build embeddings
    if [ "$force_flag" = "true" ]; then
        python3 "$SEMANTIC_SEARCH_SCRIPT" --build --force
    else
        python3 "$SEMANTIC_SEARCH_SCRIPT" --build
    fi
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Semantic embeddings rebuilt successfully${NC}"
    else
        echo -e "${RED}❌ Failed to rebuild semantic embeddings${NC}"
        echo -e "${YELLOW}💡 Tip: Install dependencies with: pip install -r requirements.txt${NC}"
        return 1
    fi
}

# Function to show statistics
show_statistics() {
    echo -e "${PURPLE}📊 Search Index Statistics${NC}"
    echo ""
    
    # JSON Index stats
    if [ -f "$SEARCH_INDEX_FILE" ]; then
        if command -v jq >/dev/null 2>&1; then
            local json_count=$(jq '.files | length' "$SEARCH_INDEX_FILE" 2>/dev/null || echo "0")
            local indexed_at=$(jq -r '.indexed_at' "$SEARCH_INDEX_FILE" 2>/dev/null || echo "Unknown")
            echo -e "${BLUE}JSON Search Index:${NC}"
            echo -e "   Files indexed: $json_count"
            echo -e "   Last updated: $indexed_at"
            echo ""
        else
            echo -e "${YELLOW}⚠️  jq not installed - cannot read JSON index stats${NC}"
            echo ""
        fi
    else
        echo -e "${YELLOW}⚠️  JSON index not found${NC}"
        echo ""
    fi
    
    # Semantic embeddings stats
    if command -v python3 >/dev/null 2>&1 && [ -f "$SEMANTIC_SEARCH_SCRIPT" ]; then
        python3 "$SEMANTIC_SEARCH_SCRIPT" --stats
    elif [ -f "$EMBEDDINGS_CACHE_FILE" ]; then
        local size=$(du -h "$EMBEDDINGS_CACHE_FILE" | cut -f1)
        echo -e "${BLUE}Semantic Embeddings:${NC}"
        echo -e "   Cache file size: $size"
        # Cross-platform date formatting
        if [ -f "$EMBEDDINGS_CACHE_FILE" ]; then
            if command -v stat >/dev/null 2>&1; then
                # Try different stat formats for different systems
                if stat -f "%Sm" -t "%Y-%m-%d %H:%M:%S" "$EMBEDDINGS_CACHE_FILE" >/dev/null 2>&1; then
                    # macOS stat
                    last_modified=$(stat -f "%Sm" -t "%Y-%m-%d %H:%M:%S" "$EMBEDDINGS_CACHE_FILE" 2>/dev/null)
                elif stat -c "%y" "$EMBEDDINGS_CACHE_FILE" >/dev/null 2>&1; then
                    # Linux stat
                    last_modified=$(stat -c "%y" "$EMBEDDINGS_CACHE_FILE" 2>/dev/null | cut -d' ' -f1,2 | cut -d'.' -f1)
                else
                    last_modified="Unknown"
                fi
            else
                last_modified="Unknown"
            fi
        else
            last_modified="Unknown"
        fi
        echo -e "   Last modified: $last_modified"
    else
        echo -e "${YELLOW}⚠️  Semantic embeddings not found${NC}"
    fi
}

# Main script
main() {
    local rebuild_semantic=true
    local rebuild_json=true
    local force_rebuild=false
    local show_stats=false
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -s|--semantic-only)
                rebuild_json=false
                shift
                ;;
            -j|--json-only)
                rebuild_semantic=false
                shift
                ;;
            -f|--force)
                force_rebuild=true
                shift
                ;;
            --stats)
                show_stats=true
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
    
    # Show statistics if requested
    if [ "$show_stats" = true ]; then
        show_statistics
        exit 0
    fi
    
    echo -e "${GREEN}🔨 Rebuilding Search Indexes...${NC}"
    echo ""
    
    # Rebuild JSON index
    if [ "$rebuild_json" = true ]; then
        rebuild_json_index
        echo ""
    fi
    
    # Rebuild semantic embeddings
    if [ "$rebuild_semantic" = true ]; then
        rebuild_semantic_embeddings "$force_rebuild"
        echo ""
    fi
    
    echo -e "${GREEN}🎉 All indexes rebuilt successfully!${NC}"
    echo ""
    echo -e "${BLUE}💡 Tips:${NC}"
    echo -e "   • Use './Scripts/search.sh -s \"query\"' for semantic search"
    echo -e "   • Run this script periodically to keep indexes fresh"
    echo -e "   • Use '$0 --stats' to view index statistics"
}

# Run main function
main "$@"

