#!/bin/bash

# Error Handling Utilities for Second Brain Bash Scripts
# Provides consistent error handling and logging across all scripts

# Configuration
LOG_DIR="logs"
BASH_LOG_FILE="$LOG_DIR/bash_scripts.log"
ERROR_LOG_FILE="$LOG_DIR/bash_errors.log"
MAX_LOG_LINES=10000

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to initialize logging
init_logging() {
    mkdir -p "$LOG_DIR"
    
    # Rotate logs if too large
    if [ -f "$BASH_LOG_FILE" ]; then
        local line_count=$(wc -l < "$BASH_LOG_FILE")
        if [ "$line_count" -gt "$MAX_LOG_LINES" ]; then
            mv "$BASH_LOG_FILE" "$BASH_LOG_FILE.old"
        fi
    fi
}

# Function to log message
log_message() {
    local level="$1"
    local message="$2"
    local timestamp=$(date -u +"%Y-%m-%d %H:%M:%S")
    local script_name=$(basename "${BASH_SOURCE[2]}")
    local line_number="${BASH_LINENO[1]}"
    
    init_logging
    
    # Format: TIMESTAMP | LEVEL | SCRIPT:LINE | MESSAGE
    local log_entry="$timestamp | $level | $script_name:$line_number | $message"
    
    # Log to file
    echo "$log_entry" >> "$BASH_LOG_FILE"
    
    # Log errors to separate file
    if [ "$level" = "ERROR" ] || [ "$level" = "CRITICAL" ]; then
        echo "$log_entry" >> "$ERROR_LOG_FILE"
    fi
}

# Logging functions
log_debug() {
    if [ "${DEBUG_MODE:-false}" = "true" ]; then
        log_message "DEBUG" "$1"
        echo -e "${CYAN}DEBUG: $1${NC}" >&2
    fi
}

log_info() {
    log_message "INFO" "$1"
    if [ "${QUIET_MODE:-false}" != "true" ]; then
        echo -e "${BLUE}INFO: $1${NC}"
    fi
}

log_warning() {
    log_message "WARNING" "$1"
    echo -e "${YELLOW}WARNING: $1${NC}" >&2
}

log_error() {
    log_message "ERROR" "$1"
    echo -e "${RED}ERROR: $1${NC}" >&2
}

log_critical() {
    log_message "CRITICAL" "$1"
    echo -e "${RED}CRITICAL: $1${NC}" >&2
}

log_success() {
    log_message "INFO" "SUCCESS: $1"
    echo -e "${GREEN}✓ $1${NC}"
}

# Function to log script start
log_script_start() {
    local script_name=$(basename "$0")
    local args="$*"
    
    log_message "INFO" "========================================"
    log_message "INFO" "Script: $script_name"
    log_message "INFO" "Arguments: $args"
    log_message "INFO" "Started at: $(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    log_message "INFO" "User: $(whoami)"
    log_message "INFO" "PWD: $(pwd)"
    log_message "INFO" "========================================"
}

# Function to log script completion
log_script_end() {
    local script_name=$(basename "$0")
    local exit_code="${1:-0}"
    
    log_message "INFO" "========================================"
    if [ "$exit_code" -eq 0 ]; then
        log_message "INFO" "Script $script_name completed successfully"
    else
        log_message "ERROR" "Script $script_name failed with exit code $exit_code"
    fi
    log_message "INFO" "Ended at: $(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    log_message "INFO" "========================================"
}

# Error handler function
handle_error() {
    local exit_code=$?
    local line_number=$1
    local command="$2"
    local script_name=$(basename "${BASH_SOURCE[1]}")
    
    if [ $exit_code -ne 0 ]; then
        log_error "Command failed in $script_name:$line_number with exit code $exit_code"
        log_error "Failed command: $command"
        
        echo -e "${RED}╔════════════════════════════════════════════════════════╗${NC}"
        echo -e "${RED}║                    ERROR OCCURRED                      ║${NC}"
        echo -e "${RED}╚════════════════════════════════════════════════════════╝${NC}"
        echo -e "${RED}Script: $script_name${NC}"
        echo -e "${RED}Line: $line_number${NC}"
        echo -e "${RED}Exit Code: $exit_code${NC}"
        echo -e "${RED}Command: $command${NC}"
        echo ""
        echo -e "${YELLOW}💡 Check logs at: $ERROR_LOG_FILE${NC}"
        echo -e "${YELLOW}💡 Run with DEBUG_MODE=true for more details${NC}"
        echo ""
    fi
}

