#!/usr/bin/env python3
"""
Task Management System
Extracts and manages tasks from all notes
"""

import os
import re
import json
import sys
from pathlib import Path
from typing import Dict, List, Set, Tuple, Optional
from collections import defaultdict, Counter
from datetime import datetime, timedelta
import argparse

# Add Scripts directory to path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

try:
    from logger import get_logger
except ImportError:
    def get_logger(name):
        import logging
        return logging.getLogger(name)

class TaskManager:
    """Manages tasks extracted from all notes"""
    
    def __init__(self, root_dir: str = "."):
        self.root_dir = Path(root_dir)
        self.logger = get_logger("TaskManager")
        self.tasks = []  # List of all tasks
        self.notes = {}  # filename -> note data
        
    def scan_tasks(self) -> None:
        """Scan all markdown files and extract tasks"""
        self.logger.info("Scanning notes for tasks...")
        
        search_dirs = ["Areas", "Projects", "Resources", "Knowledge", "Templates"]
        task_count = 0
        
        for search_dir in search_dirs:
            dir_path = self.root_dir / search_dir
            if dir_path.exists():
                for md_file in dir_path.rglob("*.md"):
                    try:
                        note_data = self._parse_note(md_file)
                        if note_data:
                            self.notes[note_data['filename']] = note_data
                            
                            # Extract tasks from this note
                            tasks = self._extract_tasks(note_data)
                            self.tasks.extend(tasks)
                            task_count += len(tasks)
                            
                    except Exception as e:
                        self.logger.warning(f"Error parsing {md_file}: {e}")
        
        self.logger.info(f"Found {task_count} tasks across {len(self.notes)} notes")
    
    def _parse_note(self, file_path: Path) -> Optional[Dict]:
        """Parse a single note file and extract metadata"""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # Extract basic metadata
            filename = file_path.name
            relative_path = str(file_path.relative_to(self.root_dir))
            
            # Extract title (first # heading)
            title_match = re.search(r'^#\s+(.+)$', content, re.MULTILINE)
            title = title_match.group(1).strip() if title_match else filename.replace('.md', '')
            
            # Determine area/category
            area = self._determine_area(relative_path)
            
            # Get file stats
            stat = file_path.stat()
            
            return {
                'filename': filename,
                'title': title,
                'path': relative_path,
                'content': content,
                'area': area,
                'modified': datetime.fromtimestamp(stat.st_mtime).isoformat(),
                'size': stat.st_size
            }
            
        except Exception as e:
            self.logger.error(f"Error parsing {file_path}: {e}")
            return None
    
    def _determine_area(self, path: str) -> str:
        """Determine the area/category from file path"""
        if 'Areas/' in path:
            # Extract area from path like "Areas/Work/note.md"
            parts = path.split('/')
            if len(parts) > 1:
                return parts[1]  # Work, Personal, Health, etc.
        elif 'Projects/' in path:
            return 'Project'
        elif 'Resources/' in path:
            return 'Resource'
        elif 'Knowledge/' in path:
            return 'Knowledge'
        elif 'Templates/' in path:
            return 'Template'
        
        return 'Unknown'
    
    def _extract_tasks(self, note_data: Dict) -> List[Dict]:
        """Extract tasks from note content"""
        tasks = []
        content = note_data['content']
        lines = content.split('\n')
        
        for line_num, line in enumerate(lines, 1):
            # Look for task patterns
            task_match = self._parse_task_line(line)
            if task_match:
                task = {
                    'id': f"{note_data['filename']}:{line_num}",
                    'text': task_match['text'],
                    'status': task_match['status'],
                    'priority': task_match['priority'],
                    'area': note_data['area'],
                    'note_title': note_data['title'],
                    'note_path': note_data['path'],
                    'note_filename': note_data['filename'],
                    'line_number': line_num,
                    'context': self._get_context(lines, line_num),
                    'created': note_data['modified'],
                    'tags': self._extract_task_tags(line),
                    'due_date': self._extract_due_date(line),
                    'assignee': self._extract_assignee(line)
                }
                tasks.append(task)
        
        return tasks
    
    def _parse_task_line(self, line: str) -> Optional[Dict]:
        """Parse a single line to extract task information"""
        # Pattern for checkbox tasks: - [ ] or - [x]
        checkbox_pattern = r'^\s*-\s*\[([ x])\]\s*(.+)$'
        checkbox_match = re.match(checkbox_pattern, line)
        
        if checkbox_match:
            status = 'completed' if checkbox_match.group(1) == 'x' else 'pending'
            text = checkbox_match.group(2).strip()
            
            # Extract priority from text
            priority = self._extract_priority(text)
            
            return {
                'text': text,
                'status': status,
                'priority': priority
            }
        
        # Pattern for numbered tasks: 1. [ ] or 1. [x]
        numbered_pattern = r'^\s*\d+\.\s*\[([ x])\]\s*(.+)$'
        numbered_match = re.match(numbered_pattern, line)
        
        if numbered_match:
            status = 'completed' if numbered_match.group(1) == 'x' else 'pending'
            text = numbered_match.group(2).strip()
            
            # Extract priority from text
            priority = self._extract_priority(text)
            
            return {
                'text': text,
                'status': status,
                'priority': priority
            }
        
        return None
    
    def _extract_priority(self, text: str) -> str:
        """Extract priority from task text"""
        text_lower = text.lower()
        
        if any(word in text_lower for word in ['urgent', 'asap', 'critical', 'high priority']):
            return 'High'
        elif any(word in text_lower for word in ['low priority', 'someday', 'maybe']):
            return 'Low'
        elif any(word in text_lower for word in ['medium', 'normal']):
            return 'Medium'
        else:
            return 'Medium'  # Default priority
    
    def _extract_task_tags(self, line: str) -> List[str]:
        """Extract tags from task line"""
        # Look for #tag patterns
        tag_pattern = r'#([a-zA-Z0-9_]+)'
        tags = re.findall(tag_pattern, line)
        return list(set(tags))  # Remove duplicates
    
    def _extract_due_date(self, line: str) -> Optional[str]:
        """Extract due date from task line"""
        # Look for date patterns like @2025-10-20 or due:2025-10-20
        date_patterns = [
            r'@(\d{4}-\d{2}-\d{2})',
            r'due:(\d{4}-\d{2}-\d{2})',
            r'due\s+(\d{4}-\d{2}-\d{2})',
            r'by\s+(\d{4}-\d{2}-\d{2})'
        ]
        
        for pattern in date_patterns:
            match = re.search(pattern, line)
            if match:
                return match.group(1)
        
        return None
    
    def _extract_assignee(self, line: str) -> Optional[str]:
        """Extract assignee from task line"""
        # Look for @username patterns
        assignee_pattern = r'@([a-zA-Z0-9_]+)'
        match = re.search(assignee_pattern, line)
        if match and not re.match(r'@\d{4}-\d{2}-\d{2}', line):  # Not a date
            return match.group(1)
        return None
    
    def _get_context(self, lines: List[str], line_num: int, context_size: int = 2) -> str:
        """Get context around a task line"""
        start = max(0, line_num - context_size - 1)
        end = min(len(lines), line_num + context_size)
        
        context_lines = lines[start:end]
        return '\n'.join(context_lines)
    
    def get_tasks(self, filters: Optional[Dict] = None) -> List[Dict]:
        """Get tasks with optional filtering"""
        tasks = self.tasks.copy()
        
        if not filters:
            return tasks
        
        # Apply filters
        if 'status' in filters and filters['status']:
            tasks = [t for t in tasks if t['status'] == filters['status']]
        
        if 'priority' in filters and filters['priority']:
            tasks = [t for t in tasks if t['priority'] == filters['priority']]
        
        if 'area' in filters and filters['area']:
            tasks = [t for t in tasks if t['area'] == filters['area']]
        
        if 'note_path' in filters and filters['note_path']:
            tasks = [t for t in tasks if filters['note_path'] in t['note_path']]
        
        if 'tags' in filters and filters['tags']:
            tag_filter = filters['tags'].lower()
            tasks = [t for t in tasks if any(tag_filter in tag.lower() for tag in t['tags'])]
        
        if 'search' in filters and filters['search']:
            search_term = filters['search'].lower()
            tasks = [t for t in tasks if search_term in t['text'].lower()]
        
        return tasks
    
    def get_statistics(self) -> Dict:
        """Get task statistics"""
        total_tasks = len(self.tasks)
        completed_tasks = len([t for t in self.tasks if t['status'] == 'completed'])
        pending_tasks = len([t for t in self.tasks if t['status'] == 'pending'])
        
        # Priority breakdown
        priority_counts = Counter(task['priority'] for task in self.tasks)
        
        # Area breakdown
        area_counts = Counter(task['area'] for task in self.tasks)
        
        # Status by area
        status_by_area = defaultdict(lambda: {'completed': 0, 'pending': 0})
        for task in self.tasks:
            status_by_area[task['area']][task['status']] += 1
        
        # Most productive areas
        most_productive = sorted(area_counts.items(), key=lambda x: x[1], reverse=True)[:5]
        
        # Recent tasks (last 7 days)
        recent_cutoff = datetime.now() - timedelta(days=7)
        recent_tasks = len([t for t in self.tasks if datetime.fromisoformat(t['created'].replace('Z', '+00:00')) > recent_cutoff])
        
        # Overdue tasks
        today = datetime.now().date()
        overdue_tasks = len([t for t in self.tasks if t['due_date'] and datetime.fromisoformat(t['due_date']).date() < today and t['status'] == 'pending'])
        
        return {
            'total_tasks': total_tasks,
            'completed_tasks': completed_tasks,
            'pending_tasks': pending_tasks,
            'completion_rate': (completed_tasks / total_tasks * 100) if total_tasks > 0 else 0,
            'priority_breakdown': dict(priority_counts),
            'area_breakdown': dict(area_counts),
            'status_by_area': dict(status_by_area),
            'most_productive_areas': most_productive,
            'recent_tasks': recent_tasks,
            'overdue_tasks': overdue_tasks
        }
    
    def get_overdue_tasks(self) -> List[Dict]:
        """Get tasks that are overdue"""
        today = datetime.now().date()
        overdue = []
        
        for task in self.tasks:
            if (task['due_date'] and 
                datetime.fromisoformat(task['due_date']).date() < today and 
                task['status'] == 'pending'):
                overdue.append(task)
        
        return sorted(overdue, key=lambda x: x['due_date'])
    
    def get_tasks_by_area(self, area: str) -> List[Dict]:
        """Get all tasks for a specific area"""
        return [t for t in self.tasks if t['area'] == area]
    
    def get_high_priority_tasks(self) -> List[Dict]:
        """Get all high priority pending tasks"""
        return [t for t in self.tasks if t['priority'] == 'High' and t['status'] == 'pending']
    
    def search_tasks(self, query: str) -> List[Dict]:
        """Search tasks by text content"""
        query_lower = query.lower()
        return [t for t in self.tasks if query_lower in t['text'].lower()]
    
    def toggle_task(self, task_id: str) -> Dict:
        """Toggle task completion status in the source file"""
        # Find the task
        task = None
        for t in self.tasks:
            if t['id'] == task_id:
                task = t
                break
        
        if not task:
            raise ValueError(f"Task not found: {task_id}")
        
        # Read the source file
        file_path = self.root_dir / task['note_path']
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                lines = f.readlines()
            
            # Get the line (line_number is 1-based)
            line_idx = task['line_number'] - 1
            if line_idx >= len(lines):
                raise ValueError(f"Line number {task['line_number']} out of range")
            
            line = lines[line_idx]
            
            # Toggle the checkbox
            if '- [ ]' in line:
                # Mark as complete
                new_line = line.replace('- [ ]', '- [x]', 1)
                new_status = 'completed'
            elif '- [x]' in line:
                # Mark as incomplete
                new_line = line.replace('- [x]', '- [ ]', 1)
                new_status = 'pending'
            elif re.match(r'^\s*\d+\.\s*\[\s*\]', line):
                # Numbered task - mark as complete
                new_line = re.sub(r'(\d+\.\s*)\[\s*\]', r'\1[x]', line, count=1)
                new_status = 'completed'
            elif re.match(r'^\s*\d+\.\s*\[x\]', line):
                # Numbered task - mark as incomplete
                new_line = re.sub(r'(\d+\.\s*)\[x\]', r'\1[ ]', line, count=1)
                new_status = 'pending'
            else:
                raise ValueError(f"Could not find checkbox in line: {line}")
            
            # Write back to file
            lines[line_idx] = new_line
            with open(file_path, 'w', encoding='utf-8') as f:
                f.writelines(lines)
            
            self.logger.info(f"Toggled task {task_id} to {new_status}")
            
            return {
                'success': True,
                'task_id': task_id,
                'new_status': new_status,
                'message': f"Task marked as {new_status}"
            }
            
        except Exception as e:
            self.logger.error(f"Error toggling task {task_id}: {e}")
            raise
    
    def get_task_detail(self, task_id: str) -> Optional[Dict]:
        """Get detailed information about a task including full context"""
        for task in self.tasks:
            if task['id'] == task_id:
                # Read more context from the file
                file_path = self.root_dir / task['note_path']
                try:
                    with open(file_path, 'r', encoding='utf-8') as f:
                        content = f.read()
                    
                    # Add full note content for context
                    task_detail = task.copy()
                    task_detail['full_content'] = content
                    
                    # Get surrounding context (more lines)
                    lines = content.split('\n')
                    line_idx = task['line_number'] - 1
                    start = max(0, line_idx - 10)
                    end = min(len(lines), line_idx + 10)
                    task_detail['extended_context'] = '\n'.join(lines[start:end])
                    
                    return task_detail
                except Exception as e:
                    self.logger.error(f"Error getting task detail: {e}")
                    return task
                
        return None
    
    def update_task_text(self, task_id: str, new_text: str) -> Dict:
        """Update the text of a task in the source file"""
        # Find the task
        task = None
        for t in self.tasks:
            if t['id'] == task_id:
                task = t
                break
        
        if not task:
            raise ValueError(f"Task not found: {task_id}")
        
        # Read the source file
        file_path = self.root_dir / task['note_path']
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                lines = f.readlines()
            
            # Get the line (line_number is 1-based)
            line_idx = task['line_number'] - 1
            if line_idx >= len(lines):
                raise ValueError(f"Line number {task['line_number']} out of range")
            
            line = lines[line_idx]
            
            # Replace the task text while preserving the checkbox
            if '- [ ]' in line:
                indent = line[:line.index('- [ ]')]
                new_line = f"{indent}- [ ] {new_text}\n"
            elif '- [x]' in line:
                indent = line[:line.index('- [x]')]
                new_line = f"{indent}- [x] {new_text}\n"
            elif re.match(r'^\s*\d+\.\s*\[', line):
                match = re.match(r'^(\s*\d+\.\s*\[[x\s]\]\s*)', line)
                if match:
                    prefix = match.group(1)
                    new_line = f"{prefix}{new_text}\n"
                else:
                    raise ValueError(f"Could not parse task line: {line}")
            else:
                raise ValueError(f"Could not find checkbox in line: {line}")
            
            # Write back to file
            lines[line_idx] = new_line
            with open(file_path, 'w', encoding='utf-8') as f:
                f.writelines(lines)
            
            self.logger.info(f"Updated task {task_id} text")
            
            return {
                'success': True,
                'task_id': task_id,
                'new_text': new_text,
                'message': 'Task updated successfully'
            }
            
        except Exception as e:
            self.logger.error(f"Error updating task {task_id}: {e}")
            raise

