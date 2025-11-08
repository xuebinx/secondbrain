# 📝 Logging & Error Handling Guide

## Overview

Second Brain now includes comprehensive logging and error handling across all Python and Bash scripts, providing better debugging, reliability, and troubleshooting capabilities.

## 🎯 Key Features

- ✅ **Centralized Logging**: All scripts log to common location
- ✅ **Multiple Log Levels**: DEBUG, INFO, WARNING, ERROR, CRITICAL
- ✅ **Rotating Log Files**: Automatic log rotation to prevent disk fill
- ✅ **Error Isolation**: Errors logged separately for easy troubleshooting
- ✅ **Cross-Script Logging**: Python and Bash scripts both supported
- ✅ **Color-Coded Output**: Easy visual scanning of log levels
- ✅ **Stack Traces**: Full exception details for debugging
- ✅ **Log Viewer**: Built-in tools to view and analyze logs

## 📁 Log File Structure

```
logs/
├── second_brain.log        # Main Python log (all levels)
├── errors.log              # Python errors only
├── bash_scripts.log        # Bash script execution log
└── bash_errors.log         # Bash script errors only
```

### Log Rotation
- **Max Size**: 10MB per file
- **Backup Count**: 5 rotated files kept
- **Automatic**: Rotation happens automatically when size exceeded

## 🚀 Quick Start

### View Logs

```bash
# View main log (last 50 lines)
./Scripts/view_logs.sh view

# View error log
./Scripts/view_logs.sh errors

# View bash script logs
./Scripts/view_logs.sh bash

# View all logs
./Scripts/view_logs.sh all

# Show log statistics
./Scripts/view_logs.sh stats
```

### Python Logging

```bash
# View Python logs
python3 Scripts/logger.py --view

# View errors only
python3 Scripts/logger.py --view --errors

# Test logging system
python3 Scripts/logger.py --test
```

### Search Logs

```bash
# Search for specific pattern
./Scripts/view_logs.sh search "semantic"

# Search for errors
./Scripts/view_logs.sh search "ERROR"
```

### Follow Logs in Real-Time

```bash
# Tail logs (like tail -f)
./Scripts/view_logs.sh tail
```

## 🐍 Python Logging API

### Basic Usage

```python
from Scripts.logger import get_logger

# Create logger
logger = get_logger("MyScript")

# Log messages
logger.debug("Detailed debug information")
logger.info("General information")
logger.warning("Warning message")
logger.error("Error message")
logger.critical("Critical error")

# Log exception with traceback
try:
    risky_operation()
except Exception as e:
    logger.exception(f"Operation failed: {e}")
```

### Advanced Usage

#### Using Decorators

```python
from Scripts.logger import get_logger, log_execution, handle_errors

logger = get_logger("MyScript")

@log_execution(logger)
def my_function(arg1, arg2):
    """Function execution is automatically logged"""
    return arg1 + arg2

@handle_errors(logger, reraise=False, default_return=None)
def risky_function():
    """Errors are caught and logged automatically"""
    # Your code here
    pass
```

#### Using Context Managers

```python
from Scripts.logger import get_logger, ErrorContext

logger = get_logger("MyScript")

with ErrorContext("Building embeddings", logger):
    # Operation is logged with timing
    build_embeddings()
    # Errors are automatically caught and logged
```

### Log Levels

| Level | When to Use | Example |
|-------|-------------|---------|
| **DEBUG** | Detailed diagnostic info | Variable values, loop iterations |
| **INFO** | General informational messages | Operation started/completed |
| **WARNING** | Warning about potential issues | Deprecated features, fallback modes |
| **ERROR** | Error occurred but recoverable | File not found, API failure |
| **CRITICAL** | Serious error, may exit | System failure, fatal errors |

## 🔧 Bash Error Handling

### Source Error Handler

