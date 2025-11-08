#!/usr/bin/env python3
"""
Second Brain Web Dashboard
Flask-based web interface for Second Brain
"""

import os
import sys
import json
from datetime import datetime, timedelta
from pathlib import Path
from typing import List, Dict, Any

# Add Scripts directory to path
sys.path.insert(0, 'Scripts')

try:
    from flask import Flask, render_template, request, jsonify, send_from_directory
    from flask_cors import CORS
    FLASK_AVAILABLE = True
except ImportError:
    FLASK_AVAILABLE = False
    print("Flask not installed. Run: pip install flask flask-cors")
    sys.exit(1)

# Import Second Brain modules
try:
    from semantic_search import SemanticSearchEngine, SEMANTIC_SEARCH_AVAILABLE
    from index_manager import IndexManager
    from preferences_manager import PreferencesManager
    from logger import get_logger
    from note_graph import NoteGraphBuilder
    from task_manager import TaskManager
except ImportError as e:
    print(f"Error importing Second Brain modules: {e}")
    sys.exit(1)

# Initialize Flask app
app = Flask(__name__, 
            template_folder='web/templates',
            static_folder='web/static')
CORS(app)  # Enable CORS for API requests

# Configuration
app.config['SECRET_KEY'] = os.urandom(24)
app.config['JSON_SORT_KEYS'] = False

# Initialize logger
logger = get_logger("WebDashboard")

# Global instances (lazy loading)
search_engine = None
index_manager = None
prefs_manager = None

def get_search_engine():
    """Get or create search engine instance"""
    global search_engine
    if search_engine is None and SEMANTIC_SEARCH_AVAILABLE:
        try:
            search_engine = SemanticSearchEngine()
            logger.info("Search engine initialized")
        except Exception as e:
            logger.error(f"Failed to initialize search engine: {e}")
    return search_engine

def get_index_manager():
    """Get or create index manager instance"""
    global index_manager
    if index_manager is None:
        try:
            index_manager = IndexManager()
            logger.info("Index manager initialized")
        except Exception as e:
            logger.error(f"Failed to initialize index manager: {e}")
    return index_manager

def get_prefs_manager():
    """Get or create preferences manager instance"""
    global prefs_manager
    if prefs_manager is None:
        try:
            prefs_manager = PreferencesManager()
            logger.info("Preferences manager initialized")
        except Exception as e:
            logger.error(f"Failed to initialize preferences manager: {e}")
    return prefs_manager


# ============================================================================
# Web Routes
# ============================================================================

@app.route('/')
def index():
    """Home page / Dashboard"""
    logger.info("Dashboard page accessed")
    
    try:
        prefs = get_prefs_manager()
        brain_name = prefs.get_brain_name() if prefs else "Second Brain"
        user_name = prefs.get_user_name() if prefs else "User"
        
        return render_template('dashboard.html',
                             brain_name=brain_name,
                             user_name=user_name)
    except Exception as e:
        logger.error(f"Error loading dashboard: {e}", exc_info=True)
        return render_template('error.html', error=str(e)), 500


@app.route('/search')
def search_page():
    """Search page"""
    logger.info("Search page accessed")
    return render_template('search.html')


@app.route('/notes')
def notes_page():
    """Notes browser page"""
    logger.info("Notes page accessed")
    return render_template('notes.html')


@app.route('/settings')
def settings_page():
    """Settings page"""
    logger.info("Settings page accessed")
    
    try:
        prefs = get_prefs_manager()
        return render_template('settings.html', preferences=prefs.prefs if prefs else {})
    except Exception as e:
        logger.error(f"Error loading settings: {e}", exc_info=True)
        return render_template('error.html', error=str(e)), 500


@app.route('/graph')
def graph_page():
    """Graph visualization page"""
    logger.info("Graph page accessed")
    return render_template('graph.html')


@app.route('/tasks')
def tasks_page():
    """Task management page"""
    logger.info("Tasks page accessed")
    return render_template('tasks.html')




