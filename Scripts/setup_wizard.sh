#!/bin/bash

# Second Brain Setup Wizard
# Interactive configuration wizard for personalized setup

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Configuration file
PREFS_FILE="Config/user_preferences.yaml"
TEMP_CONFIG="/tmp/sb_wizard_$$"

# Function to show welcome screen
show_welcome() {
    clear
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║                                                              ║${NC}"
    echo -e "${PURPLE}║            🧠 ${BOLD}Second Brain Setup Wizard${NC}${PURPLE} 🧠              ║${NC}"
    echo -e "${PURPLE}║                                                              ║${NC}"
    echo -e "${PURPLE}║     Personal Knowledge Management System Configuration      ║${NC}"
    echo -e "${PURPLE}║                                                              ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${CYAN}This wizard will help you configure your Second Brain with${NC}"
    echo -e "${CYAN}personalized settings for an optimal experience.${NC}"
    echo ""
    echo -e "${YELLOW}Press ENTER to continue or Ctrl+C to exit...${NC}"
    read
    clear
}

# Function to prompt with default value
prompt_with_default() {
    local prompt="$1"
    local default="$2"
    local var_name="$3"
    
    echo -e "${BLUE}$prompt${NC}"
    if [ -n "$default" ]; then
        echo -e "${CYAN}Default: ${BOLD}$default${NC}"
    fi
    echo -n "> "
    read value
    
    if [ -z "$value" ]; then
        value="$default"
    fi
    
    eval "$var_name='$value'"
}

# Function to prompt yes/no
prompt_yes_no() {
    local prompt="$1"
    local default="$2"
    local var_name="$3"
    
    local default_text="Y/n"
    if [ "$default" = "n" ]; then
        default_text="y/N"
    fi
    
    echo -e "${BLUE}$prompt ${CYAN}[$default_text]${NC}"
    echo -n "> "
    read -n 1 response
    echo
    
    response=$(echo "$response" | tr '[:upper:]' '[:lower:]')
    
    if [ -z "$response" ]; then
        response="$default"
    fi
    
    if [[ "$response" =~ ^[yY]$ ]]; then
        eval "$var_name=true"
    else
        eval "$var_name=false"
    fi
}

# Function to prompt for selection
prompt_selection() {
    local prompt="$1"
    shift
    local options=("$@")
    local default="${options[0]}"
    
    echo -e "${BLUE}$prompt${NC}"
    echo ""
    
    local i=1
    for option in "${options[@]}"; do
        if [ "$option" = "$default" ]; then
            echo -e "${GREEN}  $i) ${BOLD}$option${NC} ${CYAN}(default)${NC}"
        else
            echo -e "${CYAN}  $i) $option${NC}"
        fi
        ((i++))
    done
    
    echo ""
    echo -n "> "
    read selection
    
    if [ -z "$selection" ]; then
        selection=1
    fi
    
    if [[ "$selection" =~ ^[0-9]+$ ]] && [ "$selection" -ge 1 ] && [ "$selection" -le "${#options[@]}" ]; then
        echo "${options[$((selection-1))]}"
    else
        echo "$default"
    fi
}

# Section 1: Personal Information
configure_personal_info() {
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║              ${BOLD}Step 1: Personal Information${NC}${PURPLE}                 ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    prompt_with_default "What's your name? (for note attribution)" "$(whoami)" USER_NAME
    prompt_with_default "Your email (optional, for metadata)" "" USER_EMAIL
    prompt_with_default "Second Brain title/name" "My Second Brain" BRAIN_NAME
    
    echo ""
    echo -e "${GREEN}✓ Personal information configured${NC}"
    sleep 1
    clear
}

# Section 2: Work Preferences
configure_work_preferences() {
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║              ${BOLD}Step 2: Work & Productivity${NC}${PURPLE}                 ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    # Default area
    echo -e "${BLUE}What's your primary focus area?${NC}"
    DEFAULT_AREA=$(prompt_selection "Select your main area:" "Personal" "Work" "Learning" "Health" "Projects")
    
    # Work hours
    prompt_with_default "Your typical work start time (24h format, e.g., 09:00)" "09:00" WORK_START
    prompt_with_default "Your typical work end time (24h format, e.g., 17:00)" "17:00" WORK_END
    
    # Daily notes
    prompt_yes_no "Create daily notes automatically?" "y" AUTO_DAILY_NOTES
    
    if [ "$AUTO_DAILY_NOTES" = true ]; then
        prompt_with_default "What time for daily note reminder? (e.g., 08:00)" "08:00" DAILY_NOTE_TIME
    fi
    
    echo ""
    echo -e "${GREEN}✓ Work preferences configured${NC}"
    sleep 1
    clear
}