```bash
#!/bin/bash

# Source error handler at script start
if [ -f "Scripts/error_handler.sh" ]; then
    source Scripts/error_handler.sh
    trap_errors
    log_script_start "$@"
fi

# Your script code here

# Log completion at end
if [ -f "Scripts/error_handler.sh" ]; then
    log_script_end $?
fi
```

### Logging Functions

```bash
# Load error handler
source Scripts/error_handler.sh

# Log messages
log_debug "Debug message"
log_info "Information message"
log_warning "Warning message"
log_error "Error message"
log_critical "Critical error"
log_success "Operation completed"

# Require dependencies
require_command "jq" "jq is required for JSON processing"
require_file "config.yaml" "Configuration file not found"
require_directory "Areas" "Areas directory not found"

# Check command success
some_command
check_success "Some operation"

# Assert conditions
assert "[ -f 'file.txt' ]" "File must exist"
```

### Error Trapping

```bash
#!/bin/bash

# Enable error trapping
source Scripts/error_handler.sh
trap_errors  # This will catch all errors automatically

# Now any command that fails will be logged
cp file1.txt file2.txt  # If this fails, error is logged automatically
```

## 📊 Log Format

### Python Log Format

```
TIMESTAMP | LOGGER | LEVEL | FILE:LINE | MESSAGE
```

**Example:**
```
2025-10-17 20:42:25 | SemanticSearch | INFO | semantic_search.py:96 | Model loaded successfully
2025-10-17 20:42:26 | SemanticSearch | ERROR | semantic_search.py:100 | Error loading model: CUDA out of memory
```

### Bash Log Format

```
TIMESTAMP | LEVEL | SCRIPT:LINE | MESSAGE
```

**Example:**
```
2025-10-17 20:45:30 | INFO | search.sh:12 | Script: search.sh
2025-10-17 20:45:31 | ERROR | search.sh:145 | Command failed with exit code 1
```

## 🔍 Log Viewing

### View Last N Lines

```bash
# Last 50 lines (default)
./Scripts/view_logs.sh view

# Last 100 lines
./Scripts/view_logs.sh view 100

# Errors only
./Scripts/view_logs.sh errors 20
```

### Filter by Level

```bash
# Python logs filtered by level
python3 Scripts/logger.py --view --level ERROR

# Bash logs
./Scripts/view_logs.sh view --level ERROR
```

### Filter by Date

```bash
# Today's logs only
./Scripts/view_logs.sh view --today

# Specific date (grep)
./Scripts/view_logs.sh view | grep "2025-10-17"
```

### Filter by Script

```bash
# Logs from specific script
./Scripts/view_logs.sh view --script semantic_search
```

## 📈 Log Statistics

### View Statistics

```bash
# Show comprehensive log stats
./Scripts/view_logs.sh stats
```

**Output:**
```
╔════════════════════════════════════════════════════════════╗
║                   Log Statistics                          ║
╚════════════════════════════════════════════════════════════╝

📄 second_brain.log
   Size: 4.0K
   Lines: 125
   Errors: 2
   Warnings: 3
   Last Modified: 2025-10-17 20:42:25

📄 errors.log
   Size: 1.2K
   Lines: 8
   Errors: 2
   Warnings: 0
   Last Modified: 2025-10-17 20:42:25

Summary:
   Total Errors: 2
   Total Warnings: 3
```

## 🔎 Searching Logs

### Search All Logs

```bash
# Search for pattern
./Scripts/view_logs.sh search "semantic search"

# Search for errors
./Scripts/view_logs.sh search "ERROR"

# Search for specific file
./Scripts/view_logs.sh search "config.yaml"
```

### Using grep

```bash
# Search with grep
grep -r "pattern" logs/

# Search with context
grep -A 5 -B 5 "ERROR" logs/second_brain.log

# Case-insensitive
grep -i "warning" logs/*.log
```

## 🧹 Log Management

### Clear Logs

```bash
# Clear all logs
./Scripts/view_logs.sh clear

# Or using Python
python3 Scripts/logger.py --clear

# Clear specific log
rm logs/second_brain.log
```