# ============================================================================
# API Routes
# ============================================================================

@app.route('/api/search', methods=['POST'])
def api_search():
    """API endpoint for semantic search"""
    try:
        data = request.get_json()
        query = data.get('query', '')
        top_k = data.get('top_k', 10)
        min_score = data.get('min_score', 0.0)
        
        logger.info(f"Search API called: query='{query}', top_k={top_k}")
        
        if not query:
            return jsonify({'error': 'Query is required'}), 400
        
        engine = get_search_engine()
        if not engine:
            return jsonify({'error': 'Search engine not available'}), 503
        
        # Perform search
        results = engine.search(query, top_k=top_k, min_score=min_score, auto_refresh=True)
        
        # Format results
        formatted_results = []
        for file_path, score, metadata in results:
            formatted_results.append({
                'path': file_path,
                'score': round(score, 4),
                'score_percent': round(score * 100, 1),
                'title': metadata.get('title', os.path.basename(file_path)),
                'word_count': metadata.get('word_count', 0),
                'indexed_at': metadata.get('indexed_at', ''),
                'preview': get_file_preview(file_path, 200)
            })
        
        logger.info(f"Search completed: {len(formatted_results)} results")
        
        return jsonify({
            'query': query,
            'results': formatted_results,
            'count': len(formatted_results)
        })
        
    except Exception as e:
        logger.error(f"Search API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/stats')
def api_stats():
    """API endpoint for statistics"""
    try:
        logger.info("Stats API called")
        
        stats = {
            'notes': get_note_stats(),
            'search': get_search_stats(),
            'system': get_system_stats()
        }
        
        return jsonify(stats)
        
    except Exception as e:
        logger.error(f"Stats API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/notes')
def api_notes():
    """API endpoint to list all notes"""
    try:
        logger.info("Notes API called")
        
        notes = []
        search_dirs = ["Areas", "Projects", "Resources", "Knowledge", "Templates"]
        
        for search_dir in search_dirs:
            if os.path.exists(search_dir):
                for root, dirs, files in os.walk(search_dir):
                    for file in files:
                        if file.endswith('.md'):
                            file_path = os.path.join(root, file)
                            try:
                                stat = os.stat(file_path)
                                notes.append({
                                    'path': file_path,
                                    'name': file,
                                    'directory': os.path.dirname(file_path),
                                    'size': stat.st_size,
                                    'modified': datetime.fromtimestamp(stat.st_mtime).isoformat(),
                                    'created': datetime.fromtimestamp(stat.st_ctime).isoformat()
                                })
                            except Exception as e:
                                logger.warning(f"Error reading file {file_path}: {e}")
        
        # Sort by modified date (newest first)
        notes.sort(key=lambda x: x['modified'], reverse=True)
        
        logger.info(f"Found {len(notes)} notes")
        
        return jsonify({
            'notes': notes,
            'count': len(notes)
        })
        
    except Exception as e:
        logger.error(f"Notes API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/note/<path:filepath>')
def api_note_content(filepath):
    """API endpoint to get note content"""
    try:
        logger.info(f"Note content requested: {filepath}")
        
        if not os.path.exists(filepath):
            return jsonify({'error': 'Note not found'}), 404
        
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        
        return jsonify({
            'path': filepath,
            'content': content,
            'name': os.path.basename(filepath)
        })
        
    except Exception as e:
        logger.error(f"Note content API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/index/status')
def api_index_status():
    """API endpoint for index status"""
    try:
        manager = get_index_manager()
        if not manager:
            return jsonify({'error': 'Index manager not available'}), 503
        
        status = manager.get_index_status()
        
        # Convert timedelta to string
        for index_type in ['semantic', 'json']:
            if status[index_type]['age']:
                status[index_type]['age'] = str(status[index_type]['age'])
        
        return jsonify(status)
        
    except Exception as e:
        logger.error(f"Index status API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/rebuild', methods=['POST'])
def api_rebuild_index():
    """API endpoint to rebuild search index"""
    try:
        data = request.get_json() or {}
        force = data.get('force', False)
        
        logger.info(f"Rebuild requested: force={force}")
        
        engine = get_search_engine()
        if not engine:
            return jsonify({'error': 'Search engine not available'}), 503
        
        # Rebuild in background (simplified for demo)
        engine.build_embeddings(force_rebuild=force)
        
        return jsonify({'status': 'success', 'message': 'Index rebuilt successfully'})
        
    except Exception as e:
        logger.error(f"Rebuild API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/notes/create', methods=['POST'])
def api_create_note():
    """API endpoint to create a new note"""
    try:
        data = request.get_json()
        
        # Validate required fields
        title = data.get('title', '').strip()
        if not title:
            return jsonify({'error': 'Title is required'}), 400
        
        # Get optional fields with defaults
        area = data.get('area', 'Personal')
        template = data.get('template', 'note')
        content = data.get('content', '')
        
        logger.info(f"Creating note: title='{title}', area='{area}', template='{template}'")
        
        # Determine target directory based on template
        if template == 'project':
            target_dir = "Projects/Active"
        elif template == 'meeting':
            target_dir = f"Areas/{area}"
        elif template == 'book':
            target_dir = "Resources/Books"
        elif template == 'research':
            target_dir = "Knowledge/Research"
        elif template == 'idea':
            target_dir = "Knowledge/Insights"
        else:
            target_dir = f"Areas/{area}"
        
        # Create target directory if it doesn't exist
        os.makedirs(target_dir, exist_ok=True)
        
        # Create filename from title
        filename = title.lower().replace(' ', '_')
        filename = ''.join(c if c.isalnum() or c == '_' else '_' for c in filename)
        filename = f"{filename}.md"
        
        file_path = os.path.join(target_dir, filename)
        
        # Check if file already exists
        if os.path.exists(file_path):
            return jsonify({'error': 'A note with this title already exists'}), 409
        
        # Get current timestamp
        timestamp = datetime.utcnow().isoformat() + 'Z'
        date = datetime.now().strftime('%Y-%m-%d')
        
        # Create note content based on template
        if template == 'project':
            note_content = f"""# {title}

## 📋 Project Overview
- **Status**: Active
- **Start Date**: {date}
- **Target Date**: 
- **Priority**: Medium
- **Area**: {area}

## 🎯 Goals
{content if content else '- '}

## 📝 Notes
- 

## ✅ Action Items
- [ ] 

## 🔗 Related
- 

---
*Created: {timestamp}*
*Area: {area}*
*Template: {template}*

## 🏷️ Tags
#{area.lower()} #{template}"""
        
        elif template == 'meeting':
            note_content = f"""# Meeting: {title}

## 📅 Details
- **Date**: {date}
- **Time**: 
- **Participants**: 
- **Location**: 
- **Area**: {area}

## 📋 Agenda
{content if content else '- '}

## 📝 Notes
- 

## ✅ Action Items
- [ ] 

## 🔄 Next Steps
- 

---
*Created: {timestamp}*
*Area: {area}*
*Template: {template}*

## 🏷️ Tags
#{area.lower()} #{template} #meeting #collaboration"""
        
        elif template == 'book':
            note_content = f"""# Book: {title}

## 📚 Book Information
- **Author**: 
- **Status**: Reading
- **Start Date**: {date}
- **Finish Date**: 
- **Rating**: 
- **Area**: {area}

## 📝 Summary
{content if content else '- '}

## 💡 Key Insights
- 

## 🔗 Related Ideas
- 

## 📚 Action Items
- [ ] 

---
*Created: {timestamp}*
*Area: {area}*
*Template: {template}*

## 🏷️ Tags
#{area.lower()} #{template} #book #reading #learning"""
        
        elif template == 'research':
            note_content = f"""# Research: {title}

## 🔬 Research Details
- **Topic**: {title}
- **Status**: Active
- **Start Date**: {date}
- **Priority**: Medium
- **Area**: {area}

## 📋 Research Questions
{content if content else '- '}

## 📝 Findings
- 

## 🔗 Sources
- 

## 📚 Next Steps
- [ ] 

---
*Created: {timestamp}*
*Area: {area}*
*Template: {template}*

## 🏷️ Tags
#{area.lower()} #{template} #research #investigation"""
        
        elif template == 'idea':
            note_content = f"""# Idea: {title}

## 💡 Concept
- **Status**: New
- **Priority**: Medium
- **Area**: {area}
- **Created**: {date}

## 🎯 Description
{content if content else '- '}

## 💭 Thoughts
- 

## 🔗 Related
- 

## 📝 Next Steps
- [ ] 

---
*Created: {timestamp}*
*Area: {area}*
*Template: {template}*

## 🏷️ Tags
#{area.lower()} #{template} #idea #concept"""
        
        else:
            # Default note template
            note_content = f"""# {title}

## 📝 Content
{content if content else '- '}

## 🔗 Related
- 

## 📚 References
- 

---
*Created: {timestamp}*
*Area: {area}*
*Template: {template}*

## 🏷️ Tags
#{area.lower()} #{template}"""
        
        # Write the note file
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(note_content)
        
        logger.info(f"Note created successfully: {file_path}")
        
        return jsonify({
            'status': 'success',
            'message': 'Note created successfully',
            'path': file_path,
            'filename': filename
        })
        
    except Exception as e:
        logger.error(f"Create note API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/notes/update', methods=['POST'])
def api_update_note():
    """API endpoint to update an existing note"""
    try:
        data = request.get_json()
        
        # Validate required fields
        filepath = data.get('filepath', '').strip()
        content = data.get('content', '')
        
        if not filepath:
            return jsonify({'error': 'File path is required'}), 400
        
        logger.info(f"Updating note: {filepath}")
        
        # Check if file exists
        if not os.path.exists(filepath):
            return jsonify({'error': 'Note not found'}), 404
        
        # Write the updated content
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        
        logger.info(f"Note updated successfully: {filepath}")
        
        return jsonify({
            'status': 'success',
            'message': 'Note updated successfully',
            'path': filepath
        })
        
    except Exception as e:
        logger.error(f"Update note API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/notes/delete', methods=['POST'])
def api_delete_note():
    """API endpoint to delete a note"""
    try:
        data = request.get_json()
        
        # Validate required fields
        filepath = data.get('filepath', '').strip()
        
        if not filepath:
            return jsonify({'error': 'File path is required'}), 400
        
        logger.info(f"Deleting note: {filepath}")
        
        # Check if file exists
        if not os.path.exists(filepath):
            return jsonify({'error': 'Note not found'}), 404
        
        # Validate that it's a markdown file
        if not filepath.endswith('.md'):
            return jsonify({'error': 'Only markdown files can be deleted'}), 400
        
        # Check that the file is within allowed directories
        allowed_dirs = ["Areas", "Projects", "Resources", "Knowledge"]
        if not any(filepath.startswith(d) for d in allowed_dirs):
            return jsonify({'error': 'Unauthorized deletion path'}), 403
        
        # Delete the file
        os.remove(filepath)
        
        logger.info(f"Note deleted successfully: {filepath}")
        
        return jsonify({
            'status': 'success',
            'message': 'Note deleted successfully',
            'path': filepath
        })
        
    except Exception as e:
        logger.error(f"Delete note API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/graph')
def api_graph():
    """API endpoint to get note graph data"""
    try:
        logger.info("Graph API called")
        
        # Build the graph
        builder = NoteGraphBuilder()
        builder.scan_notes()
        builder.build_graph()
        
        # Generate JSON data
        graph_data = builder.generate_json()
        
        return jsonify(graph_data)
        
    except Exception as e:
        logger.error(f"Graph API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/graph/orphaned')
def api_graph_orphaned():
    """API endpoint to get orphaned notes"""
    try:
        logger.info("Orphaned notes API called")
        
        # Build the graph
        builder = NoteGraphBuilder()
        builder.scan_notes()
        builder.build_graph()
        
        # Get orphaned notes
        orphaned = builder.find_orphaned_notes()
        
        return jsonify({
            'orphaned_notes': orphaned,
            'count': len(orphaned)
        })
        
    except Exception as e:
        logger.error(f"Orphaned notes API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/graph/cycles')
def api_graph_cycles():
    """API endpoint to find cycles in the graph"""
    try:
        logger.info("Graph cycles API called")
        
        # Build the graph
        builder = NoteGraphBuilder()
        builder.scan_notes()
        builder.build_graph()
        
        # Find cycles
        cycles = builder.find_cycles()
        
        return jsonify({
            'cycles': cycles,
            'count': len(cycles)
        })
        
    except Exception as e:
        logger.error(f"Graph cycles API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/graph/dot')
def api_graph_dot():
    """API endpoint to get graph in DOT format"""
    try:
        logger.info("Graph DOT API called")
        
        # Build the graph
        builder = NoteGraphBuilder()
        builder.scan_notes()
        builder.build_graph()
        
        # Generate DOT format
        dot_content = builder.generate_dot()
        
        return dot_content, 200, {'Content-Type': 'text/plain'}
        
    except Exception as e:
        logger.error(f"Graph DOT API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


# Task Management API Endpoints
@app.route('/api/tasks')
def api_tasks():
    """API endpoint to get all tasks with optional filtering"""
    try:
        logger.info("Tasks API called")
        
        # Get query parameters
        status = request.args.get('status')
        priority = request.args.get('priority')
        area = request.args.get('area')
        search = request.args.get('search')
        tags = request.args.get('tags')
        
        # Build task manager
        manager = TaskManager()
        manager.scan_tasks()
        
        # Apply filters
        filters = {}
        if status:
            filters['status'] = status
        if priority:
            filters['priority'] = priority
        if area:
            filters['area'] = area
        if search:
            filters['search'] = search
        if tags:
            filters['tags'] = tags
        
        # Get tasks
        tasks = manager.get_tasks(filters)
        
        return jsonify({
            'tasks': tasks,
            'count': len(tasks),
            'filters': filters
        })
        
    except Exception as e:
        logger.error(f"Tasks API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/tasks/stats')
def api_tasks_stats():
    """API endpoint to get task statistics"""
    try:
        logger.info("Task stats API called")
        
        # Build task manager
        manager = TaskManager()
        manager.scan_tasks()
        
        # Get statistics
        stats = manager.get_statistics()
        
        return jsonify(stats)
        
    except Exception as e:
        logger.error(f"Task stats API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/tasks/overdue')
def api_tasks_overdue():
    """API endpoint to get overdue tasks"""
    try:
        logger.info("Overdue tasks API called")
        
        # Build task manager
        manager = TaskManager()
        manager.scan_tasks()
        
        # Get overdue tasks
        overdue = manager.get_overdue_tasks()
        
        return jsonify({
            'overdue_tasks': overdue,
            'count': len(overdue)
        })
        
    except Exception as e:
        logger.error(f"Overdue tasks API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/tasks/high-priority')
def api_tasks_high_priority():
    """API endpoint to get high priority tasks"""
    try:
        logger.info("High priority tasks API called")
        
        # Build task manager
        manager = TaskManager()
        manager.scan_tasks()
        
        # Get high priority tasks
        high_priority = manager.get_high_priority_tasks()
        
        return jsonify({
            'high_priority_tasks': high_priority,
            'count': len(high_priority)
        })
        
    except Exception as e:
        logger.error(f"High priority tasks API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/tasks/area/<area>')
def api_tasks_by_area(area):
    """API endpoint to get tasks by area"""
    try:
        logger.info(f"Tasks by area API called: {area}")
        
        # Build task manager
        manager = TaskManager()
        manager.scan_tasks()
        
        # Get tasks for area
        tasks = manager.get_tasks_by_area(area)
        
        return jsonify({
            'area': area,
            'tasks': tasks,
            'count': len(tasks)
        })
        
    except Exception as e:
        logger.error(f"Tasks by area API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/tasks/search')
def api_tasks_search():
    """API endpoint to search tasks"""
    try:
        query = request.args.get('q', '')
        if not query:
            return jsonify({'error': 'Query parameter required'}), 400
        
        logger.info(f"Task search API called: {query}")
        
        # Build task manager
        manager = TaskManager()
        manager.scan_tasks()
        
        # Search tasks
        results = manager.search_tasks(query)
        
        return jsonify({
            'query': query,
            'tasks': results,
            'count': len(results)
        })
        
    except Exception as e:
        logger.error(f"Task search API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/tasks/<task_id>/toggle', methods=['POST'])
def api_task_toggle(task_id):
    """API endpoint to toggle task completion status"""
    try:
        logger.info(f"Toggle task API called: {task_id}")
        
        # Build task manager
        manager = TaskManager()
        manager.scan_tasks()
        
        # Toggle the task
        result = manager.toggle_task(task_id)
        
        return jsonify(result)
        
    except Exception as e:
        logger.error(f"Task toggle API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/tasks/<task_id>/detail')
def api_task_detail(task_id):
    """API endpoint to get detailed task information"""
    try:
        logger.info(f"Task detail API called: {task_id}")
        
        # Build task manager
        manager = TaskManager()
        manager.scan_tasks()
        
        # Get task detail
        detail = manager.get_task_detail(task_id)
        
        if detail:
            return jsonify(detail)
        else:
            return jsonify({'error': 'Task not found'}), 404
        
    except Exception as e:
        logger.error(f"Task detail API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


@app.route('/api/tasks/<task_id>/update', methods=['POST'])
def api_task_update(task_id):
    """API endpoint to update task text"""
    try:
        logger.info(f"Update task API called: {task_id}")
        
        # Get new text from request
        data = request.get_json()
        if not data or 'text' not in data:
            return jsonify({'error': 'New text required'}), 400
        
        new_text = data['text']
        
        # Build task manager
        manager = TaskManager()
        manager.scan_tasks()
        
        # Update the task
        result = manager.update_task_text(task_id, new_text)
        
        return jsonify(result)
        
    except Exception as e:
        logger.error(f"Task update API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500


# ============================================================================
# Helper Functions
# ============================================================================

def get_file_preview(filepath: str, max_chars: int = 200) -> str:
    """Get preview of file content"""
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read(max_chars)
            # Remove markdown headers
            content = content.replace('#', '').strip()
            return content[:max_chars] + '...' if len(content) > max_chars else content
    except Exception:
        return ""


def get_note_stats() -> Dict[str, Any]:
    """Get note statistics"""
    try:
        search_dirs = ["Areas", "Projects", "Resources", "Knowledge", "Templates"]
        
        total_notes = 0
        total_words = 0
        total_tasks = 0
        completed_tasks = 0
        recent_notes = []
        
        for search_dir in search_dirs:
            if os.path.exists(search_dir):
                for root, dirs, files in os.walk(search_dir):
                    for file in files:
                        if file.endswith('.md'):
                            file_path = os.path.join(root, file)
                            try:
                                with open(file_path, 'r', encoding='utf-8') as f:
                                    content = f.read()
                                    total_notes += 1
                                    total_words += len(content.split())
                                    total_tasks += content.count('- [ ]')
                                    completed_tasks += content.count('- [x]')
                                
                                # Track recent notes
                                stat = os.stat(file_path)
                                if datetime.fromtimestamp(stat.st_mtime) > datetime.now() - timedelta(days=7):
                                    recent_notes.append(file_path)
                            except Exception:
                                pass
        
        return {
            'total_notes': total_notes,
            'total_words': total_words,
            'total_tasks': total_tasks,
            'completed_tasks': completed_tasks,
            'pending_tasks': total_tasks - completed_tasks,
            'completion_rate': round((completed_tasks / total_tasks * 100) if total_tasks > 0 else 0, 1),
            'recent_notes': len(recent_notes),
            'avg_words_per_note': round(total_words / total_notes) if total_notes > 0 else 0
        }
    except Exception as e:
        logger.error(f"Error getting note stats: {e}")
        return {}


def get_search_stats() -> Dict[str, Any]:
    """Get search statistics"""
    try:
        engine = get_search_engine()
        if engine:
            return {
                'indexed_notes': len(engine.embeddings_cache),
                'total_words_indexed': sum(m.get('word_count', 0) for m in engine.metadata.values()),
                'last_indexed': max((m.get('indexed_at', '') for m in engine.metadata.values()), default='Never')
            }
        return {}
    except Exception as e:
        logger.error(f"Error getting search stats: {e}")
        return {}


def get_system_stats() -> Dict[str, Any]:
    """Get system statistics"""
    try:
        manager = get_index_manager()
        status = manager.get_index_status() if manager else {}
        
        return {
            'semantic_index_age_days': status.get('semantic', {}).get('age_days', None),
            'semantic_index_fresh': not status.get('semantic', {}).get('stale', True),
            'json_index_age_days': status.get('json', {}).get('age_days', None),
            'json_index_fresh': not status.get('json', {}).get('stale', True),
            'auto_refresh_enabled': status.get('auto_refresh', {}).get('enabled', False)
        }
    except Exception as e:
        logger.error(f"Error getting system stats: {e}")
        return {}


# ============================================================================
# Error Handlers
# ============================================================================

@app.errorhandler(404)
def not_found(error):
    """Handle 404 errors"""
    logger.warning(f"404 error: {request.url}")
    return render_template('error.html', 
                         error="Page not found", 
                         error_code=404), 404


@app.errorhandler(500)
def internal_error(error):
    """Handle 500 errors"""
    logger.error(f"500 error: {error}", exc_info=True)
    return render_template('error.html', 
                         error="Internal server error", 
                         error_code=500), 500


# ============================================================================
# Main
# ============================================================================

def main():
    """Run the Flask application"""
    import argparse
    
    parser = argparse.ArgumentParser(description="Second Brain Web Dashboard")
    parser.add_argument('--host', default='127.0.0.1', help='Host to bind to')
    parser.add_argument('--port', type=int, default=5000, help='Port to bind to')
    parser.add_argument('--debug', action='store_true', help='Enable debug mode')
    parser.add_argument('--no-browser', action='store_true', help='Don\'t open browser')
    
    args = parser.parse_args()
    
    print("=" * 60)
    print("🧠 Second Brain Web Dashboard")
    print("=" * 60)
    print(f"Starting server at http://{args.host}:{args.port}")
    print("Press Ctrl+C to stop")
    print("=" * 60)
    
    logger.info(f"Starting web dashboard on {args.host}:{args.port}")
    
    # Open browser
    if not args.no_browser:
        import webbrowser
        import threading
        def open_browser():
            import time
            time.sleep(1.5)
            webbrowser.open(f'http://{args.host}:{args.port}')
        threading.Thread(target=open_browser, daemon=True).start()
    
    try:
        app.run(host=args.host, port=args.port, debug=args.debug)
    except KeyboardInterrupt:
        print("\n\n⚠️  Server stopped by user")
        logger.info("Server stopped by user")
    except Exception as e:
        print(f"\n❌ Server error: {e}")
        logger.error(f"Server error: {e}", exc_info=True)
        sys.exit(1)


if __name__ == '__main__':
    main()