# Section 3: Review & Planning
configure_review_preferences() {
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║             ${BOLD}Step 3: Reviews & Planning${NC}${PURPLE}                   ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    # Weekly review
    echo -e "${BLUE}When do you prefer to do your weekly review?${NC}"
    WEEKLY_REVIEW_DAY=$(prompt_selection "Select a day:" "Sunday" "Monday" "Friday" "Saturday")
    
    prompt_with_default "Preferred time for weekly review (e.g., 10:00)" "10:00" WEEKLY_REVIEW_TIME
    
    # Monthly review
    prompt_yes_no "Enable monthly reviews?" "y" MONTHLY_REVIEW
    
    if [ "$MONTHLY_REVIEW" = true ]; then
        prompt_with_default "Day of month for review (1-28)" "1" MONTHLY_REVIEW_DAY
    fi
    
    echo ""
    echo -e "${GREEN}✓ Review preferences configured${NC}"
    sleep 1
    clear
}

# Section 4: Note-taking Preferences
configure_note_preferences() {
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║            ${BOLD}Step 4: Note-Taking Style${NC}${PURPLE}                    ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    # Editor preference
    echo -e "${BLUE}Preferred text editor:${NC}"
    PREFERRED_EDITOR=$(prompt_selection "Select an editor:" "VS Code" "Vim" "Nano" "System Default")
    
    case "$PREFERRED_EDITOR" in
        "VS Code") EDITOR_CMD="code" ;;
        "Vim") EDITOR_CMD="vim" ;;
        "Nano") EDITOR_CMD="nano" ;;
        *) EDITOR_CMD="" ;;
    esac
    
    # Template preferences
    prompt_yes_no "Include daily reflection prompts?" "y" DAILY_PROMPTS
    prompt_yes_no "Include gratitude section in daily notes?" "y" GRATITUDE_SECTION
    prompt_yes_no "Track mood in daily notes?" "y" MOOD_TRACKING
    
    # Tagging style
    echo -e "${BLUE}Tagging preference:${NC}"
    TAG_STYLE=$(prompt_selection "Select tagging style:" "Hashtags (#tag)" "Wiki-style ([[tag]])" "Both")
    
    echo ""
    echo -e "${GREEN}✓ Note-taking preferences configured${NC}"
    sleep 1
    clear
}

# Section 5: Search & Organization
configure_search_preferences() {
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║          ${BOLD}Step 5: Search & Organization${NC}${PURPLE}                  ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    # Semantic search
    prompt_yes_no "Enable semantic search (AI-powered)?" "y" SEMANTIC_SEARCH
    
    if [ "$SEMANTIC_SEARCH" = true ]; then
        prompt_with_default "Index refresh interval (days)" "7" INDEX_REFRESH_DAYS
        prompt_yes_no "Auto-refresh index before searches?" "y" AUTO_REFRESH_INDEX
    fi
    
    # Organization
    prompt_yes_no "Auto-organize notes by date?" "y" AUTO_ORGANIZE
    prompt_yes_no "Create automatic backlinks?" "y" AUTO_BACKLINKS
    
    echo ""
    echo -e "${GREEN}✓ Search preferences configured${NC}"
    sleep 1
    clear
}

# Section 6: Advanced Features
configure_advanced() {
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║           ${BOLD}Step 6: Advanced Features${NC}${PURPLE}                     ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    # Git integration
    prompt_yes_no "Enable Git version control?" "y" GIT_ENABLED
    
    if [ "$GIT_ENABLED" = true ]; then
        prompt_yes_no "Auto-commit changes daily?" "y" GIT_AUTO_COMMIT
    fi
    
    # Notifications
    prompt_yes_no "Enable system notifications?" "n" NOTIFICATIONS
    
    # Analytics
    prompt_yes_no "Track note-taking statistics?" "y" ANALYTICS
    
    # Experimental
    prompt_yes_no "Enable experimental features?" "n" EXPERIMENTAL
    
    echo ""
    echo -e "${GREEN}✓ Advanced features configured${NC}"
    sleep 1
    clear
}

