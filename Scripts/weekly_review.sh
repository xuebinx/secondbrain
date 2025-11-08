#!/bin/bash

# Weekly Review Script
# Generates weekly reviews and insights from daily notes

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
DAILY_NOTES_DIR="Areas/Personal"
WEEKLY_REVIEWS_DIR="Templates/Reviews"
DATE_FORMAT="%Y-%m-%d"

# Function to get current date
get_date() {
    date +"$DATE_FORMAT"
}

# Function to get week start (Monday)
get_week_start() {
    date -v-monday +"$DATE_FORMAT" 2>/dev/null || date -d "monday this week" +"$DATE_FORMAT"
}

# Function to get week end (Sunday)
get_week_end() {
    date -v-sunday +"$DATE_FORMAT" 2>/dev/null || date -d "sunday this week" +"$DATE_FORMAT"
}

# Function to get week number
get_week_number() {
    date +%U
}

# Function to get year
get_year() {
    date +%Y
}

# Function to check if daily note exists
note_exists() {
    local date="$1"
    local note_file="$DAILY_NOTES_DIR/${date}.md"
    [ -f "$note_file" ]
}

# Function to extract tasks from daily note
extract_tasks() {
    local file="$1"
    local completed_tasks=()
    local incomplete_tasks=()
    
    if [ -f "$file" ]; then
        # Extract completed tasks
        while IFS= read -r line; do
            if [[ "$line" =~ ^-[[:space:]]*\[x\](.+)$ ]]; then
                completed_tasks+=("${BASH_REMATCH[1]}")
            fi
        done < "$file"
        
        # Extract incomplete tasks
        while IFS= read -r line; do
            if [[ "$line" =~ ^-[[:space:]]*\[[[:space:]]\](.+)$ ]]; then
                incomplete_tasks+=("${BASH_REMATCH[1]}")
            fi
        done < "$file"
    fi
    
    echo "COMPLETED:${completed_tasks[*]}"
    echo "INCOMPLETE:${incomplete_tasks[*]}"
}

