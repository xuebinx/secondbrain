#!/bin/bash

# Create Note Script
# Automatically creates notes with templates, metadata, and smart linking

set -e

# Default values
DEFAULT_AREA="Personal"
DEFAULT_TEMPLATE="note"
DEFAULT_STATUS="Active"
DEFAULT_PRIORITY="Medium"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to show usage
show_usage() {
    echo "Usage: $0 \"Title\" [Area] [Template] [Status] [Priority]"
    echo ""
    echo "Arguments:"
    echo "  Title     - Note title (required)"
    echo "  Area      - Life area (default: $DEFAULT_AREA)"
    echo "  Template  - Template type (default: $DEFAULT_TEMPLATE)"
    echo "  Status    - Status (default: $DEFAULT_STATUS)"
    echo "  Priority  - Priority (default: $DEFAULT_PRIORITY)"
    echo ""
    echo "Examples:"
    echo "  $0 \"Meeting with Client\""
    echo "  $0 \"Website Redesign\" \"Work\" \"project\" \"Active\" \"High\""
    echo "  $0 \"Book: Atomic Habits\" \"Learning\" \"book\" \"In Progress\" \"Medium\""
    echo ""
    echo "Available templates: note, project, meeting, book, research, idea"
    echo "Available areas: Work, Personal, Health, Learning, Relationships, Finance, Kids"
}

# Function to validate input
validate_input() {
    if [ -z "$1" ]; then
        echo -e "${RED}Error: Title is required${NC}"
        show_usage
        exit 1
    fi
}

# Function to get current timestamp
get_timestamp() {
    date -u +"%Y-%m-%dT%H:%M:%SZ"
}

# Function to get current date
get_date() {
    date +"%Y-%m-%d"
}

# Function to create filename from title
create_filename() {
    local title="$1"
    # Convert to lowercase, replace spaces with underscores, remove special chars
    echo "$title" | tr '[:upper:]' '[:lower:]' | tr ' ' '_' | sed 's/[^a-z0-9_]/_/g'
}

# Function to create note content
create_note_content() {
    local title="$1"
    local area="$2"
    local template="$3"
    local status="$4"
    local priority="$5"
    local timestamp=$(get_timestamp)
    local date=$(get_date)
    
    case $template in
        "project")
            cat > "$TEMP_FILE" << EOF
# $title

## 📋 Project Overview
- **Status**: $status
- **Start Date**: $date
- **Target Date**: 
- **Priority**: $priority
- **Area**: $area

## 🎯 Goals
- 

## 📝 Notes
- 

## ✅ Action Items
- [ ] 

## 🔗 Related
- 

---
*Created: $timestamp*
*Area: $area*
*Template: $template*
EOF
            ;;
        "meeting")
            cat > "$TEMP_FILE" << EOF
# Meeting: $title

## 📅 Details
- **Date**: $date
- **Time**: 
- **Participants**: 
- **Location**: 
- **Area**: $area

## 📋 Agenda
- 

## 📝 Notes
- 

## ✅ Action Items
- [ ] 

## 🔄 Next Steps
- 

---
*Created: $timestamp*
*Area: $area*
*Template: $template*
EOF
            ;;
        "book")
            cat > "$TEMP_FILE" << EOF
# Book: $title

## 📚 Book Information
- **Author**: 
- **Status**: $status
- **Start Date**: $date
- **Finish Date**: 
- **Rating**: 
- **Area**: $area

## 📝 Summary
- 

## 💡 Key Insights
- 

## 🔗 Related Ideas
- 

## 📚 Action Items
- [ ] 

---
*Created: $timestamp*
*Area: $area*
*Template: $template*
EOF
            ;;
        "research")
            cat > "$TEMP_FILE" << EOF
# Research: $title

## 🔬 Research Details
- **Topic**: $title
- **Status**: $status
- **Start Date**: $date
- **Priority**: $priority
- **Area**: $area

## 📋 Research Questions
- 

## 📝 Findings
- 

## 🔗 Sources
- 

## 📚 Next Steps
- [ ] 

---
*Created: $timestamp*
*Area: $area*
*Template: $template*
EOF
            ;;
        "idea")
            cat > "$TEMP_FILE" << EOF
# Idea: $title

## 💡 Concept
- **Status**: $status
- **Priority**: $priority
- **Area**: $area
- **Created**: $date

## 🎯 Description
- 

## 💭 Thoughts
- 

## 🔗 Related
- 

## 📝 Next Steps
- [ ] 

---
*Created: $timestamp*
*Area: $area*
*Template: $template*
EOF
            ;;
        *)
            # Default note template
            cat > "$TEMP_FILE" << EOF
# $title

## 📝 Content
- 

## 🔗 Related
- 

## 📚 References
- 

---
*Created: $timestamp*
*Area: $area*
*Template: $template*
EOF
            ;;
    esac
}

