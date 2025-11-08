#!/bin/bash

# Log Viewer for Second Brain
# View and analyze log files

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
LOG_DIR="logs"
PYTHON_LOG="$LOG_DIR/second_brain.log"
ERROR_LOG="$LOG_DIR/errors.log"
BASH_LOG="$LOG_DIR/bash_scripts.log"
BASH_ERROR_LOG="$LOG_DIR/bash_errors.log"

# Function to show usage
show_usage() {
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  view [N]        View last N lines of main log (default: 50)"
    echo "  errors [N]      View last N lines of error log"
    echo "  bash [N]        View last N lines of bash script log"
    echo "  all [N]         View all logs"
    echo "  tail            Follow logs in real-time"
    echo "  search PATTERN  Search logs for pattern"
    echo "  stats           Show log statistics"
    echo "  clear           Clear all logs"
    echo "  help            Show this help message"
    echo ""
    echo "Options:"
    echo "  --level LEVEL   Filter by log level (INFO, WARNING, ERROR)"
    echo "  --today         Show only today's logs"
    echo "  --script NAME   Filter by script name"
    echo ""
    echo "Examples:"
    echo "  $0 view 100              # View last 100 lines"
    echo "  $0 errors                # View error log"
    echo "  $0 search \"semantic\"     # Search for 'semantic' in logs"
    echo "  $0 tail                  # Follow logs in real-time"
}