# Function to save configuration
save_configuration() {
    echo -e "${BLUE}💾 Saving your preferences...${NC}"
    
    # Create Config directory if it doesn't exist
    mkdir -p Config
    
    # Write YAML configuration
    cat > "$PREFS_FILE" << EOF
# Second Brain User Preferences
# Generated by Setup Wizard on $(date)

# Personal Information
user:
  name: "$USER_NAME"
  email: "$USER_EMAIL"
  brain_name: "$BRAIN_NAME"

# Work & Productivity
work:
  default_area: "$DEFAULT_AREA"
  start_time: "$WORK_START"
  end_time: "$WORK_END"
  auto_daily_notes: $AUTO_DAILY_NOTES
  daily_note_time: "${DAILY_NOTE_TIME:-08:00}"

# Reviews & Planning
reviews:
  weekly:
    enabled: true
    day: "$WEEKLY_REVIEW_DAY"
    time: "$WEEKLY_REVIEW_TIME"
  monthly:
    enabled: $MONTHLY_REVIEW
    day: ${MONTHLY_REVIEW_DAY:-1}

# Note-Taking
notes:
  editor: "$EDITOR_CMD"
  daily_prompts: $DAILY_PROMPTS
  gratitude_section: $GRATITUDE_SECTION
  mood_tracking: $MOOD_TRACKING
  tag_style: "$TAG_STYLE"

# Search & Organization
search:
  semantic_enabled: $SEMANTIC_SEARCH
  index_refresh_days: ${INDEX_REFRESH_DAYS:-7}
  auto_refresh: ${AUTO_REFRESH_INDEX:-true}
  auto_organize: $AUTO_ORGANIZE
  auto_backlinks: $AUTO_BACKLINKS

# Advanced Features
advanced:
  git_enabled: $GIT_ENABLED
  git_auto_commit: ${GIT_AUTO_COMMIT:-false}
  notifications: $NOTIFICATIONS
  analytics: $ANALYTICS
  experimental: $EXPERIMENTAL

# Metadata
metadata:
  version: "1.0"
  created: "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
  wizard_completed: true
EOF
    
    echo -e "${GREEN}✓ Configuration saved to $PREFS_FILE${NC}"
}

# Function to show summary
show_summary() {
    clear
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║                ${BOLD}Configuration Summary${NC}${PURPLE}                     ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${BOLD}Personal Information:${NC}"
    echo -e "  Name: ${GREEN}$USER_NAME${NC}"
    echo -e "  Second Brain: ${GREEN}$BRAIN_NAME${NC}"
    echo ""
    
    echo -e "${BOLD}Work & Productivity:${NC}"
    echo -e "  Primary Area: ${GREEN}$DEFAULT_AREA${NC}"
    echo -e "  Work Hours: ${GREEN}$WORK_START - $WORK_END${NC}"
    echo -e "  Auto Daily Notes: ${GREEN}$AUTO_DAILY_NOTES${NC}"
    echo ""
    
    echo -e "${BOLD}Reviews:${NC}"
    echo -e "  Weekly Review: ${GREEN}$WEEKLY_REVIEW_DAY at $WEEKLY_REVIEW_TIME${NC}"
    echo -e "  Monthly Review: ${GREEN}$MONTHLY_REVIEW${NC}"
    echo ""
    
    echo -e "${BOLD}Note-Taking:${NC}"
    echo -e "  Editor: ${GREEN}$PREFERRED_EDITOR${NC}"
    echo -e "  Daily Prompts: ${GREEN}$DAILY_PROMPTS${NC}"
    echo -e "  Tag Style: ${GREEN}$TAG_STYLE${NC}"
    echo ""
    
    echo -e "${BOLD}Search & Organization:${NC}"
    echo -e "  Semantic Search: ${GREEN}$SEMANTIC_SEARCH${NC}"
    if [ "$SEMANTIC_SEARCH" = true ]; then
        echo -e "  Auto-refresh: ${GREEN}$AUTO_REFRESH_INDEX${NC} (every $INDEX_REFRESH_DAYS days)"
    fi
    echo ""
    
    echo -e "${BOLD}Advanced:${NC}"
    echo -e "  Git Integration: ${GREEN}$GIT_ENABLED${NC}"
    echo -e "  Analytics: ${GREEN}$ANALYTICS${NC}"
    echo ""
}

