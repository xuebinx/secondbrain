# Task Management Quick Reference

## 🚀 Quick Start
```bash
# View all tasks
./Scripts/tasks.sh list

# Show statistics
./Scripts/tasks.sh stats

# Web interface
http://127.0.0.1:5001/tasks
```

## 🎯 Task Actions (Web UI)

| Action | How To | Result |
|--------|--------|--------|
| **Complete Task** | Click checkbox | Toggles `[ ]` ↔ `[x]` in source file |
| **View Context** | Click task text or 👁️ icon | Shows ±10 lines from source note |
| **Edit Task** | Click ✏️ icon | Updates task text in source file |
| **Open Note** | Click 🔗 icon | Opens full source note |
| **View Details** | Click task text | Full modal with all task info |

## 🔍 Filters & Search

| Filter | Options | Use Case |
|--------|---------|----------|
| **Status** | All, Pending, Completed | See what's done/todo |
| **Priority** | All, High, Medium, Low | Focus on urgent tasks |
| **Area** | Work, Personal, Health, etc. | Organize by life area |
| **Search** | Any text | Find specific tasks |

## ⚡ Quick Actions

| Button | Action | Shortcut |
|--------|--------|----------|
| 🔥 **Show Overdue** | Display overdue tasks | None |
| ⚠️ **High Priority** | Show high priority only | None |
| ✅ **Completed** | View completed tasks | None |
| 📥 **Export** | Download as CSV | None |
| 🔄 **Refresh** | Reload all tasks | F5 |

## 📝 Task Syntax

```markdown
# Basic
- [ ] Pending task
- [x] Completed task

# With Priority (automatic detection)
- [ ] URGENT: Fix bug        # High
- [ ] Review code             # Medium (default)
- [ ] Low priority: cleanup   # Low

# With Tags
- [ ] Complete report #work #urgent

# With Due Date
- [ ] Submit proposal @2025-10-25
- [ ] Call client due:2025-10-25

# With Assignee
- [ ] Code review @john

# Complete Example
- [ ] URGENT: Complete Q4 report #work #finance @2025-10-20 @sarah
```

## 📊 Dashboard Stats

| Metric | Description |
|--------|-------------|
| **Total Tasks** | All tasks in system |
| **Completed** | Tasks marked as done |
| **Pending** | Tasks still to do |
| **Completion Rate** | % of tasks completed |
| **Overdue** | Past due date tasks |
| **High Priority** | Urgent tasks pending |

## 🔧 Command Line

```bash
# Statistics
./Scripts/tasks.sh stats

# List tasks
./Scripts/tasks.sh list
./Scripts/tasks.sh list --format table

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

# Show overdue
./Scripts/tasks.sh overdue

# Show high priority
./Scripts/tasks.sh high-priority

# Export to file
./Scripts/tasks.sh list --output tasks.json
```

## 🎨 Visual Indicators

### Task Status
- ☑️ **Empty checkbox** = Pending
- ✅ **Checked checkbox** = Completed
- ~~Strikethrough~~ = Completed task text

### Priority Borders
- **Red border** = High priority
- **Yellow border** = Medium priority
- **Green border** = Low priority

### Status Badges
- 🟡 **Yellow badge** = Pending
- 🟢 **Green badge** = Completed

## 💡 Pro Tips

1. **Verify Context First**: Always view context for old tasks
2. **Batch Complete**: Use filters to focus on one area at a time
3. **Update Not Delete**: Edit unclear tasks instead of completing them
4. **Regular Reviews**: Check overdue and high priority daily
5. **Use Tags**: Tag related tasks for easy filtering
6. **Set Due Dates**: Add @YYYY-MM-DD for time-sensitive tasks

## 🔄 Workflow Templates

### Daily Review
```
1. Open /tasks
2. Click "Show Overdue"
3. View context → Complete or update
4. Click "High Priority"
5. Work through urgent items
6. Check completion rate
```

### Weekly Planning
```
1. Filter by area (e.g., "Work")
2. Review all pending tasks
3. Update priorities as needed
4. Set due dates for upcoming tasks
5. Complete outdated tasks
6. Export for external planning
```

### Task Cleanup
```
1. Filter "Pending"
2. Sort by "Created Date" (oldest first)
3. For each old task:
   - View context
   - Still relevant? Keep it
   - Completed? Check the box
   - Unclear? Edit description
   - No longer needed? Mark complete
```

## 📍 Keyboard Shortcuts

| Key | Action |
|-----|--------|
| **F5** | Refresh tasks |
| **Esc** | Close modal |
| **Ctrl+F** | Focus search |

## 🆘 Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| Task won't toggle | Refresh page, check file permissions |
| Context not showing | Task may have moved, refresh and retry |
| Changes not saving | Check web server logs for errors |
| Stats not updating | Click refresh button |
| Slow loading | Many tasks? Use filters to narrow down |

## 📱 Access Points

| Interface | URL | Purpose |
|-----------|-----|---------|
| **Web Dashboard** | http://127.0.0.1:5001/tasks | Interactive UI |
| **API Stats** | http://127.0.0.1:5001/api/tasks/stats | JSON statistics |
| **API Tasks** | http://127.0.0.1:5001/api/tasks | JSON task list |
| **Command Line** | ./Scripts/tasks.sh | Terminal access |

## 🎯 Common Use Cases

### "I need to see what's urgent today"
```
1. Open /tasks
2. Click "High Priority" button
3. Review list
4. Complete what you can
```

### "Is this old task still relevant?"
```
1. Click task text
2. Read extended context (±10 lines)
3. Decide: keep, update, or complete
```

### "I want to focus on work tasks"
```
1. Set Area filter to "Work"
2. Set Status to "Pending"
3. Sort by "Priority"
4. Work through the list
```

### "I need to clean up completed tasks"
```
1. Set Status to "Completed"
2. Review each task
3. If old: good to leave as history
4. Export if needed for records
```

---

**Remember**: All changes in the web UI are saved directly to your markdown files. Your task management is integrated seamlessly with your Second Brain notes!
