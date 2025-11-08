#!/usr/bin/env python3
"""
Logging Module for Second Brain
Provides centralized logging and error handling
"""

import os
import sys
import logging
import traceback
from datetime import datetime
from pathlib import Path
from typing import Optional, Any
from functools import wraps

# Configuration
LOG_DIR = "logs"
LOG_FILE = os.path.join(LOG_DIR, "second_brain.log")
ERROR_LOG_FILE = os.path.join(LOG_DIR, "errors.log")
MAX_LOG_SIZE = 10 * 1024 * 1024  # 10MB
BACKUP_COUNT = 5

class SecondBrainLogger:
    """Centralized logging for Second Brain"""
    
    def __init__(self, name: str = "SecondBrain", log_to_file: bool = True, log_to_console: bool = True, level: int = logging.INFO):
        """
        Initialize logger
        
        Args:
            name: Logger name
            log_to_file: Enable file logging
            log_to_console: Enable console logging
            level: Logging level (DEBUG, INFO, WARNING, ERROR, CRITICAL)
        """
        self.logger = logging.getLogger(name)
        self.logger.setLevel(level)
        
        # Clear existing handlers
        self.logger.handlers = []
        
        # Create formatters
        detailed_formatter = logging.Formatter(
            '%(asctime)s | %(name)s | %(levelname)-8s | %(filename)s:%(lineno)d | %(message)s',
            datefmt='%Y-%m-%d %H:%M:%S'
        )
        
        simple_formatter = logging.Formatter(
            '%(levelname)s: %(message)s'
        )
        
        # File handler (detailed logs)
        if log_to_file:
            try:
                os.makedirs(LOG_DIR, exist_ok=True)
                
                from logging.handlers import RotatingFileHandler
                
                # Main log file
                file_handler = RotatingFileHandler(
                    LOG_FILE,
                    maxBytes=MAX_LOG_SIZE,
                    backupCount=BACKUP_COUNT,
                    encoding='utf-8'
                )
                file_handler.setLevel(logging.DEBUG)
                file_handler.setFormatter(detailed_formatter)
                self.logger.addHandler(file_handler)
                
                # Error log file (errors only)
                error_handler = RotatingFileHandler(
                    ERROR_LOG_FILE,
                    maxBytes=MAX_LOG_SIZE,
                    backupCount=BACKUP_COUNT,
                    encoding='utf-8'
                )
                error_handler.setLevel(logging.ERROR)
                error_handler.setFormatter(detailed_formatter)
                self.logger.addHandler(error_handler)
                
            except Exception as e:
                print(f"Warning: Could not set up file logging: {e}")
        
        # Console handler (simple format)
        if log_to_console:
            console_handler = logging.StreamHandler(sys.stdout)
            console_handler.setLevel(level)
            console_handler.setFormatter(simple_formatter)
            self.logger.addHandler(console_handler)
    
    def debug(self, message: str, **kwargs):
        """Log debug message"""
        self.logger.debug(message, **kwargs)
    
    def info(self, message: str, **kwargs):
        """Log info message"""
        self.logger.info(message, **kwargs)
    
    def warning(self, message: str, **kwargs):
        """Log warning message"""
        self.logger.warning(message, **kwargs)
    
    def error(self, message: str, exc_info: bool = False, **kwargs):
        """Log error message"""
        self.logger.error(message, exc_info=exc_info, **kwargs)
    
    def critical(self, message: str, exc_info: bool = True, **kwargs):
        """Log critical message"""
        self.logger.critical(message, exc_info=exc_info, **kwargs)
    
    def exception(self, message: str, **kwargs):
        """Log exception with traceback"""
        self.logger.exception(message, **kwargs)
    
    def log_function_call(self, func_name: str, args: tuple = (), kwargs: dict = None):
        """Log function call with arguments"""
        kwargs = kwargs or {}
        self.debug(f"Calling {func_name} with args={args}, kwargs={kwargs}")
    
    def log_function_result(self, func_name: str, result: Any, execution_time: float = None):
        """Log function result"""
        time_str = f" (took {execution_time:.2f}s)" if execution_time else ""
        self.debug(f"Function {func_name} returned: {type(result).__name__}{time_str}")


def get_logger(name: str = "SecondBrain", log_to_file: bool = True, log_to_console: bool = True, level: int = logging.INFO) -> SecondBrainLogger:
    """
    Get or create a logger instance
    
    Args:
        name: Logger name
        log_to_file: Enable file logging
        log_to_console: Enable console logging
        level: Logging level
        
    Returns:
        SecondBrainLogger instance
    """
    return SecondBrainLogger(name, log_to_file, log_to_console, level)


def log_execution(logger: Optional[SecondBrainLogger] = None):
    """
    Decorator to log function execution
    
    Args:
        logger: Logger instance (creates new one if None)
    """
    if logger is None:
        logger = get_logger()
    
    def decorator(func):
        @wraps(func)
        def wrapper(*args, **kwargs):
            import time
            
            func_name = func.__name__
            logger.log_function_call(func_name, args, kwargs)
            
            start_time = time.time()
            try:
                result = func(*args, **kwargs)
                execution_time = time.time() - start_time
                logger.log_function_result(func_name, result, execution_time)
                return result
            except Exception as e:
                execution_time = time.time() - start_time
                logger.error(f"Function {func_name} failed after {execution_time:.2f}s: {e}", exc_info=True)
                raise
        
        return wrapper
    return decorator


