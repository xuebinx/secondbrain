#!/bin/bash

# Delete Note Script
# Safely deletes notes from the Second Brain system

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to show usage
show_usage() {
    echo "Usage: $0 <note_path> [--force]"
    echo ""
    echo "Arguments:"
    echo "  note_path    - Path to the note file to delete (required)"
    echo "  --force      - Skip confirmation prompt"
    echo ""
    echo "Examples:"
    echo "  $0 \"Areas/Personal/my_note.md\""
    echo "  $0 \"Projects/Active/project_plan.md\" --force"
    echo ""
    echo "The script will only delete files from allowed directories:"
    echo "  - Areas/"
    echo "  - Projects/"
    echo "  - Resources/"
    echo "  - Knowledge/"
}

# Function to check if file is in allowed directory
is_allowed_path() {
    local filepath="$1"
    
    # Check if path starts with allowed directories
    if [[ "$filepath" == Areas/* ]] || \
       [[ "$filepath" == Projects/* ]] || \
       [[ "$filepath" == Resources/* ]] || \
       [[ "$filepath" == Knowledge/* ]]; then
        return 0
    else
        return 1
    fi
}

# Function to validate and delete note
delete_note() {
    local note_path="$1"
    local force="$2"
    
    # Validate path exists
    if [ ! -f "$note_path" ]; then
        echo -e "${RED}Error: File not found: $note_path${NC}"
        exit 1
    fi
    
    # Validate it's a markdown file
    if [[ ! "$note_path" == *.md ]]; then
        echo -e "${RED}Error: Only markdown files (.md) can be deleted${NC}"
        exit 1
    fi
    
    # Validate path is in allowed directory
    if ! is_allowed_path "$note_path"; then
        echo -e "${RED}Error: Unauthorized deletion path${NC}"
        echo -e "${YELLOW}Note: You can only delete files from Areas/, Projects/, Resources/, or Knowledge/ directories${NC}"
        exit 1
    fi
    
    # Get file info
    local file_size=$(du -h "$note_path" | cut -f1)
    local file_path=$(dirname "$note_path")
    local file_name=$(basename "$note_path")
    
    # Show file information
    echo -e "${BLUE}🗑️  Delete Note${NC}"
    echo -e "${BLUE}─────────────────────────${NC}"
    echo -e "  File: ${YELLOW}$file_name${NC}"
    echo -e "  Path: $file_path"
    echo -e "  Size: $file_size"
    echo ""
    
    # Confirmation prompt
    if [ "$force" != "--force" ]; then
        echo -e "${YELLOW}⚠️  WARNING: This action cannot be undone!${NC}"
        read -p "Are you sure you want to delete this note? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo -e "${GREEN}Deletion cancelled.${NC}"
            exit 0
        fi
    fi
    
    # Delete the file
    rm "$note_path"
    
    echo -e "${GREEN}✅ Note deleted successfully!${NC}"
    echo -e "${GREEN}   Removed: $note_path${NC}"
}

# Main script
main() {
    # Check for help flag
    if [ "$1" == "-h" ] || [ "$1" == "--help" ]; then
        show_usage
        exit 0
    fi
    
    # Check for minimum arguments
    if [ $# -lt 1 ]; then
        echo -e "${RED}Error: Note path is required${NC}"
        show_usage
        exit 1
    fi
    
    # Parse arguments
    local note_path="$1"
    local force_flag="$2"
    
    # Delete the note
    delete_note "$note_path" "$force_flag"
}

# Run main function
main "$@"