### Archive Logs

```bash
# Archive old logs
mkdir -p logs/archive
mv logs/*.log logs/archive/$(date +%Y-%m-%d)/
```

### Log Rotation

```bash
# Manual rotation
mv logs/second_brain.log logs/second_brain.log.1
touch logs/second_brain.log

# Automatic rotation happens at 10MB
```

## 🐛 Debugging with Logs

### Enable Debug Mode

```bash
# For bash scripts
DEBUG_MODE=true ./Scripts/search.sh -s "query"

# For Python scripts (in code)
logger = get_logger("MyScript", level=logging.DEBUG)
```

### Trace Execution Flow

```bash
# View log to see execution flow
./Scripts/view_logs.sh view 100 | grep "Started\|Completed"
```

### Find Error Context

```bash
# View errors with context
grep -A 10 -B 10 "ERROR" logs/second_brain.log
```

### Performance Analysis

```bash
# Find slow operations (with timing)
grep "took.*s" logs/second_brain.log

# Find specific operation timing
grep "build_embeddings.*took" logs/second_brain.log
```

## 🎯 Best Practices

### 1. Log Appropriately

```python
# ✅ Good logging
logger.info("Starting semantic search")
logger.debug(f"Query: {query}, top_k: {top_k}")
logger.info("Search completed successfully")

# ❌ Over-logging
logger.info(f"Iteration {i} of {total}")  # Too verbose for INFO
logger.debug("x = 5")  # Not useful debug info
```

### 2. Include Context

```python
# ✅ Good error message
logger.error(f"Failed to load file: {filepath} - {error}")

# ❌ Poor error message
logger.error("Error occurred")
```

### 3. Use Appropriate Levels

```python
# ✅ Correct levels
logger.debug("Cache hit for query: X")  # Diagnostic info
logger.info("Rebuilt search index")     # Important info
logger.warning("Index is 10 days old")  # Potential issue
logger.error("Failed to save cache")    # Actual error
logger.critical("Cannot initialize")    # Fatal error

# ❌ Incorrect levels
logger.error("Cache hit")  # Not an error
logger.info("System crashed")  # Should be ERROR/CRITICAL
```

### 4. Log Exceptions Properly

```python
# ✅ Good exception logging
try:
    risky_operation()
except Exception as e:
    logger.exception(f"Operation failed: {e}")
    # Includes full stack trace

# ❌ Poor exception logging
try:
    risky_operation()
except Exception as e:
    logger.error(str(e))  # No stack trace
```

### 5. Clean Up Logs Regularly

```bash
# Weekly cleanup
0 2 * * 0 cd /path/to/second-brain && ./Scripts/view_logs.sh clear

# Or archive old logs
find logs/ -name "*.log" -mtime +30 -exec mv {} logs/archive/ \;
```

## 🔒 Security Considerations

### Don't Log Sensitive Data

```python
# ❌ Don't do this
logger.info(f"User password: {password}")
logger.info(f"API key: {api_key}")

# ✅ Do this
logger.info("User authenticated successfully")
logger.info("API call completed")
```

### Log File Permissions

```bash
# Restrict log file access
chmod 600 logs/*.log

# Only owner can read/write
ls -la logs/
# -rw------- 1 user group ... second_brain.log
```

## 📚 Example Use Cases

### Debugging Search Issues

```bash
# 1. Enable debug mode and run search
DEBUG_MODE=true ./Scripts/search.sh -s "test query"

# 2. View logs
./Scripts/view_logs.sh view 100

# 3. Search for error
./Scripts/view_logs.sh search "ERROR"
```

### Monitoring Performance

```bash
# 1. Run operation
python3 Scripts/semantic_search.py --build

# 2. Check timing
grep "took" logs/second_brain.log

# 3. Analyze bottlenecks
grep "build_embeddings" logs/second_brain.log
```

### Troubleshooting Errors

