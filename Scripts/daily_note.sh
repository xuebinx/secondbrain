#!/bin/bash

# Daily Note Script
# Automatically creates daily notes with prompts and templates

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Configuration
DAILY_NOTES_DIR="Areas/Personal"
TEMPLATE_FILE="Templates/Notes/daily_note.md"
DATE_FORMAT="%Y-%m-%d"
WEEKDAY_FORMAT="%A"

# Function to get current date
get_date() {
    date +"$DATE_FORMAT"
}

# Function to get current weekday
get_weekday() {
    date +"$WEEKDAY_FORMAT"
}

# Function to get current timestamp
get_timestamp() {
    date -u +"%Y-%m-%dT%H:%M:%SZ"
}

# Function to get yesterday's date
get_yesterday() {
    date -v-1d +"$DATE_FORMAT" 2>/dev/null || date -d "yesterday" +"$DATE_FORMAT"
}

# Function to get tomorrow's date
get_tomorrow() {
    date -v+1d +"$DATE_FORMAT" 2>/dev/null || date -d "tomorrow" +"$DATE_FORMAT"
}

# Function to check if daily note already exists
note_exists() {
    local date="$1"
    local note_file="$DAILY_NOTES_DIR/${date}.md"
    [ -f "$note_file" ]
}

# Function to get yesterday's note content for carry forward
get_carry_forward() {
    local yesterday="$1"
    local yesterday_file="$DAILY_NOTES_DIR/${yesterday}.md"
    
    if [ -f "$yesterday_file" ]; then
        # Extract incomplete tasks
        grep -E "^- \[ \].*" "$yesterday_file" | head -5 || echo "- No incomplete tasks"
    else
        echo "- No previous note found"
    fi
}

# Function to get weekly theme
get_weekly_theme() {
    local week_start=$(date -v-monday +"$DATE_FORMAT" 2>/dev/null || date -d "monday this week" +"$DATE_FORMAT")
    local theme_file="$DAILY_NOTES_DIR/weekly_themes.md"
    
    if [ -f "$theme_file" ]; then
        grep -A 1 "$week_start" "$theme_file" | tail -1 | sed 's/^## //' || echo "Productivity and Growth"
    else
        echo "Productivity and Growth"
    fi
}

# Function to create daily note content
create_daily_note() {
    local date="$1"
    local weekday="$2"
    local timestamp="$3"
    local carry_forward="$4"
    local weekly_theme="$5"
    
    local note_file="$DAILY_NOTES_DIR/${date}.md"
    
    # Create directory if it doesn't exist
    mkdir -p "$DAILY_NOTES_DIR"
    
    # Create the daily note
    cat > "$note_file" << EOF
# Daily Note - $date ($weekday)

## 🎯 Today's Focus
**Weekly Theme**: $weekly_theme

- 

## ✅ Tasks
$carry_forward

## 📝 Notes
- 

## 🔄 Carry Forward
- 

## 🌟 Wins
- 

## 📚 Learning
- 

## 🏃‍♂️ Habits
- [ ] Morning routine
- [ ] Exercise
- [ ] Reading
- [ ] Reflection

## 🎭 Mood & Energy
- **Morning**: 
- **Afternoon**: 
- **Evening**: 

## 🔗 Related Notes
- **Yesterday**: [[$(get_yesterday)]]
- **Tomorrow**: [[$(get_tomorrow)]]

---
*Created: $timestamp*
*Template: daily_note*
*Tags: #daily #personal #$(echo $weekday | tr '[:upper:]' '[:lower:]')*
EOF

    echo "$note_file"
}

# Function to show daily prompts
show_daily_prompts() {
    local date="$1"
    local weekday="$2"
    
    echo -e "${PURPLE}🤔 Daily Reflection Prompts for $weekday, $date:${NC}"
    echo ""
    
    case $weekday in
        "Monday")
            echo -e "${BLUE}📅 What are your top 3 priorities for this week?${NC}"
            echo -e "${BLUE}🎯 What would make this week successful?${NC}"
            ;;
        "Tuesday")
            echo -e "${BLUE}💪 What's one thing you can do today to move forward?${NC}"
            echo -e "${BLUE}🔍 What's blocking your progress?${NC}"
            ;;
        "Wednesday")
            echo -e "${BLUE}📊 How are you tracking against your weekly goals?${NC}"
            echo -e "${BLUE}🔄 What needs to be adjusted?${NC}"
            ;;
        "Thursday")
            echo -e "${BLUE}🚀 What's your biggest win so far this week?${NC}"
            echo -e "${BLUE}📈 What can you improve tomorrow?${NC}"
            ;;
        "Friday")
            echo -e "${BLUE}🎉 What are you celebrating this week?${NC}"
            echo -e "${BLUE}📝 What did you learn?${NC}"
            ;;
        "Saturday")
            echo -e "${BLUE}🧘‍♂️ How are you recharging today?${NC}"
            echo -e "${BLUE}🎨 What creative project can you work on?${NC}"
            ;;
        "Sunday")
            echo -e "${BLUE}📋 What's your plan for next week?${NC}"
            echo -e "${BLUE}🙏 What are you grateful for this week?${NC}"
            ;;
    esac
    
    echo ""
    echo -e "${YELLOW}💡 Tip: Use these prompts to guide your daily reflection${NC}"
}

