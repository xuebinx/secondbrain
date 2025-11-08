#!/bin/bash

# Search Script
# Provides natural language search capabilities across the Second Brain

set -e

# Source error handler if available
if [ -f "Scripts/error_handler.sh" ]; then
    source Scripts/error_handler.sh
    trap_errors
    log_script_start "$@"
fi

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
SEARCH_DIRS=("Areas" "Projects" "Resources" "Knowledge" "Templates")
MAX_RESULTS=50
SEARCH_INDEX_FILE="Config/search_index.json"
SEARCH_HISTORY_FILE="Config/search_history.txt"

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS] \"search query\""
    echo ""
    echo "Options:"
    echo "  -a, --all           Search in all directories (default)"
    echo "  -d, --dir DIR       Search in specific directory"
    echo "  -t, --tag TAG       Search by tag"
    echo "  -f, --file FILE     Search in specific file"
    echo "  -n, --number N      Limit results to N (default: $MAX_RESULTS)"
    echo "  -s, --semantic      Use semantic search (if available)"
    echo "  --no-auto-refresh   Disable automatic index refresh"
    echo "  -r, --recent        Show recent searches"
    echo "  -c, --clear         Clear search history"
    echo "  -h, --help          Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 \"machine learning\""
    echo "  $0 -d \"Areas/Work\" \"project planning\""
    echo "  $0 -t \"#work\""
    echo "  $0 -f \"daily_note.md\" \"reflection\""
    echo "  $0 -s \"productivity tips\""
}

# Function to log search
log_search() {
    local query="$1"
    local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    local results_count="$2"
    
    # Create config directory if it doesn't exist
    mkdir -p "$(dirname "$SEARCH_HISTORY_FILE")"
    
    echo "$timestamp|$query|$results_count" >> "$SEARCH_HISTORY_FILE"
}

# Function to show recent searches
show_recent_searches() {
    if [ -f "$SEARCH_HISTORY_FILE" ]; then
        echo -e "${PURPLE}🔍 Recent Searches:${NC}"
        echo ""
        tail -10 "$SEARCH_HISTORY_FILE" | while IFS='|' read -r timestamp query results; do
            local date=$(echo "$timestamp" | cut -d'T' -f1)
            local time=$(echo "$timestamp" | cut -d'T' -f2 | cut -d'Z' -f1)
            echo -e "${CYAN}$date $time${NC} - \"$query\" (${GREEN}$results results${NC})"
        done
    else
        echo -e "${YELLOW}No search history found${NC}"
    fi
}

# Function to clear search history
clear_search_history() {
    if [ -f "$SEARCH_HISTORY_FILE" ]; then
        rm "$SEARCH_HISTORY_FILE"
        echo -e "${GREEN}✅ Search history cleared${NC}"
    else
        echo -e "${YELLOW}No search history to clear${NC}"
    fi
}

# Function to create search index
create_search_index() {
    echo -e "${BLUE}🔍 Creating search index...${NC}"
    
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
    
    # Index all markdown files
    for dir in "${SEARCH_DIRS[@]}"; do
        if [ -d "$dir" ]; then
            while IFS= read -r -d '' file; do
                if [[ "$file" == *.md ]]; then
                    local relative_path="${file#./}"
                    local filename=$(basename "$file")
                    local dirname=$(dirname "$file")
                    local content=$(cat "$file" 2>/dev/null || echo "")
                    local tags=$(echo "$content" | grep -o '#[^[:space:]]*' | tr '\n' ' ')
                    local word_count=$(echo "$content" | wc -w)
                    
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
                fi
            done < <(find "$dir" -type f -name "*.md" -print0 2>/dev/null)
        fi
    done
    
    echo -e "${GREEN}✅ Search index created with $file_count files${NC}"
}

