# 🌐 Web Dashboard Guide

## Overview

The Second Brain Web Dashboard provides a modern, accessible web interface for searching, viewing, and managing your personal knowledge base.

## 🚀 Quick Start

### Installation

```bash
# Install web dependencies
pip3 install flask flask-cors

# Or install all requirements
pip3 install -r requirements.txt
```

### Start the Server

```bash
# Start with default settings (http://127.0.0.1:5000)
./Scripts/start_web.sh

# Custom port
./Scripts/start_web.sh --port 8080

# Enable debug mode
./Scripts/start_web.sh --debug

# Allow external access
./Scripts/start_web.sh --host 0.0.0.0 --port 5000
```

The dashboard will automatically open in your default browser.

## 📱 Features

### 1. Dashboard (Homepage)

**Features:**
- 📊 **Statistics Overview**: Total notes, tasks, completion rates
- 🔄 **Index Status**: Real-time index freshness monitoring
- 📝 **Recent Notes**: Quick access to recently modified notes
- ⚡ **Quick Actions**: One-click access to common operations

**Statistics Shown:**
- Total Notes
- Pending Tasks
- Completion Rate
- Recent Notes (last 7 days)
- Indexed Notes
- Index Freshness

### 2. Semantic Search

**Features:**
- 🔍 **AI-Powered Search**: Understands meaning, not just keywords
- 🎯 **Configurable Results**: Adjust number of results and minimum score
- 📊 **Relevance Scoring**: See match percentage for each result
- 👀 **Content Preview**: See note previews in results
- ⌨️ **Keyboard Shortcut**: Ctrl+K (Cmd+K) for quick search

**How to Use:**
1. Enter your search query
2. Adjust number of results (5, 10, 20, 50)
3. Set minimum score threshold (0%, 20%, 30%, 50%)
4. Click Search or press Enter
5. Results show with relevance scores and previews

**Example Queries:**
- "productivity tips"
- "machine learning projects"
- "weekly goals and planning"
- "health and wellness notes"

### 3. Notes Browser

**Features:**
- 📁 **Browse All Notes**: View all markdown files
- 🔍 **Filter by Name**: Real-time filtering
- 📊 **Sort Options**: By modified, created, name, or size
- 📋 **Note Preview**: View note details and metadata
- 🗂️ **Area Tags**: Visual categorization by area

**Sorting Options:**
- **Modified**: Newest first (default)
- **Created**: Newest first
- **Name**: Alphabetical (A-Z)
- **Size**: Largest first

### 4. Settings

**View Configuration:**
- User information
- Search settings
- Review preferences
- Advanced features
- System status

**Actions:**
- Run setup wizard
- Refresh settings
- View preferences

## 🛠️ API Endpoints

### Search API

```bash
POST /api/search
Content-Type: application/json

{
  "query": "machine learning",
  "top_k": 10,
  "min_score": 0.0
}

Response:
{
  "query": "machine learning",
  "results": [...],
  "count": 10
}
```

### Notes API

```bash
GET /api/notes

Response:
{
  "notes": [...],
  "count": 125
}
```

### Statistics API

```bash
GET /api/stats

Response:
{
  "notes": {
    "total_notes": 125,
    "total_words": 45000,
    "total_tasks": 50,
    "completed_tasks": 30,
    "completion_rate": 60.0
  },
  "search": {...},
  "system": {...}
}
```

### Index Status API

```bash
GET /api/index/status

Response:
{
  "semantic": {
    "stale": false,
    "age_days": 2,
    "max_age_days": 7
  },
  "json": {...},
  "performance": {...}
}
```

### Rebuild Index API

```bash
POST /api/rebuild
Content-Type: application/json

{
  "force": false
}

Response:
{
  "status": "success",
  "message": "Index rebuilt successfully"
}
```

## ⌨️ Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `Ctrl+K` / `Cmd+K` | Quick search (from any page) |
| `Enter` | Execute search |
| `Esc` | Clear search input |

## 🎨 Customization

### Changing the Port

```bash
# Use custom port
./Scripts/start_web.sh --port 8080
```

### Enabling Debug Mode

```bash
# Debug mode shows detailed error messages
./Scripts/start_web.sh --debug
```

### External Access

```bash
# Allow access from other devices on network
./Scripts/start_web.sh --host 0.0.0.0 --port 5000

# Access from: http://<your-ip>:5000
```

### Customizing Colors

Edit `web/static/css/style.css`:

```css
:root {
    --primary-color: #6366f1;  /* Change primary color */
    --secondary-color: #8b5cf6; /* Change secondary color */
    /* ... */
}
```

## 🔒 Security Considerations

### Local Access Only (Default)

```bash
# Binds to 127.0.0.1 (localhost only)
./Scripts/start_web.sh
```

### Network Access

```bash
# Only enable if needed and on trusted network
./Scripts/start_web.sh --host 0.0.0.0

# Add authentication if exposing publicly (not included)
```

### Production Deployment

For production use, consider:
- Using a production WSGI server (gunicorn, uwsgi)
- Adding HTTPS/SSL certificates
- Implementing authentication
- Setting up reverse proxy (nginx, Apache)
- Using Docker for deployment

