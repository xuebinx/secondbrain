# Task Management System Guide

## Overview

The Task Management System automatically extracts and aggregates all tasks from your Second Brain notes, providing a unified view of your productivity across all areas of life.

## Features

### 🎯 **Automatic Task Extraction**
- Parses markdown files for task patterns
- Supports checkbox tasks: `- [ ]` and `- [x]`
- Supports numbered tasks: `1. [ ]` and `1. [x]`
- Extracts priority, tags, due dates, and assignees

### 📊 **Comprehensive Analytics**
- Task statistics and completion rates
- Priority breakdown (High, Medium, Low)
- Area-based task distribution
- Overdue task tracking
- Recent activity monitoring

### 🔍 **Advanced Filtering**
- Filter by status (pending/completed)
- Filter by priority level
- Filter by area (Work, Personal, Health, etc.)
- Search tasks by content
- Filter by tags

### 📱 **Web Interface**
- Beautiful, responsive task dashboard
- Real-time filtering and sorting
- **Interactive task completion** (toggle checkboxes)
- **Edit tasks** directly from the UI
- **Extended context viewing** (±10 lines around task)
- Task detail modals with full information
- Export functionality
- Quick action buttons
- Direct links to source notes

## Task Syntax

### Basic Task Format
```markdown
- [ ] Task description
- [x] Completed task
```

### Numbered Tasks
```markdown
1. [ ] First task
2. [x] Completed task
3. [ ] Another task
```

### Priority Indicators
The system automatically detects priority from task text:
- **High Priority**: "urgent", "asap", "critical", "high priority"
- **Low Priority**: "low priority", "someday", "maybe"
- **Medium Priority**: "medium", "normal" (default)

### Tags
Add tags using `#tag` syntax:
```markdown
- [ ] Review project proposal #work #urgent
- [x] Buy groceries #personal #shopping
```

### Due Dates
Specify due dates using various formats:
```markdown
- [ ] Finish report @2025-10-20
- [ ] Call client due:2025-10-20
- [ ] Submit proposal by 2025-10-20
```

### Assignees
Assign tasks using `@username`:
```markdown
- [ ] Review code @john
- [ ] Update documentation @sarah
```

## Command Line Usage

### Basic Commands
```bash
# Show task statistics
./Scripts/tasks.sh stats

# List all tasks
./Scripts/tasks.sh list

# Show in table format
./Scripts/tasks.sh list --format table

# Show overdue tasks
./Scripts/tasks.sh overdue

# Show high priority tasks
./Scripts/tasks.sh high-priority
```

### Filtering
```bash
# Filter by status
./Scripts/tasks.sh status pending
./Scripts/tasks.sh status completed

# Filter by priority
./Scripts/tasks.sh priority High
./Scripts/tasks.sh priority Medium
./Scripts/tasks.sh priority Low

# Filter by area
./Scripts/tasks.sh area Work
./Scripts/tasks.sh area Personal

# Search tasks
./Scripts/tasks.sh search "meeting"
./Scripts/tasks.sh search "urgent"
```

### Export
```bash
# Export to JSON
./Scripts/tasks.sh list --output tasks.json

# Export to CSV (via web interface)
# Use the Export button in the web dashboard
```

## Web Interface

### Dashboard Features

#### 📊 **Task Overview**
- Total tasks count
- Completed vs pending breakdown
- Completion rate percentage
- Overdue tasks count
- High priority tasks count

#### 🔍 **Filtering Controls**
- **Status Filter**: All, Pending, Completed
- **Priority Filter**: All, High, Medium, Low
- **Area Filter**: All areas from your Second Brain
- **Search**: Text search across all tasks
- **Sort By**: Created date, Priority, Area, Status, Due date

#### ⚡ **Quick Actions**
- **Show Overdue**: Display all overdue tasks
- **High Priority**: Show high priority tasks
- **Completed**: View completed tasks
- **Export**: Download tasks as CSV

#### 📋 **Task List**
- Color-coded by priority
- Status indicators
- Area tags
- Due date information
- Source note links
- Context preview
- Click for detailed view

### Task Detail Modal
- Full task information
- Extended source context (±10 lines)
- Tags and metadata
- Due date and assignee
- **Action buttons:**
  - ✅ **Mark as Complete/Incomplete** - Toggle task status
  - ✏️ **Edit Task** - Modify task text
  - 📄 **Open Note** - View full source note
- Updates are saved directly to the source markdown file

## API Endpoints