# Function to search by tag
search_by_tag() {
    local tag="$1"
    local results=()
    
    echo -e "${PURPLE}🔍 Searching for tag: $tag${NC}"
    
    # Search in index if available
    if [ -f "$SEARCH_INDEX_FILE" ] && command -v jq >/dev/null 2>&1; then
        local tag_results=$(jq -r --arg tag "$tag" '.files[] | select(.tags | contains($tag)) | .path' "$SEARCH_INDEX_FILE" 2>/dev/null)
        if [ -n "$tag_results" ]; then
            while IFS= read -r file; do
                results+=("$file")
            done <<< "$tag_results"
        fi
    else
        # Fallback to grep search
        for dir in "${SEARCH_DIRS[@]}"; do
            if [ -d "$dir" ]; then
                while IFS= read -r -d '' file; do
                    if grep -l "$tag" "$file" >/dev/null 2>&1; then
                        results+=("$file")
                    fi
                done < <(find "$dir" -type f -name "*.md" -print0 2>/dev/null)
            fi
        done
    fi
    
    echo "${results[@]}"
}

# Function to search in content
search_in_content() {
    local query="$1"
    local search_dirs=("$2")
    local results=()
    
    echo -e "${PURPLE}🔍 Searching for: \"$query\"${NC}"
    
    # Use index if available
    if [ -f "$SEARCH_INDEX_FILE" ] && command -v jq >/dev/null 2>&1; then
        local search_results=$(jq -r --arg query "$query" '.files[] | select(.content | contains($query)) | .path' "$SEARCH_INDEX_FILE" 2>/dev/null)
        if [ -n "$search_results" ]; then
            while IFS= read -r file; do
                results+=("$file")
            done <<< "$search_results"
        fi
    else
        # Fallback to grep search
        for dir in "${search_dirs[@]}"; do
            if [ -d "$dir" ]; then
                while IFS= read -r -d '' file; do
                    if grep -l -i "$query" "$file" >/dev/null 2>&1; then
                        results+=("$file")
                    fi
                done < <(find "$dir" -type f -name "*.md" -print0 2>/dev/null)
            fi
        done
    fi
    
    echo "${results[@]}"
}

# Function to search in specific file
search_in_file() {
    local file="$1"
    local query="$2"
    
    if [ ! -f "$file" ]; then
        echo -e "${RED}Error: File not found: $file${NC}"
        return 1
    fi
    
    echo -e "${PURPLE}🔍 Searching in file: $file${NC}"
    echo ""
    
    # Show matching lines with context
    if command -v grep >/dev/null 2>&1; then
        grep -n -i -A 2 -B 2 "$query" "$file" | head -20 || echo "No matches found"
    else
        echo "grep not available for context search"
    fi
}