# Function to create tags
create_tags() {
    local title="$1"
    local area="$2"
    local template="$3"
    
    local tags="#$area #$template"
    
    # Add common tags based on template
    case $template in
        "project")
            tags="$tags #project #active"
            ;;
        "meeting")
            tags="$tags #meeting #collaboration"
            ;;
        "book")
            tags="$tags #book #reading #learning"
            ;;
        "research")
            tags="$tags #research #investigation"
            ;;
        "idea")
            tags="$tags #idea #concept"
            ;;
    esac
    
    echo "$tags"
}

# Function to create index entry
create_index_entry() {
    local title="$1"
    local filename="$2"
    local area="$3"
    local template="$4"
    local timestamp="$5"
    
    cat >> "$INDEX_FILE" << EOF
## [$title]($filename)
- **Area**: $area
- **Template**: $template
- **Created**: $timestamp
- **Tags**: #$area #$template

EOF
}

# Main script
main() {
    # Parse arguments
    TITLE="$1"
    AREA="${2:-$DEFAULT_AREA}"
    TEMPLATE="${3:-$DEFAULT_TEMPLATE}"
    STATUS="${4:-$DEFAULT_STATUS}"
    PRIORITY="${5:-$DEFAULT_PRIORITY}"
    
    # Validate input
    validate_input "$TITLE"
    
    # Create filename
    FILENAME=$(create_filename "$TITLE")
    TIMESTAMP=$(get_timestamp)
    DATE=$(get_date)
    
    # Determine target directory based on template and area
    case $template in
        "project")
            TARGET_DIR="Projects/Active"
            ;;
        "meeting")
            TARGET_DIR="Areas/$AREA"
            ;;
        "book")
            TARGET_DIR="Resources/Books"
            ;;
        "research")
            TARGET_DIR="Knowledge/Research"
            ;;
        "idea")
            TARGET_DIR="Knowledge/Insights"
            ;;
        *)
            TARGET_DIR="Areas/$AREA"
            ;;
    esac
    
    # Create target directory if it doesn't exist
    mkdir -p "$TARGET_DIR"
    
    # Create note file
    NOTE_FILE="$TARGET_DIR/${FILENAME}.md"
    
    # Check if file already exists
    if [ -f "$NOTE_FILE" ]; then
        echo -e "${YELLOW}Warning: File already exists: $NOTE_FILE${NC}"
        read -p "Do you want to overwrite it? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo "Note creation cancelled."
            exit 0
        fi
    fi
    
    # Create temporary file for content
    TEMP_FILE=$(mktemp)
    
    # Create note content
    create_note_content "$TITLE" "$AREA" "$TEMPLATE" "$STATUS" "$PRIORITY"
    
    # Add tags to the note
    TAGS=$(create_tags "$TITLE" "$AREA" "$TEMPLATE")
    echo "" >> "$TEMP_FILE"
    echo "## 🏷️ Tags" >> "$TEMP_FILE"
    echo "$TAGS" >> "$TEMP_FILE"
    
    # Move content to final file
    mv "$TEMP_FILE" "$NOTE_FILE"
    
    # Create or update index file
    INDEX_FILE="$TARGET_DIR/README.md"
    if [ ! -f "$INDEX_FILE" ]; then
        echo "# $AREA Notes" > "$INDEX_FILE"
        echo "" >> "$INDEX_FILE"
        echo "## Recent Notes" >> "$INDEX_FILE"
        echo "" >> "$INDEX_FILE"
    fi
    
    # Add entry to index
    create_index_entry "$TITLE" "$NOTE_FILE" "$AREA" "$TEMPLATE" "$TIMESTAMP"
    
    # Success message
    echo -e "${GREEN}✅ Note created successfully!${NC}"
    echo -e "${BLUE}📁 Location: $NOTE_FILE${NC}"
    echo -e "${BLUE}🏷️ Tags: $TAGS${NC}"
    echo -e "${BLUE}📅 Created: $DATE${NC}"
    
    # Open file in default editor if available
    if command -v code >/dev/null 2>&1; then
        echo -e "${YELLOW}Opening in VS Code...${NC}"
        code "$NOTE_FILE"
    elif command -v open >/dev/null 2>&1; then
        # macOS
        echo -e "${YELLOW}Opening with default application...${NC}"
        open "$NOTE_FILE"
    elif command -v xdg-open >/dev/null 2>&1; then
        # Linux
        echo -e "${YELLOW}Opening with default application...${NC}"
        xdg-open "$NOTE_FILE"
    elif [ -n "$EDITOR" ]; then
        # Use system EDITOR variable
        echo -e "${YELLOW}Opening with $EDITOR...${NC}"
        $EDITOR "$NOTE_FILE"
    elif command -v nano >/dev/null 2>&1; then
        # Fallback to nano
        echo -e "${YELLOW}Opening with nano...${NC}"
        nano "$NOTE_FILE"
    elif command -v vim >/dev/null 2>&1; then
        # Fallback to vim
        echo -e "${YELLOW}Opening with vim...${NC}"
        vim "$NOTE_FILE"
    fi
}

# Check if help is requested
if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
    show_usage
    exit 0
fi

# Run main function
main "$@"