# Function to extract wins from daily note
extract_wins() {
    local file="$1"
    local wins=()
    
    if [ -f "$file" ]; then
        # Look for wins section
        local in_wins_section=false
        while IFS= read -r line; do
            if [[ "$line" =~ ^##[[:space:]]*🌟[[:space:]]*Wins ]]; then
                in_wins_section=true
                continue
            elif [[ "$line" =~ ^##[[:space:]]* ]] && [ "$in_wins_section" = true ]; then
                in_wins_section=false
                break
            elif [ "$in_wins_section" = true ] && [[ "$line" =~ ^- ]]; then
                wins+=("$line")
            fi
        done < "$file"
    fi
    
    echo "${wins[*]}"
}

# Function to extract learning from daily note
extract_learning() {
    local file="$1"
    local learning=()
    
    if [ -f "$file" ]; then
        # Look for learning section
        local in_learning_section=false
        while IFS= read -r line; do
            if [[ "$line" =~ ^##[[:space:]]*📚[[:space:]]*Learning ]]; then
                in_learning_section=true
                continue
            elif [[ "$line" =~ ^##[[:space:]]* ]] && [ "$in_learning_section" = true ]; then
                in_learning_section=false
                break
            elif [ "$in_learning_section" = true ] && [[ "$line" =~ ^- ]]; then
                learning+=("$line")
            fi
        done < "$file"
    fi
    
    echo "${learning[*]}"
}

# Function to extract mood data from daily note
extract_mood() {
    local file="$1"
    local mood_data=()
    
    if [ -f "$file" ]; then
        # Look for mood section
        local in_mood_section=false
        while IFS= read -r line; do
            if [[ "$line" =~ ^##[[:space:]]*🎭[[:space:]]*Mood ]]; then
                in_mood_section=true
                continue
            elif [[ "$line" =~ ^##[[:space:]]* ]] && [ "$in_mood_section" = true ]; then
                in_mood_section=false
                break
            elif [ "$in_mood_section" = true ] && [[ "$line" =~ ^- ]]; then
                mood_data+=("$line")
            fi
        done < "$file"
    fi
    
    echo "${mood_data[*]}"
}

# Function to calculate weekly statistics
calculate_weekly_stats() {
    local week_start="$1"
    local week_end="$2"
    
    local total_notes=0
    local total_tasks=0
    local completed_tasks=0
    local incomplete_tasks=0
    local total_wins=0
    local total_learning=0
    
    # Generate date range
    local current_date="$week_start"
    while [[ "$current_date" < "$week_end" ]] || [[ "$current_date" == "$week_end" ]]; do
        if note_exists "$current_date"; then
            ((total_notes++))
            
            local note_file="$DAILY_NOTES_DIR/${current_date}.md"
            local task_data=$(extract_tasks "$note_file")
            
            # Parse task data
            local completed=$(echo "$task_data" | grep "COMPLETED:" | cut -d: -f2)
            local incomplete=$(echo "$task_data" | grep "INCOMPLETE:" | cut -d: -f2)
            
            if [ -n "$completed" ]; then
                local completed_count=$(echo "$completed" | wc -w)
                ((completed_tasks += completed_count))
            fi
            
            if [ -n "$incomplete" ]; then
                local incomplete_count=$(echo "$incomplete" | wc -w)
                ((incomplete_tasks += incomplete_count))
            fi
            
            # Count wins and learning
            local wins=$(extract_wins "$note_file")
            local learning=$(extract_learning "$note_file")
            
            if [ -n "$wins" ]; then
                local wins_count=$(echo "$wins" | wc -w)
                ((total_wins += wins_count))
            fi
            
            if [ -n "$learning" ]; then
                local learning_count=$(echo "$learning" | wc -w)
                ((total_learning += learning_count))
            fi
        fi
        
        # Move to next day
        current_date=$(date -j -f "$DATE_FORMAT" -v+1d "$current_date" +"$DATE_FORMAT" 2>/dev/null || date -d "$current_date +1 day" +"$DATE_FORMAT")
    done
    
    total_tasks=$((completed_tasks + incomplete_tasks))
    
    echo "total_notes:$total_notes"
    echo "total_tasks:$total_tasks"
    echo "completed_tasks:$completed_tasks"
    echo "incomplete_tasks:$incomplete_tasks"
    echo "total_wins:$total_wins"
    echo "total_learning:$total_learning"
}

# Function to create weekly review
create_weekly_review() {
    local week_start="$1"
    local week_end="$2"
    local week_number="$3"
    local year="$4"
    local stats="$5"
    
    # Create reviews directory if it doesn't exist
    mkdir -p "$WEEKLY_REVIEWS_DIR"
    
    local review_file="$WEEKLY_REVIEWS_DIR/week_${week_number}_${year}.md"
    local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    
    # Parse stats
    local total_notes=$(echo "$stats" | grep "total_notes:" | cut -d: -f2)
    local total_tasks=$(echo "$stats" | grep "total_tasks:" | cut -d: -f2)
    local completed_tasks=$(echo "$stats" | grep "completed_tasks:" | cut -d: -f2)
    local incomplete_tasks=$(echo "$stats" | grep "incomplete_tasks:" | cut -d: -f2)
    local total_wins=$(echo "$stats" | grep "total_wins:" | cut -d: -f2)
    local total_learning=$(echo "$stats" | grep "total_learning:" | cut -d: -f2)
    
    # Calculate completion rate
    local completion_rate=0
    if [ "$total_tasks" -gt 0 ]; then
        completion_rate=$(( (completed_tasks * 100) / total_tasks ))
    fi
    
    # Create the weekly review
    cat > "$review_file" << EOF
# Weekly Review - Week $week_number, $year

## 📅 Week Overview
- **Period**: $week_start to $week_end
- **Week Number**: $week_number
- **Year**: $year

## 📊 Weekly Statistics
- **Daily Notes Created**: $total_notes/7
- **Total Tasks**: $total_tasks
- **Completed Tasks**: $completed_tasks
- **Incomplete Tasks**: $incomplete_tasks
- **Task Completion Rate**: ${completion_rate}%
- **Total Wins**: $total_wins
- **Learning Items**: $total_learning

## 🎯 Weekly Goals Review
- 

## ✅ Accomplishments
- 

## 🔄 What Didn't Get Done
- 

## 💡 Key Learnings
- 

## 🌟 Highlights & Wins
- 

## 🚧 Challenges & Obstacles
- 

## 🔮 Next Week's Priorities
- 

## 📝 Reflection Questions
- What went well this week?
- What could have gone better?
- What did I learn about myself?
- What am I grateful for?
- How am I feeling about my progress?

## 🔗 Related Notes
- **Previous Week**: [[week_$((week_number-1))_${year}]]
- **Next Week**: [[week_$((week_number+1))_${year}]]

---
*Created: $timestamp*
*Template: weekly_review*
*Tags: #weekly #review #planning #reflection*
EOF

    echo "$review_file"
}

# Function to show weekly insights
show_weekly_insights() {
    local week_start="$1"
    local week_end="$2"
    local stats="$3"
    
    echo -e "${PURPLE}📊 Weekly Insights for $week_start to $week_end:${NC}"
    echo ""
    
    # Parse stats
    local total_notes=$(echo "$stats" | grep "total_notes:" | cut -d: -f2)
    local total_tasks=$(echo "$stats" | grep "total_tasks:" | cut -d: -f2)
    local completed_tasks=$(echo "$stats" | grep "completed_tasks:" | cut -d: -f2)
    local total_wins=$(echo "$stats" | grep "total_wins:" | cut -d: -f2)
    local total_learning=$(echo "$stats" | grep "total_learning:" | cut -d: -f2)
    
    # Calculate completion rate
    local completion_rate=0
    if [ "$total_tasks" -gt 0 ]; then
        completion_rate=$(( (completed_tasks * 100) / total_tasks ))
    fi
    
    echo -e "${BLUE}📝 Note Taking:${NC}"
    echo -e "   Created $total_notes out of 7 daily notes"
    if [ "$total_notes" -eq 7 ]; then
        echo -e "   🎉 Perfect! You documented every day this week"
    elif [ "$total_notes" -ge 5 ]; then
        echo -e "   👍 Good consistency! You documented most days"
    else
        echo -e "   💡 Consider improving your daily note habit"
    fi
    
    echo ""
    echo -e "${BLUE}✅ Task Management:${NC}"
    echo -e "   Completed $completed_tasks out of $total_tasks tasks (${completion_rate}%)"
    if [ "$completion_rate" -ge 80 ]; then
        echo -e "   🚀 Excellent productivity! You're crushing your goals"
    elif [ "$completion_rate" -ge 60 ]; then
        echo -e "   👍 Good progress! You're making steady headway"
    else
        echo -e "   💪 Room for improvement - consider breaking tasks into smaller pieces"
    fi
    
    echo ""
    echo -e "${BLUE}🌟 Wins & Learning:${NC}"
    echo -e "   Celebrated $total_wins wins this week"
    echo -e "   Captured $total_learning learning moments"
    
    echo ""
    echo -e "${YELLOW}💡 Tips for next week:${NC}"
    if [ "$total_notes" -lt 7 ]; then
        echo -e "   📝 Set a daily reminder to create your daily note"
    fi
    if [ "$completion_rate" -lt 80 ]; then
        echo -e "   🎯 Focus on your top 3 priorities each day"
    fi
    if [ "$total_wins" -lt 3 ]; then
        echo -e "   🎉 Celebrate small wins - they add up!"
    fi
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -w, --week WEEK     Generate review for specific week number (0-52)"
    echo "  -y, --year YEAR     Generate review for specific year (default: current)"
    echo "  -d, --date DATE     Generate review for week containing date (YYYY-MM-DD)"
    echo "  -i, --insights      Show weekly insights only"
    echo "  -h, --help          Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                    # Generate review for current week"
    echo "  $0 -w 25             # Generate review for week 25 of current year"
    echo "  $0 -w 25 -y 2023     # Generate review for week 25 of 2023"
    echo "  $0 -d 2024-01-15     # Generate review for week containing Jan 15, 2024"
    echo "  $0 -i                # Show insights for current week"
}

# Main script
main() {
    local target_week=""
    local target_year=""
    local target_date=""
    local show_insights_only=false
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -w|--week)
                target_week="$2"
                shift 2
                ;;
            -y|--year)
                target_year="$2"
                shift 2
                ;;
            -d|--date)
                target_date="$2"
                shift 2
                ;;
            -i|--insights)
                show_insights_only=true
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
    
    # Determine target week and year
    if [ -n "$target_date" ]; then
        # Calculate week from date
        target_year=$(date -j -f "$DATE_FORMAT" "$target_date" +%Y 2>/dev/null || date -d "$target_date" +%Y)
        target_week=$(date -j -f "$DATE_FORMAT" "$target_date" +%U 2>/dev/null || date -d "$target_date" +%U)
    else
        # Use current week and year
        if [ -z "$target_year" ]; then
            target_year=$(get_year)
        fi
        if [ -z "$target_week" ]; then
            target_week=$(get_week_number)
        fi
    fi
    
    # Validate inputs
    if ! [[ "$target_week" =~ ^[0-9]+$ ]] || [ "$target_week" -lt 0 ] || [ "$target_week" -gt 52 ]; then
        echo -e "${RED}Error: Invalid week number. Must be 0-52${NC}"
        exit 1
    fi
    
    if ! [[ "$target_year" =~ ^[0-9]{4}$ ]]; then
        echo -e "${RED}Error: Invalid year format. Use YYYY${NC}"
        exit 1
    fi
    
    # Calculate week start and end dates
    local week_start=$(date -j -f "%Y-%m-%d" "$target_year-01-01" -v+"$((target_week * 7))d" -v-monday +"$DATE_FORMAT" 2>/dev/null || date -d "$target_year-01-01 + $((target_week * 7)) days" -d "monday this week" +"$DATE_FORMAT")
    local week_end=$(date -j -f "$DATE_FORMAT" "$week_start" -v+6d +"$DATE_FORMAT" 2>/dev/null || date -d "$week_start + 6 days" +"$DATE_FORMAT")
    
    echo -e "${GREEN}🧠 Generating weekly review for Week $target_week, $target_year${NC}"
    echo -e "${BLUE}📅 Period: $week_start to $week_end${NC}"
    
    # Calculate weekly statistics
    local stats=$(calculate_weekly_stats "$week_start" "$week_end")
    
    # Show insights if requested
    if [ "$show_insights_only" = true ]; then
        show_weekly_insights "$week_start" "$week_end" "$stats"
        exit 0
    fi
    
    # Create weekly review
    local review_file=$(create_weekly_review "$week_start" "$week_end" "$target_week" "$target_year" "$stats")
    
    # Success message
    echo -e "${GREEN}✅ Weekly review created successfully!${NC}"
    echo -e "${BLUE}📁 Location: $review_file${NC}"
    echo -e "${BLUE}📅 Week: $target_week, $target_year${NC}"
    
    # Show insights
    echo ""
    show_weekly_insights "$week_start" "$week_end" "$stats"
    
    # Open file in default editor if available
    if command -v code >/dev/null 2>&1; then
        echo -e "${YELLOW}Opening in VS Code...${NC}"
        code "$review_file"
    elif command -v open >/dev/null 2>&1; then
        # macOS
        echo -e "${YELLOW}Opening with default application...${NC}"
        open "$review_file"
    elif command -v xdg-open >/dev/null 2>&1; then
        # Linux
        echo -e "${YELLOW}Opening with default application...${NC}"
        xdg-open "$review_file"
    elif [ -n "$EDITOR" ]; then
        # Use system EDITOR variable
        echo -e "${YELLOW}Opening with $EDITOR...${NC}"
        $EDITOR "$review_file"
    elif command -v nano >/dev/null 2>&1; then
        # Fallback to nano
        echo -e "${YELLOW}Opening with nano...${NC}"
        nano "$review_file"
    elif command -v vim >/dev/null 2>&1; then
        # Fallback to vim
        echo -e "${YELLOW}Opening with vim...${NC}"
        vim "$review_file"
    fi
    
    echo ""
    echo -e "${GREEN}🎉 Happy reviewing!${NC}"
}

# Run main function
main "$@"