def main():
    parser = argparse.ArgumentParser(description="Task Management System")
    parser.add_argument("--root", default=".", help="Root directory to scan")
    parser.add_argument("--status", choices=["pending", "completed"], help="Filter by status")
    parser.add_argument("--priority", choices=["High", "Medium", "Low"], help="Filter by priority")
    parser.add_argument("--area", help="Filter by area")
    parser.add_argument("--search", help="Search in task text")
    parser.add_argument("--stats", action="store_true", help="Show statistics")
    parser.add_argument("--overdue", action="store_true", help="Show overdue tasks")
    parser.add_argument("--high-priority", action="store_true", help="Show high priority tasks")
    parser.add_argument("--output", help="Output file (default: stdout)")
    parser.add_argument("--format", choices=["json", "table"], default="json", help="Output format")
    
    args = parser.parse_args()
    
    # Build task manager
    manager = TaskManager(args.root)
    manager.scan_tasks()
    
    # Apply filters
    filters = {}
    if args.status:
        filters['status'] = args.status
    if args.priority:
        filters['priority'] = args.priority
    if args.area:
        filters['area'] = args.area
    if args.search:
        filters['search'] = args.search
    
    # Get results
    if args.stats:
        result = manager.get_statistics()
    elif args.overdue:
        result = manager.get_overdue_tasks()
    elif args.high_priority:
        result = manager.get_high_priority_tasks()
    else:
        result = manager.get_tasks(filters)
    
    # Format output
    if args.format == "table" and isinstance(result, list):
        # Simple table format for task lists
        if result:
            print(f"{'Status':<10} {'Priority':<8} {'Area':<12} {'Task':<50}")
            print("-" * 80)
            for task in result:
                print(f"{task['status']:<10} {task['priority']:<8} {task['area']:<12} {task['text'][:47]:<50}")
        else:
            print("No tasks found.")
    else:
        # JSON output
        output = json.dumps(result, indent=2, default=str)
        
        if args.output:
            with open(args.output, 'w') as f:
                f.write(output)
            print(f"Output written to {args.output}")
        else:
            print(output)

if __name__ == "__main__":
    main()