### Get Tasks
```http
GET /api/tasks
GET /api/tasks?status=pending
GET /api/tasks?priority=High
GET /api/tasks?area=Work
GET /api/tasks?search=meeting
```

### Task Statistics
```http
GET /api/tasks/stats
```

### Specialized Views
```http
GET /api/tasks/overdue
GET /api/tasks/high-priority
GET /api/tasks/area/Work
GET /api/tasks/search?q=meeting
```

### Task Actions
```http
POST /api/tasks/<task_id>/toggle        # Toggle completion status
GET  /api/tasks/<task_id>/detail        # Get extended task details
POST /api/tasks/<task_id>/update        # Update task text
     Body: { "text": "New task text" }
```

## Task Areas

The system automatically categorizes tasks based on their location:

- **Work**: Tasks from `Areas/Work/` notes
- **Personal**: Tasks from `Areas/Personal/` notes
- **Health**: Tasks from `Areas/Health/` notes
- **Learning**: Tasks from `Areas/Learning/` notes
- **Relationships**: Tasks from `Areas/Relationships/` notes
- **Finance**: Tasks from `Areas/Finance/` notes
- **Kids**: Tasks from `Areas/Kids/` notes
- **Project**: Tasks from `Projects/` notes
- **Resource**: Tasks from `Resources/` notes
- **Knowledge**: Tasks from `Knowledge/` notes
- **Template**: Tasks from `Templates/` notes

## Best Practices

### 1. **Consistent Task Format**
Use the standard checkbox format for all tasks:
```markdown
- [ ] Task description
```

### 2. **Priority Indicators**
Include priority keywords in task descriptions:
```markdown
- [ ] URGENT: Fix critical bug
- [ ] Low priority: Update documentation
- [ ] ASAP: Call client
```

### 3. **Use Tags**
Tag tasks for better organization:
```markdown
- [ ] Review proposal #work #meeting #urgent
- [ ] Buy groceries #personal #shopping
```

### 4. **Set Due Dates**
Add due dates for time-sensitive tasks:
```markdown
- [ ] Submit report @2025-10-20
- [ ] Schedule meeting due:2025-10-25
```

### 5. **Assign Tasks**
Use assignees for team tasks:
```markdown
- [ ] Code review @john
- [ ] Design mockup @sarah
```

### 6. **Regular Reviews**
- Check overdue tasks daily
- Review high priority tasks weekly
- Use the web dashboard for quick overviews
- Click checkboxes to complete tasks instantly
- View extended context to verify if tasks are still relevant

### 7. **Interactive Task Management**
- **Click checkbox** to toggle completion status
- **Click task text** to view detailed context
- **Click edit button** to modify task text
- **Click eye icon** to view full details
- **Click external link** to open source note

## Integration with Second Brain

### Note Linking
Tasks automatically link back to their source notes, allowing you to:
- View full context around tasks
- Edit tasks directly in notes
- Maintain task history

### Area Organization
Tasks are organized by the same areas as your notes:
- Work tasks in Work area
- Personal tasks in Personal area
- Project tasks in Projects area

### Search Integration
Tasks are searchable through:
- The main search interface
- Task-specific search filters
- Command line search tools

## Troubleshooting

### No Tasks Found
1. Check that your notes contain properly formatted tasks
2. Ensure tasks use `- [ ]` or `- [x]` format
3. Verify notes are in the correct directories

### Missing Areas
1. Check that notes are in the expected directory structure
2. Verify area names match the system expectations
3. Check for typos in directory names

### Performance Issues
1. Large note collections may take time to scan
2. Use filters to reduce the number of tasks displayed
3. Consider organizing notes into subdirectories

### Export Issues
1. Ensure you have write permissions in the output directory
2. Check that the output file doesn't already exist
3. Use the web interface for easier export

## Advanced Usage

### Custom Task Patterns
The system can be extended to recognize custom task patterns by modifying the `_parse_task_line` method in `task_manager.py`.

### Integration with External Tools
The JSON API allows integration with external task management tools:
- Import tasks into other systems
- Sync with calendar applications
- Generate reports and analytics

### Automation
Use the command-line interface in scripts:
```bash
#!/bin/bash
# Daily task report
./Scripts/tasks.sh stats > daily_report.txt
./Scripts/tasks.sh overdue >> daily_report.txt
```

## Future Enhancements

- Task completion tracking over time
- Recurring task detection
- Task dependency mapping
- Integration with calendar systems
- Mobile app support
- Team collaboration features

---

The Task Management System transforms your Second Brain into a powerful productivity hub, giving you complete visibility and control over all your tasks across every area of your life.