# Function to display search results
display_results() {
    local results=("$@")
    local query="$1"
    shift
    results=("$@")
    
    if [ ${#results[@]} -eq 0 ]; then
        echo -e "${YELLOW}No results found for \"$query\"${NC}"
        return
    fi
    
    echo -e "${GREEN}Found ${#results[@]} results:${NC}"
    echo ""
    
    # Limit results
    local display_results=("${results[@]:0:$MAX_RESULTS}")
    
    for file in "${display_results[@]}"; do
        if [ -f "$file" ]; then
            local filename=$(basename "$file")
            local dirname=$(dirname "$file")
            local content=$(head -3 "$file" | grep -v '^---' | head -1 | sed 's/^# //')
            
            echo -e "${BLUE}📄 $filename${NC}"
            echo -e "${CYAN}📍 $dirname${NC}"
            if [ -n "$content" ]; then
                echo -e "${YELLOW}📝 $content${NC}"
            fi
            echo ""
        fi
    done
    
    if [ ${#results[@]} -gt $MAX_RESULTS ]; then
        echo -e "${YELLOW}... and $(( ${#results[@]} - MAX_RESULTS )) more results${NC}"
        echo -e "${YELLOW}Use -n option to show more results${NC}"
    fi
}

# Function to semantic search
semantic_search() {
    local query="$1"
    local top_k="$2"
    local no_refresh="$3"
    
    echo -e "${PURPLE}🧠 Semantic search for: \"$query\"${NC}"
    
    # Check if Python is available
    if ! command -v python3 >/dev/null 2>&1; then
        echo -e "${RED}Error: Python 3 not found${NC}"
        echo -e "${YELLOW}Falling back to regular search...${NC}"
        search_in_content "$query" "${SEARCH_DIRS[*]}"
        return
    fi
    
    # Check if semantic_search.py exists
    local semantic_script="Scripts/semantic_search.py"
    if [ ! -f "$semantic_script" ]; then
        echo -e "${RED}Error: semantic_search.py not found${NC}"
        echo -e "${YELLOW}Falling back to regular search...${NC}"
        search_in_content "$query" "${SEARCH_DIRS[*]}"
        return
    fi
    
    # Build command with optional no-auto-refresh flag
    local cmd="python3 \"$semantic_script\" --search \"$query\" --top-k \"$top_k\""
    if [ "$no_refresh" = "true" ]; then
        cmd="$cmd --no-auto-refresh"
    fi
    
    # Run semantic search
    eval "$cmd" 2>&1
    
    # Check if it was successful
    if [ $? -ne 0 ]; then
        echo -e "${YELLOW}💡 Tip: Install dependencies with: pip install -r requirements.txt${NC}"
    fi
}

# Main script
main() {
    local query=""
    local search_dirs=("${SEARCH_DIRS[@]}")
    local search_by_tag_flag=false
    local tag=""
    local search_file=""
    local semantic_flag=false
    local show_recent=false
    local clear_history=false
    local no_auto_refresh=false
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -a|--all)
                search_dirs=("${SEARCH_DIRS[@]}")
                shift
                ;;
            -d|--dir)
                search_dirs=("$2")
                shift 2
                ;;
            -t|--tag)
                search_by_tag_flag=true
                tag="$2"
                shift 2
                ;;
            -f|--file)
                search_file="$2"
                shift 2
                ;;
            -n|--number)
                MAX_RESULTS="$2"
                shift 2
                ;;
            -s|--semantic)
                semantic_flag=true
                shift
                ;;
            -r|--recent)
                show_recent=true
                shift
                ;;
            -c|--clear)
                clear_history=true
                shift
                ;;
            --no-auto-refresh)
                no_auto_refresh=true
                shift
                ;;
            -h|--help)
                show_usage
                exit 0
                ;;
            -*)
                echo -e "${RED}Unknown option: $1${NC}"
                show_usage
                exit 1
                ;;
            *)
                if [ -z "$query" ]; then
                    query="$1"
                else
                    echo -e "${RED}Multiple queries not supported${NC}"
                    exit 1
                fi
                shift
                ;;
        esac
    done
    
    # Handle special commands
    if [ "$show_recent" = true ]; then
        show_recent_searches
        exit 0
    fi
    
    if [ "$clear_history" = true ]; then
        clear_search_history
        exit 0
    fi
    
    # Check if query is provided
    if [ -z "$query" ] && [ -z "$search_file" ] && [ -z "$tag" ]; then
        echo -e "${RED}Error: Search query, file, or tag is required${NC}"
        show_usage
        exit 1
    fi
    
    # Create search index if it doesn't exist
    if [ ! -f "$SEARCH_INDEX_FILE" ]; then
        create_search_index
    fi
    
    # Perform search based on type
    if [ -n "$search_file" ]; then
        search_in_file "$search_file" "$query"
        exit 0
    fi
    
    if [ "$search_by_tag_flag" = true ]; then
        results=($(search_by_tag "$tag"))
    elif [ "$semantic_flag" = true ]; then
        semantic_search "$query" "$MAX_RESULTS" "$no_auto_refresh"
        # Semantic search handles its own display, so we exit here
        log_search "$query" "semantic"
        exit 0
    else
        results=($(search_in_content "$query" "${search_dirs[*]}"))
    fi
    
    # Display results
    display_results "$query" "${results[@]}"
    
    # Log search
    log_search "$query" "${#results[@]}"
    
    echo ""
    echo -e "${GREEN}✅ Search completed!${NC}"
}

# Run main function
main "$@"
exit_code=$?

# Log script completion
if [ -f "Scripts/error_handler.sh" ]; then
    log_script_end "$exit_code"
fi

exit $exit_code