# Function to apply configuration
apply_configuration() {
    echo -e "${BLUE}🔧 Applying configuration...${NC}"
    echo ""
    
    # Update index config if semantic search enabled
    if [ "$SEMANTIC_SEARCH" = true ]; then
        if [ -f "Config/index_config.yaml" ]; then
            echo -e "${CYAN}  • Updating index refresh settings...${NC}"
            # Update the max_age_days setting
            sed -i.bak "s/max_age_days: .*/max_age_days: $INDEX_REFRESH_DAYS/" Config/index_config.yaml 2>/dev/null || true
        fi
    fi
    
    # Set default editor in environment
    if [ -n "$EDITOR_CMD" ]; then
        echo -e "${CYAN}  • Setting default editor...${NC}"
        export EDITOR="$EDITOR_CMD"
    fi
    
    # Initialize Git if enabled
    if [ "$GIT_ENABLED" = true ] && [ ! -d ".git" ]; then
        echo -e "${CYAN}  • Initializing Git repository...${NC}"
        git init >/dev/null 2>&1 || true
        git add . >/dev/null 2>&1 || true
        git commit -m "Initial Second Brain setup" >/dev/null 2>&1 || true
    fi
    
    # Build semantic index if enabled
    if [ "$SEMANTIC_SEARCH" = true ]; then
        echo -e "${CYAN}  • Building semantic search index...${NC}"
        if command -v python3 >/dev/null 2>&1 && [ -f "Scripts/semantic_search.py" ]; then
            python3 Scripts/semantic_search.py --build >/dev/null 2>&1 &
            echo -e "${YELLOW}    (running in background)${NC}"
        fi
    fi
    
    echo ""
    echo -e "${GREEN}✓ Configuration applied${NC}"
}

# Function to show next steps
show_next_steps() {
    echo ""
    echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║                   ${BOLD}Setup Complete!${NC}${PURPLE}                        ║${NC}"
    echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${GREEN}🎉 Your Second Brain is ready!${NC}"
    echo ""
    echo -e "${BOLD}Quick Start Guide:${NC}"
    echo ""
    echo -e "${CYAN}1. Create your first note:${NC}"
    echo -e "   ${YELLOW}./Scripts/create_note.sh \"My First Note\" \"$DEFAULT_AREA\"${NC}"
    echo ""
    echo -e "${CYAN}2. Start a daily note:${NC}"
    echo -e "   ${YELLOW}./Scripts/daily_note.sh${NC}"
    echo ""
    if [ "$SEMANTIC_SEARCH" = true ]; then
        echo -e "${CYAN}3. Search your notes:${NC}"
        echo -e "   ${YELLOW}./Scripts/search.sh -s \"productivity tips\"${NC}"
        echo ""
    fi
    echo -e "${CYAN}4. Run weekly review (${WEEKLY_REVIEW_DAY}s):${NC}"
    echo -e "   ${YELLOW}./Scripts/weekly_review.sh${NC}"
    echo ""
    echo -e "${CYAN}5. Check your configuration:${NC}"
    echo -e "   ${YELLOW}cat $PREFS_FILE${NC}"
    echo ""
    echo -e "${BOLD}Useful Commands:${NC}"
    echo -e "  • ${CYAN}Check dependencies:${NC} ./Scripts/check_dependencies.sh"
    echo -e "  • ${CYAN}Re-run wizard:${NC} ./Scripts/setup_wizard.sh"
    echo -e "  • ${CYAN}View help:${NC} ./Scripts/search.sh --help"
    echo ""
    echo -e "${GREEN}Happy note-taking! 🧠✨${NC}"
    echo ""
}

# Main wizard flow
main() {
    # Check if already configured
    if [ -f "$PREFS_FILE" ]; then
        echo -e "${YELLOW}⚠️  Configuration already exists at $PREFS_FILE${NC}"
        echo ""
        prompt_yes_no "Do you want to reconfigure?" "n" RECONFIGURE
        
        if [ "$RECONFIGURE" = false ]; then
            echo -e "${BLUE}Using existing configuration.${NC}"
            echo -e "${YELLOW}To reconfigure, delete $PREFS_FILE and run this wizard again.${NC}"
            exit 0
        fi
        clear
    fi
    
    # Run wizard
    show_welcome
    configure_personal_info
    configure_work_preferences
    configure_review_preferences
    configure_note_preferences
    configure_search_preferences
    configure_advanced
    
    # Show summary and confirm
    show_summary
    echo -e "${YELLOW}Is this configuration correct?${NC}"
    prompt_yes_no "Proceed with setup?" "y" CONFIRM
    
    if [ "$CONFIRM" = false ]; then
        echo -e "${RED}Setup cancelled.${NC}"
        echo -e "${YELLOW}Run ./Scripts/setup_wizard.sh again to reconfigure.${NC}"
        exit 1
    fi
    
    clear
    
    # Save and apply
    save_configuration
    apply_configuration
    show_next_steps
}

# Run the wizard
main "$@"