## 🐳 Docker Deployment

### Using Docker

```bash
# Build and start
./Scripts/docker-setup.sh setup

# Access dashboard
# Add port mapping in docker-compose.yml first
```

### Docker Compose Configuration

```yaml
services:
  second-brain:
    ports:
      - "5000:5000"  # Map container port to host
    command: python3 web_app.py --host 0.0.0.0
```

## 📊 Performance

### Resource Usage
- **Memory**: ~200-300MB (including model)
- **CPU**: Low (idle), Medium (during search)
- **Disk**: Minimal (logs only)

### Response Times
- **Dashboard Load**: < 1 second
- **Search**: 1-3 seconds (first time), < 1 second (cached)
- **Notes List**: < 500ms
- **Stats API**: < 100ms

### Optimization Tips
- Keep index fresh for faster searches
- Limit results to improve response time
- Use caching for frequently accessed data
- Deploy with production WSGI server

## 🐛 Troubleshooting

### Port Already in Use

```bash
# Error: Address already in use
# Solution: Use different port
./Scripts/start_web.sh --port 8080

# Or kill existing process
lsof -ti:5000 | xargs kill
```

### Flask Not Found

```bash
# Install Flask
pip3 install flask flask-cors

# Or install all dependencies
pip3 install -r requirements.txt
```

### Search Not Working

```bash
# Check if semantic search is set up
python3 Scripts/semantic_search.py --stats

# Build index if needed
./Scripts/rebuild_index.sh
```

### Cannot Access from Other Devices

```bash
# Allow network access
./Scripts/start_web.sh --host 0.0.0.0

# Check firewall settings
# Make sure port is allowed through firewall
```

### Templates Not Found

```bash
# Check directory structure
ls -la web/templates/

# Ensure all template files exist:
# - base.html
# - dashboard.html
# - search.html
# - notes.html
# - settings.html
# - error.html
```

## 📁 File Structure

```
Second Brain/
├── web_app.py                    # Main Flask application
├── Scripts/
│   └── start_web.sh             # Web server startup script
├── web/
│   ├── templates/               # HTML templates
│   │   ├── base.html           # Base template
│   │   ├── dashboard.html      # Dashboard page
│   │   ├── search.html         # Search page
│   │   ├── notes.html          # Notes browser
│   │   ├── settings.html       # Settings page
│   │   └── error.html          # Error page
│   └── static/                  # Static assets
│       ├── css/
│       │   └── style.css       # Main stylesheet
│       └── js/
│           └── main.js         # Main JavaScript
└── logs/
    └── second_brain.log        # Application logs
```

## 🔧 Advanced Usage

### Production Deployment with Gunicorn

```bash
# Install gunicorn
pip3 install gunicorn

# Run with gunicorn (production)
gunicorn -w 4 -b 0.0.0.0:5000 web_app:app

# With more workers
gunicorn -w 8 -b 0.0.0.0:5000 --timeout 120 web_app:app
```

### Reverse Proxy with Nginx

```nginx
# /etc/nginx/sites-available/secondbrain

server {
    listen 80;
    server_name secondbrain.local;

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
    
    location /static {
        alias /path/to/second-brain/web/static;
    }
}
```

### Systemd Service (Linux)

```ini
# /etc/systemd/system/secondbrain.service

[Unit]
Description=Second Brain Web Dashboard
After=network.target

[Service]
Type=simple
User=your-user
WorkingDirectory=/path/to/second-brain
ExecStart=/usr/bin/python3 /path/to/second-brain/web_app.py --host 0.0.0.0
Restart=always

[Install]
WantedBy=multi-user.target
```

```bash
# Enable and start service
sudo systemctl enable secondbrain
sudo systemctl start secondbrain
sudo systemctl status secondbrain
```

## 🎓 Development

### Adding New Pages

1. Create template in `web/templates/mypage.html`
2. Add route in `web_app.py`:
```python
@app.route('/mypage')
def my_page():
    return render_template('mypage.html')
```
3. Add navigation link in `base.html`

### Adding New API Endpoints

```python
@app.route('/api/myendpoint', methods=['POST'])
def api_my_endpoint():
    try:
        data = request.get_json()
        # Process data
        return jsonify({'status': 'success'})
    except Exception as e:
        logger.error(f"API error: {e}", exc_info=True)
        return jsonify({'error': str(e)}), 500
```

### Hot Reload (Development)

```bash
# Enable debug mode for hot reload
./Scripts/start_web.sh --debug

# Changes to Python files will auto-reload
# Changes to templates/static files need browser refresh
```

## 📚 Related Documentation

- [Main README](README.md)
- [Semantic Search Guide](SEMANTIC_SEARCH_GUIDE.md)
- [Docker Guide](DOCKER_GUIDE.md)
- [Logging Guide](LOGGING_AND_ERROR_HANDLING.md)

---

**Last Updated**: October 16, 2025  
**Version**: 1.0  
**Status**: ✅ Production Ready  
**Framework**: Flask 2.3+
