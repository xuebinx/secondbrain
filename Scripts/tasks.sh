#!/bin/bash

# Task Management Script
# Provides easy access to task management features

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to show usage
show_usage() {
    echo "Task Management System"
    echo "====================="
    echo ""
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  list                    List all tasks (default)"
    echo "  stats                   Show task statistics"
    echo "  overdue                 Show overdue tasks"
    echo "  high-priority           Show high priority tasks"
    echo "  search <query>          Search tasks"
    echo "  area <area>             Show tasks for specific area"
    echo "  status <status>         Filter by status (pending/completed)"
    echo "  priority <priority>     Filter by priority (High/Medium/Low)"
    echo ""
    echo "Options:"
    echo "  --format table          Show in table format"
    echo "  --output <file>         Save output to file"
    echo "  --help                  Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                      # List all tasks"
    echo "  $0 stats               # Show statistics"
    echo "  $0 overdue             # Show overdue tasks"
    echo "  $0 search 'meeting'    # Search for tasks containing 'meeting'"
    echo "  $0 area Work           # Show all Work area tasks"
    echo "  $0 status pending      # Show only pending tasks"
    echo "  $0 priority High       # Show only high priority tasks"
    echo "  $0 --format table      # Show in table format"
}

# Function to run task manager
run_task_manager() {
    local args=("$@")
    python3 Scripts/task_manager.py "${args[@]}"
}

# Main script
main() {
    # Check if help is requested
    if [[ "$1" == "--help" || "$1" == "-h" ]]; then
        show_usage
        exit 0
    fi
    
    # Default command
    local command="list"
    local task_args=()
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            list|stats|overdue|high-priority)
                command="$1"
                shift
                ;;
            search)
                command="search"
                if [[ -n "$2" ]]; then
                    task_args+=("--search" "$2")
                    shift 2
                else
                    echo -e "${RED}Error: search requires a query${NC}"
                    exit 1
                fi
                ;;
            area)
                command="area"
                if [[ -n "$2" ]]; then
                    task_args+=("--area" "$2")
                    shift 2
                else
                    echo -e "${RED}Error: area requires a name${NC}"
                    exit 1
                fi
                ;;
            status)
                command="status"
                if [[ -n "$2" ]]; then
                    task_args+=("--status" "$2")
                    shift 2
                else
                    echo -e "${RED}Error: status requires pending or completed${NC}"
                    exit 1
                fi
                ;;
            priority)
                command="priority"
                if [[ -n "$2" ]]; then
                    task_args+=("--priority" "$2")
                    shift 2
                else
                    echo -e "${RED}Error: priority requires High, Medium, or Low${NC}"
                    exit 1
                fi
                ;;
            --format)
                task_args+=("--format" "$2")
                shift 2
                ;;
            --output)
                task_args+=("--output" "$2")
                shift 2
                ;;
            *)
                echo -e "${RED}Unknown option: $1${NC}"
                show_usage
                exit 1
                ;;
        esac
    done
    
    # Add command-specific arguments
    case $command in
        "stats")
            task_args+=("--stats")
            ;;
        "overdue")
            task_args+=("--overdue")
            ;;
        "high-priority")
            task_args+=("--high-priority")
            ;;
        "list")
            # No additional args needed
            ;;
        "search"|"area"|"status"|"priority")
            # Args already added above
            ;;
    esac
    
    echo -e "${GREEN}📋 Second Brain - Task Management${NC}"
    echo -e "${BLUE}=================================${NC}"
    
    # Run the task manager
    run_task_manager "${task_args[@]}"
    
    echo -e "${GREEN}✅ Done!${NC}"
}

# Run main function
main "$@"