# Trap errors
trap_errors() {
    set -eE
    trap 'handle_error ${LINENO} "$BASH_COMMAND"' ERR
}

# Function to check command success
check_success() {
    local exit_code=$?
    local operation="$1"
    
    if [ $exit_code -eq 0 ]; then
        log_success "$operation"
        return 0
    else
        log_error "$operation failed with exit code $exit_code"
        return $exit_code
    fi
}

# Function to assert condition
assert() {
    local condition="$1"
    local error_message="$2"
    
    if ! eval "$condition"; then
        log_error "Assertion failed: $error_message"
        echo -e "${RED}Assertion failed: $error_message${NC}" >&2
        return 1
    fi
    return 0
}

# Function to require command
require_command() {
    local cmd="$1"
    local error_msg="${2:-Command '$cmd' is required but not found}"
    
    if ! command -v "$cmd" >/dev/null 2>&1; then
        log_error "$error_msg"
        echo -e "${RED}$error_msg${NC}" >&2
        return 1
    fi
    return 0
}

# Function to require file
require_file() {
    local file="$1"
    local error_msg="${2:-Required file not found: $file}"
    
    if [ ! -f "$file" ]; then
        log_error "$error_msg"
        echo -e "${RED}$error_msg${NC}" >&2
        return 1
    fi
    return 0
}

# Function to require directory
require_directory() {
    local dir="$1"
    local error_msg="${2:-Required directory not found: $dir}"
    
    if [ ! -d "$dir" ]; then
        log_error "$error_msg"
        echo -e "${RED}$error_msg${NC}" >&2
        return 1
    fi
    return 0
}

# Function to show error summary
show_error_summary() {
    if [ -f "$ERROR_LOG_FILE" ]; then
        local error_count=$(wc -l < "$ERROR_LOG_FILE")
        
        if [ "$error_count" -gt 0 ]; then
            echo -e "${YELLOW}⚠️  $error_count errors logged${NC}"
            echo -e "${YELLOW}View with: python3 Scripts/logger.py --view --errors${NC}"
        fi
    fi
}

# Function to view recent logs
view_bash_logs() {
    local lines="${1:-50}"
    
    if [ -f "$BASH_LOG_FILE" ]; then
        echo -e "${BLUE}📋 Recent Bash Script Logs (last $lines lines):${NC}"
        echo ""
        tail -n "$lines" "$BASH_LOG_FILE" | while IFS= read -r line; do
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
    else
        echo -e "${YELLOW}No logs found at $BASH_LOG_FILE${NC}"
    fi
}

# Function to clear logs
clear_logs() {
    if [ -f "$BASH_LOG_FILE" ]; then
        rm "$BASH_LOG_FILE"
        log_info "Cleared main log file"
    fi
    
    if [ -f "$ERROR_LOG_FILE" ]; then
        rm "$ERROR_LOG_FILE"
        log_info "Cleared error log file"
    fi
    
    echo -e "${GREEN}✓ Logs cleared${NC}"
}

# If script is called directly
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
    case "${1:-help}" in
        "view")
            view_bash_logs "${2:-50}"
            ;;
        "clear")
            clear_logs
            ;;
        "errors")
            if [ -f "$ERROR_LOG_FILE" ]; then
                cat "$ERROR_LOG_FILE"
            else
                echo "No error log found"
            fi
            ;;
        *)
            echo "Usage: $0 {view|clear|errors} [lines]"
            echo ""
            echo "Commands:"
            echo "  view [N]    View last N lines of logs (default: 50)"
            echo "  clear       Clear all logs"
            echo "  errors      Show error log"
            ;;
    esac
fi
