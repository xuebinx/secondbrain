# 🗑️ Note Deletion Guide

## Overview

Your Second Brain system now has comprehensive note deletion functionality across web UI, API, and command-line interfaces!

---

## ✅ What's Been Implemented

### 1. **Web UI Deletion** (`/notes` page)
- **Delete buttons** on each note card
- **Delete button** in the note viewer modal
- **Confirmation prompt** before deletion
- **Success/error notifications**
- **Automatic page refresh** after deletion

### 2. **API Endpoint** (`/api/notes/delete`)
- **POST method** for deleting notes
- **Security validation**:
  - Only allows deletion of `.md` files
  - Restricts deletion to authorized directories:
    - `Areas/`
    - `Projects/`
    - `Resources/`
    - `Knowledge/`
- **Error handling** for missing files, unauthorized paths, etc.

### 3. **Command-Line Script** (`Scripts/delete_note.sh`)
- **Safe deletion** with confirmation prompts
- **File validation** and security checks
- **Helpful error messages**
- **Force mode** (`--force` flag) to skip confirmation

---

## 🎯 How to Use

### Method 1: Web UI (Recommended)

1. Navigate to the **Notes** page (`/notes`)
2. Find the note you want to delete
3. Click the **Delete** button (red trash icon)
4. Confirm the deletion in the prompt
5. The note will be deleted and the page will refresh

**Alternative**: Open a note in the viewer modal, then click the **Delete** button in the modal actions.

### Method 2: Command-Line

```bash
# Basic usage (with confirmation)
./Scripts/delete_note.sh "Areas/Personal/my_note.md"

# With force flag (skip confirmation)
./Scripts/delete_note.sh "Projects/Active/project.md" --force

# Get help
./Scripts/delete_note.sh --help
```

### Method 3: API (For Developers)

```bash
curl -X POST http://localhost:5000/api/notes/delete \
  -H "Content-Type: application/json" \
  -d '{"filepath": "Areas/Personal/my_note.md"}'
```

---

## 🔒 Security Features

1. **Directory Restrictions**: Only notes in authorized directories can be deleted
2. **File Type Validation**: Only `.md` files can be deleted
3. **Confirmation Prompts**: Both web UI and CLI require confirmation
4. **Error Handling**: Comprehensive error messages for various failure scenarios

---

## ⚠️ Important Notes

### Before Deleting
- **Backup important notes** before deletion
- Deletion is **permanent** and **cannot be undone**
- The semantic search index will automatically remove deleted notes on next rebuild

### What Gets Deleted
- Only the note file itself is deleted
- No linked notes are affected
- The note disappears from search results after index rebuild

### What Can't Be Deleted
- Files outside `Areas/`, `Projects/`, `Resources/`, or `Knowledge/`
- Non-markdown files (`.py`, `.sh`, `.yaml`, etc.)
- Protected system files

---

## 🧪 Testing

To test the deletion functionality:

1. **Create a test note**:
   ```bash
   ./Scripts/create_note.sh "Test Delete Note" "Personal"
   ```

2. **Delete via web UI**:
   - Go to `/notes`
   - Find "Test Delete Note"
   - Click Delete and confirm

3. **Or delete via CLI**:
   ```bash
   ./Scripts/delete_note.sh "Areas/Personal/test_delete_note.md"
   ```

4. **Verify deletion**:
   - Check that the file no longer exists
   - Refresh the notes page to confirm removal

---

## 📝 Technical Details

### Files Modified
- `web_app.py` - Added `/api/notes/delete` endpoint
- `web/templates/notes.html` - Added delete buttons and JavaScript function
- `web/static/css/style.css` - Added `.btn-danger` styling

### Files Created
- `Scripts/delete_note.sh` - Command-line deletion script
- `NOTE_DELETION_GUIDE.md` - This guide

### Integration Points
- Semantic search automatically detects deleted notes during rebuild
- Note graph will update to reflect deleted notes
- Web dashboard stats will update after deletion

---

## 💡 Tips

1. **Regular Cleanup**: Use deletion to remove outdated or duplicate notes
2. **Safety First**: Always review notes before deleting
3. **Archive Instead**: Consider moving notes to `Archive/` instead of deleting
4. **Search First**: Use semantic search to find notes before deletion

---

## 🐛 Troubleshooting

### "Unauthorized deletion path" Error
- **Cause**: Trying to delete a file outside allowed directories
- **Solution**: Ensure the file is in `Areas/`, `Projects/`, `Resources/`, or `Knowledge/`

### "Only markdown files can be deleted" Error
- **Cause**: File doesn't have `.md` extension
- **Solution**: Only `.md` files can be deleted through the web UI

### File Still Showing After Deletion
- **Cause**: Web page cache or index not updated
- **Solution**: Refresh the page or rebuild the search index

---

## 📚 Related Documentation

- [WEB_UI_NOTE_CREATION_GUIDE.md](WEB_UI_NOTE_CREATION_GUIDE.md) - How to create notes
- [SEMANTIC_SEARCH_GUIDE.md](SEMANTIC_SEARCH_GUIDE.md) - Search functionality
- [NOTE_GRAPH_GUIDE.md](NOTE_GRAPH_GUIDE.md) - Note linking and graphs

---

**Happy organizing! 🧠✨**