def handle_errors(logger: Optional[SecondBrainLogger] = None, reraise: bool = True, default_return: Any = None):
    """
    Decorator to handle errors gracefully
    
    Args:
        logger: Logger instance
        reraise: Whether to re-raise exceptions
        default_return: Value to return on error if not re-raising
    """
    if logger is None:
        logger = get_logger()
    
    def decorator(func):
        @wraps(func)
        def wrapper(*args, **kwargs):
            try:
                return func(*args, **kwargs)
            except Exception as e:
                logger.exception(f"Error in {func.__name__}: {e}")
                if reraise:
                    raise
                return default_return
        
        return wrapper
    return decorator


class ErrorContext:
    """Context manager for error handling and logging"""
    
    def __init__(self, operation: str, logger: Optional[SecondBrainLogger] = None, reraise: bool = True):
        """
        Initialize error context
        
        Args:
            operation: Description of operation
            logger: Logger instance
            reraise: Whether to re-raise exceptions
        """
        self.operation = operation
        self.logger = logger or get_logger()
        self.reraise = reraise
        self.start_time = None
    
    def __enter__(self):
        """Enter context"""
        self.start_time = datetime.now()
        self.logger.info(f"Starting: {self.operation}")
        return self
    
    def __exit__(self, exc_type, exc_val, exc_tb):
        """Exit context"""
        duration = (datetime.now() - self.start_time).total_seconds()
        
        if exc_type is None:
            self.logger.info(f"Completed: {self.operation} (took {duration:.2f}s)")
            return True
        else:
            self.logger.error(
                f"Failed: {self.operation} after {duration:.2f}s - {exc_type.__name__}: {exc_val}",
                exc_info=True
            )
            return not self.reraise


def log_script_execution(script_name: str, args: list = None):
    """Log script execution start"""
    logger = get_logger()
    logger.info(f"=" * 60)
    logger.info(f"Script: {script_name}")
    if args:
        logger.info(f"Arguments: {' '.join(args)}")
    logger.info(f"Started at: {datetime.now().isoformat()}")
    logger.info(f"=" * 60)


def log_script_completion(script_name: str, success: bool = True, error_msg: str = None):
    """Log script execution completion"""
    logger = get_logger()
    logger.info(f"=" * 60)
    if success:
        logger.info(f"Script {script_name} completed successfully")
    else:
        logger.error(f"Script {script_name} failed: {error_msg}")
    logger.info(f"Ended at: {datetime.now().isoformat()}")
    logger.info(f"=" * 60)


def view_logs(log_file: str = LOG_FILE, lines: int = 50, level: str = None):
    """
    View log file contents
    
    Args:
        log_file: Path to log file
        lines: Number of lines to show
        level: Filter by log level (INFO, WARNING, ERROR)
    """
    try:
        if not os.path.exists(log_file):
            print(f"Log file not found: {log_file}")
            return
        
        with open(log_file, 'r', encoding='utf-8') as f:
            all_lines = f.readlines()
        
        # Filter by level if specified
        if level:
            filtered_lines = [line for line in all_lines if level.upper() in line]
        else:
            filtered_lines = all_lines
        
        # Show last N lines
        recent_lines = filtered_lines[-lines:] if len(filtered_lines) > lines else filtered_lines
        
        print(f"\n{'=' * 60}")
        print(f"Log: {log_file} (showing last {len(recent_lines)} lines)")
        print(f"{'=' * 60}\n")
        
        for line in recent_lines:
            # Color code by level
            if 'ERROR' in line or 'CRITICAL' in line:
                print(f"\033[0;31m{line.rstrip()}\033[0m")
            elif 'WARNING' in line:
                print(f"\033[1;33m{line.rstrip()}\033[0m")
            elif 'INFO' in line:
                print(f"\033[0;34m{line.rstrip()}\033[0m")
            else:
                print(line.rstrip())
        
        print(f"\n{'=' * 60}")
        
    except Exception as e:
        print(f"Error viewing logs: {e}")


def main():
    """CLI interface for logger"""
    import argparse
    
    parser = argparse.ArgumentParser(description="Second Brain Logger Utility")
    
    parser.add_argument('--view', action='store_true', help='View log files')
    parser.add_argument('--errors', action='store_true', help='View error log only')
    parser.add_argument('--lines', type=int, default=50, help='Number of lines to show')
    parser.add_argument('--level', choices=['DEBUG', 'INFO', 'WARNING', 'ERROR', 'CRITICAL'], help='Filter by level')
    parser.add_argument('--clear', action='store_true', help='Clear log files')
    parser.add_argument('--test', action='store_true', help='Test logging system')
    
    args = parser.parse_args()
    
    if args.clear:
        # Clear log files
        for log_file in [LOG_FILE, ERROR_LOG_FILE]:
            if os.path.exists(log_file):
                os.remove(log_file)
                print(f"✓ Cleared {log_file}")
    
    elif args.view:
        log_file = ERROR_LOG_FILE if args.errors else LOG_FILE
        view_logs(log_file, args.lines, args.level)
    
    elif args.test:
        # Test logging
        logger = get_logger(level=logging.DEBUG)
        
        logger.debug("This is a debug message")
        logger.info("This is an info message")
        logger.warning("This is a warning message")
        logger.error("This is an error message")
        
        try:
            raise ValueError("Test exception")
        except Exception as e:
            logger.exception("Caught test exception")
        
        print("\n✓ Logging test completed")
        print(f"Check logs at: {LOG_FILE}")
    
    else:
        parser.print_help()


if __name__ == "__main__":
    main()