# Function to view log file
view_log() {
    local log_file="$1"
    local lines="${2:-50}"
    local level_filter="$3"
    local script_filter="$4"
    local today_filter="${5:-false}"
    
    if [ ! -f "$log_file" ]; then
        echo -e "${YELLOW}Log file not found: $log_file${NC}"
        return
    fi
    
    echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║  Log: $(basename "$log_file")${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    local log_content
    log_content=$(tail -n "$lines" "$log_file")
    
    # Apply filters
    if [ -n "$level_filter" ]; then
        log_content=$(echo "$log_content" | grep "$level_filter")
    fi
    
    if [ -n "$script_filter" ]; then
        log_content=$(echo "$log_content" | grep "$script_filter")
    fi
    
    if [ "$today_filter" = "true" ]; then
        local today=$(date +"%Y-%m-%d")
        log_content=$(echo "$log_content" | grep "$today")
    fi
    
    # Color code output
    echo "$log_content" | while IFS= read -r line; do
        if echo "$line" | grep -q "ERROR\|CRITICAL"; then
            echo -e "${RED}$line${NC}"
        elif echo "$line" | grep -q "WARNING"; then
            echo -e "${YELLOW}$line${NC}"
        elif echo "$line" | grep -q "INFO"; then
            echo -e "${BLUE}$line${NC}"
        elif echo "$line" | grep -q "DEBUG"; then
            echo -e "${CYAN}$line${NC}"
        else
            echo "$line"
        fi
    done
    
    echo ""
}

# Function to tail logs
tail_logs() {
    local log_file="${1:-$PYTHON_LOG}"
    
    if [ ! -f "$log_file" ]; then
        echo -e "${YELLOW}Log file not found: $log_file${NC}"
        echo -e "${YELLOW}Waiting for logs to be created...${NC}"
    fi
    
    echo -e "${BLUE}📋 Following log: $(basename "$log_file")${NC}"
    echo -e "${CYAN}Press Ctrl+C to stop${NC}"
    echo ""
    
    tail -f "$log_file" 2>/dev/null | while IFS= read -r line; do
        if echo "$line" | grep -q "ERROR\|CRITICAL"; then
            echo -e "${RED}$line${NC}"
        elif echo "$line" | grep -q "WARNING"; then
            echo -e "${YELLOW}$line${NC}"
        elif echo "$line" | grep -q "INFO"; then
            echo -e "${BLUE}$line${NC}"
        else
            echo "$line"
        fi
    done
}

# Function to search logs
search_logs() {
    local pattern="$1"
    
    echo -e "${BLUE}🔍 Searching logs for: '$pattern'${NC}"
    echo ""
    
    local found=false
    
    for log_file in "$PYTHON_LOG" "$ERROR_LOG" "$BASH_LOG" "$BASH_ERROR_LOG"; do
        if [ -f "$log_file" ]; then
            local results=$(grep -i "$pattern" "$log_file" 2>/dev/null || true)
            
            if [ -n "$results" ]; then
                found=true
                echo -e "${PURPLE}📄 $(basename "$log_file"):${NC}"
                echo "$results" | while IFS= read -r line; do
                    if echo "$line" | grep -q "ERROR\|CRITICAL"; then
                        echo -e "${RED}  $line${NC}"
                    elif echo "$line" | grep -q "WARNING"; then
                        echo -e "${YELLOW}  $line${NC}"
                    else
                        echo -e "${CYAN}  $line${NC}"
                    fi
                done
                echo ""
            fi
        fi
    done
    
    if [ "$found" = false ]; then
        echo -e "${YELLOW}No matches found for '$pattern'${NC}"
    fi
}

# Function to show log statistics
show_stats() {
    echo -e "${PURPLE}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║                   Log Statistics                          ║${NC}"
    echo -e "${PURPLE}╚════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    for log_file in "$PYTHON_LOG" "$ERROR_LOG" "$BASH_LOG" "$BASH_ERROR_LOG"; do
        if [ -f "$log_file" ]; then
            local name=$(basename "$log_file")
            local size=$(du -h "$log_file" | cut -f1)
            local lines=$(wc -l < "$log_file" | tr -d ' ' | tr -d '\n')
            local errors=$(grep -c "ERROR\|CRITICAL" "$log_file" 2>/dev/null | tr -d '\n' || echo "0")
            local warnings=$(grep -c "WARNING" "$log_file" 2>/dev/null | tr -d '\n' || echo "0")
            
            # Cross-platform date formatting
            if stat -f "%Sm" -t "%Y-%m-%d %H:%M:%S" "$log_file" >/dev/null 2>&1; then
                local last_modified=$(stat -f "%Sm" -t "%Y-%m-%d %H:%M:%S" "$log_file" 2>/dev/null)
            elif stat -c "%y" "$log_file" >/dev/null 2>&1; then
                local last_modified=$(stat -c "%y" "$log_file" 2>/dev/null | cut -d' ' -f1,2 | cut -d'.' -f1)
            else
                local last_modified="Unknown"
            fi
            
            echo -e "${BLUE}📄 $name${NC}"
            echo -e "   Size: ${GREEN}$size${NC}"
            echo -e "   Lines: ${GREEN}$lines${NC}"
            if [ "$errors" -gt 0 ]; then
                echo -e "   Errors: ${RED}$errors${NC}"
            else
                echo -e "   Errors: ${GREEN}0${NC}"
            fi
            if [ "$warnings" -gt 0 ]; then
                echo -e "   Warnings: ${YELLOW}$warnings${NC}"
            else
                echo -e "   Warnings: ${GREEN}0${NC}"
            fi
            echo -e "   Last Modified: ${CYAN}$last_modified${NC}"
            echo ""
        else
            echo -e "${CYAN}📄 $(basename "$log_file") - Not created yet${NC}"
            echo ""
        fi
    done
    
    # Total statistics
    local total_errors=0
    local total_warnings=0
    
    for log_file in "$PYTHON_LOG" "$ERROR_LOG" "$BASH_LOG" "$BASH_ERROR_LOG"; do
        if [ -f "$log_file" ]; then
            local file_errors=$(grep -c "ERROR\|CRITICAL" "$log_file" 2>/dev/null || echo "0")
            local file_warnings=$(grep -c "WARNING" "$log_file" 2>/dev/null || echo "0")
            # Clean up values (remove any whitespace)
            file_errors=$(printf "%d" "$file_errors" 2>/dev/null || echo "0")
            file_warnings=$(printf "%d" "$file_warnings" 2>/dev/null || echo "0")
            total_errors=$((total_errors + file_errors))
            total_warnings=$((total_warnings + file_warnings))
        fi
    done
    
    echo -e "${PURPLE}Summary:${NC}"
    if [ "$total_errors" -gt 0 ]; then
        echo -e "   Total Errors: ${RED}$total_errors${NC}"
    else
        echo -e "   Total Errors: ${GREEN}0${NC}"
    fi
    if [ "$total_warnings" -gt 0 ]; then
        echo -e "   Total Warnings: ${YELLOW}$total_warnings${NC}"
    else
        echo -e "   Total Warnings: ${GREEN}0${NC}"
    fi
}

# Function to clear logs
clear_all_logs() {
    echo -e "${YELLOW}Clearing all logs...${NC}"
    
    local cleared=0
    for log_file in "$PYTHON_LOG" "$ERROR_LOG" "$BASH_LOG" "$BASH_ERROR_LOG"; do
        if [ -f "$log_file" ]; then
            rm "$log_file"
            echo -e "${GREEN}✓ Cleared $(basename "$log_file")${NC}"
            ((cleared++))
        fi
    done
    
    if [ $cleared -eq 0 ]; then
        echo -e "${CYAN}No log files to clear${NC}"
    else
        echo -e "${GREEN}✓ Cleared $cleared log file(s)${NC}"
    fi
}

# Main function
main() {
    local command="${1:-view}"
    local lines="${2:-50}"
    local level_filter=""
    local script_filter=""
    local today_filter=false
    
    # Parse options
    shift || true
    while [[ $# -gt 0 ]]; do
        case $1 in
            --level)
                level_filter="$2"
                shift 2
                ;;
            --script)
                script_filter="$2"
                shift 2
                ;;
            --today)
                today_filter=true
                shift
                ;;
            *)
                lines="$1"
                shift
                ;;
        esac
    done
    
    case "$command" in
        "view")
            view_log "$PYTHON_LOG" "$lines" "$level_filter" "$script_filter" "$today_filter"
            ;;
        "errors")
            echo -e "${RED}📋 Error Log:${NC}"
            echo ""
            view_log "$ERROR_LOG" "$lines" "$level_filter" "$script_filter" "$today_filter"
            ;;
        "bash")
            view_log "$BASH_LOG" "$lines" "$level_filter" "$script_filter" "$today_filter"
            ;;
        "all")
            view_log "$PYTHON_LOG" "$lines" "$level_filter" "$script_filter" "$today_filter"
            view_log "$BASH_LOG" "$lines" "$level_filter" "$script_filter" "$today_filter"
            ;;
        "tail")
            tail_logs "$PYTHON_LOG"
            ;;
        "search")
            search_logs "$lines"
            ;;
        "stats")
            show_stats
            ;;
        "clear")
            clear_all_logs
            ;;
        "help"|"-h"|"--help")
            show_usage
            ;;
        *)
            echo -e "${RED}Unknown command: $command${NC}"
            show_usage
            exit 1
            ;;
    esac
}

# Run if called directly
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
    main "$@"
fi