```bash
# 1. Check error summary
./Scripts/view_logs.sh stats

# 2. View recent errors
./Scripts/view_logs.sh errors 20

# 3. Get full context
python3 Scripts/logger.py --view --level ERROR
```

## 🛠️ Advanced Features

### Custom Log Handlers

```python
from Scripts.logger import SecondBrainLogger
import logging

# Create custom logger
logger = SecondBrainLogger(
    name="CustomLogger",
    log_to_file=True,
    log_to_console=True,
    level=logging.DEBUG
)
```

### Conditional Logging

```python
# Log only if condition met
if complex_operation:
    logger.debug("Complex operation details...")
    
# Log with context
with ErrorContext("File processing", logger):
    process_files()
```

### Structured Logging

```python
# Log with extra data
logger.info("Search completed", extra={
    'query': query,
    'results': len(results),
    'duration': duration
})
```

## 📊 Log Analysis

### Find Common Errors

```bash
# Count error types
grep "ERROR" logs/second_brain.log | cut -d'|' -f5 | sort | uniq -c | sort -rn

# Find most common warnings
grep "WARNING" logs/second_brain.log | cut -d'|' -f5 | sort | uniq -c | sort -rn
```

### Performance Metrics

```bash
# Average execution time
grep "took.*s" logs/second_brain.log | grep -oE "[0-9.]+s" | sed 's/s//' | awk '{sum+=$1; count++} END {print sum/count}'

# Slowest operations
grep "took.*s" logs/second_brain.log | sort -k10 -n -r | head -10
```

### Usage Patterns

```bash
# Most used commands
grep "Script:" logs/second_brain.log | cut -d':' -f3 | sort | uniq -c | sort -rn

# Search queries
grep "Searching for:" logs/second_brain.log | cut -d"'" -f2 | sort | uniq -c | sort -rn
```

## 🔧 Troubleshooting

### Logs Not Created

```bash
# Check log directory exists
mkdir -p logs

# Check permissions
ls -la logs/

# Test logging
python3 Scripts/logger.py --test
```

### Logs Too Large

```bash
# Check size
du -sh logs/

# Clear old logs
./Scripts/view_logs.sh clear

# Or compress and archive
tar -czf logs-$(date +%Y%m%d).tar.gz logs/
./Scripts/view_logs.sh clear
```

### Cannot Read Logs

```bash
# Check file permissions
ls -la logs/

# Fix permissions
chmod 644 logs/*.log
```

## 📋 Log Format Reference

### Log Entry Components

```
2025-10-17 20:42:25 | SemanticSearch | INFO | semantic_search.py:96 | Model loaded
└─────┬─────┘   └──────┬──────┘   └─┬─┘   └───────┬───────┘   └──────┬──────┘
  Timestamp        Logger Name    Level    Source Location      Message
```

### Color Coding

| Level | Color | Terminal Code |
|-------|-------|---------------|
| DEBUG | Cyan | `\033[0;36m` |
| INFO | Blue | `\033[0;34m` |
| WARNING | Yellow | `\033[1;33m` |
| ERROR | Red | `\033[0;31m` |
| CRITICAL | Red Bold | `\033[1;31m` |

## 🎓 Best Practices Summary

1. **Log at appropriate levels** - Don't overuse INFO or ERROR
2. **Include context** - Who, what, when, why, how
3. **Use exceptions wisely** - `logger.exception()` for stack traces
4. **Don't log sensitive data** - Passwords, API keys, PII
5. **Clean logs regularly** - Prevent disk space issues
6. **Monitor error logs** - Check regularly for issues
7. **Use structured logging** - Include relevant metadata
8. **Test logging** - Ensure logs capture what you need

## 📚 Related Documentation

- [Configuration Guide](CONFIGURATION_GUIDE.md)
- [Dependencies Guide](DEPENDENCIES.md)
- [Troubleshooting Guide](SEMANTIC_SEARCH_GUIDE.md#troubleshooting)

---

**Last Updated**: October 16, 2025  
**Version**: 1.0  
**Status**: ✅ Production Ready