# Function to show weather info (if available)
show_weather() {
    if command -v curl >/dev/null 2>&1; then
        echo -e "${BLUE}🌤️  Checking weather...${NC}"
        # This is a placeholder - you can integrate with a weather API
        echo -e "${YELLOW}💡 Weather integration not configured${NC}"
    fi
}

# Function to show calendar events (if available)
show_calendar() {
    if command -v cal >/dev/null 2>&1; then
        echo -e "${BLUE}📅 Today's calendar:${NC}"
        cal -3
    fi
}

# Function to create weekly themes file
create_weekly_themes() {
    local themes_file="$DAILY_NOTES_DIR/weekly_themes.md"
    
    if [ ! -f "$themes_file" ]; then
        mkdir -p "$DAILY_NOTES_DIR"
        cat > "$themes_file" << EOF
# Weekly Themes

## $(date -v-monday +"$DATE_FORMAT" 2>/dev/null || date -d "monday this week" +"$DATE_FORMAT")
Productivity and Growth

## $(date -v-monday -v+7d +"$DATE_FORMAT" 2>/dev/null || date -d "monday next week" +"$DATE_FORMAT")
Learning and Development

## $(date -v-monday -v+14d +"$DATE_FORMAT" 2>/dev/null || date -d "monday +2 weeks" +"$DATE_FORMAT")
Health and Wellness

---
*Created: $(get_timestamp)*
EOF
        echo -e "${GREEN}✅ Weekly themes file created${NC}"
    fi
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -d, --date DATE     Create note for specific date (YYYY-MM-DD)"
    echo "  -y, --yesterday     Create note for yesterday"
    echo "  -t, --tomorrow      Create note for tomorrow"
    echo "  -p, --prompts       Show daily prompts only"
    echo "  -h, --help          Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                    # Create today's note"
    echo "  $0 -d 2024-01-15     # Create note for specific date"
    echo "  $0 -y                 # Create yesterday's note"
    echo "  $0 -p                 # Show prompts only"
}

# Main script
main() {
    local target_date=""
    local show_prompts_only=false
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -d|--date)
                target_date="$2"
                shift 2
                ;;
            -y|--yesterday)
                target_date=$(get_yesterday)
                shift
                ;;
            -t|--tomorrow)
                target_date=$(get_tomorrow)
                shift
                ;;
            -p|--prompts)
                show_prompts_only=true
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
    
    # Set target date to today if not specified
    if [ -z "$target_date" ]; then
        target_date=$(get_date)
    fi
    
    # Validate date format
    if ! date -j -f "%Y-%m-%d" "$target_date" >/dev/null 2>&1; then
        echo -e "${RED}Error: Invalid date format. Use YYYY-MM-DD${NC}"
        exit 1
    fi
    
    local weekday=$(date -j -f "%Y-%m-%d" "$target_date" +"$WEEKDAY_FORMAT")
    local timestamp=$(get_timestamp)
    
    # Show prompts only if requested
    if [ "$show_prompts_only" = true ]; then
        show_daily_prompts "$target_date" "$weekday"
        exit 0
    fi
    
    # Check if note already exists
    if note_exists "$target_date"; then
        echo -e "${YELLOW}⚠️  Daily note for $target_date already exists${NC}"
        read -p "Do you want to overwrite it? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo "Note creation cancelled."
            exit 0
        fi
    fi
    
    echo -e "${GREEN}🧠 Creating daily note for $target_date ($weekday)...${NC}"
    
    # Create weekly themes file if it doesn't exist
    create_weekly_themes
    
    # Get carry forward items
    local carry_forward=$(get_carry_forward "$(get_yesterday)")
    
    # Get weekly theme
    local weekly_theme=$(get_weekly_theme)
    
    # Create the daily note
    local note_file=$(create_daily_note "$target_date" "$weekday" "$timestamp" "$carry_forward" "$weekly_theme")
    
    # Success message
    echo -e "${GREEN}✅ Daily note created successfully!${NC}"
    echo -e "${BLUE}📁 Location: $note_file${NC}"
    echo -e "${BLUE}📅 Date: $target_date ($weekday)${NC}"
    echo -e "${BLUE}🎯 Theme: $weekly_theme${NC}"
    
    # Show daily prompts
    echo ""
    show_daily_prompts "$target_date" "$weekday"
    
    # Show additional info
    echo ""
    show_weather
    echo ""
    show_calendar
    
    # Open file in default editor if available
    if command -v code >/dev/null 2>&1; then
        echo -e "${YELLOW}Opening in VS Code...${NC}"
        code "$note_file"
    elif command -v open >/dev/null 2>&1; then
        # macOS
        echo -e "${YELLOW}Opening with default application...${NC}"
        open "$note_file"
    elif command -v xdg-open >/dev/null 2>&1; then
        # Linux
        echo -e "${YELLOW}Opening with default application...${NC}"
        xdg-open "$note_file"
    elif [ -n "$EDITOR" ]; then
        # Use system EDITOR variable
        echo -e "${YELLOW}Opening with $EDITOR...${NC}"
        $EDITOR "$note_file"
    elif command -v nano >/dev/null 2>&1; then
        # Fallback to nano
        echo -e "${YELLOW}Opening with nano...${NC}"
        nano "$note_file"
    elif command -v vim >/dev/null 2>&1; then
        # Fallback to vim
        echo -e "${YELLOW}Opening with vim...${NC}"
        vim "$note_file"
    fi
    
    echo ""
    echo -e "${GREEN}🎉 Happy note-taking!${NC}"
}

# Run main function
main "$@"
