# Second Brain - Personal Knowledge Management System

A comprehensive personal knowledge management system designed to capture, organize, and retrieve information efficiently using natural language processing and automation.

## 🏗️ Structure Overview

```
Second Brain/
├── 📁 Areas/           # Life areas and domains
├── 📁 Projects/        # Active projects and initiatives
├── 📁 Resources/       # Reference materials and tools
├── 📁 Archive/         # Completed projects and old notes
├── 📁 Templates/       # Note templates and structures
├── 📁 Scripts/         # Automation and utility scripts
├── 📁 Config/          # Configuration files
└── 📁 Knowledge/       # Core knowledge base
```

## 🚀 Quick Start

### Interactive Setup (Recommended)
```bash
# Run interactive setup wizard
./Scripts/setup.sh

# Or run wizard separately
./Scripts/setup_wizard.sh
```

The wizard will guide you through:
- Personal information
- Work preferences  
- Review scheduling
- Note-taking style
- Search configuration
- Advanced features

### Basic Usage
1. **Create Note**: `./Scripts/create_note.sh "Title" "Area"` 
2. **Search**: `./Scripts/search.sh -s "query"` for semantic search
3. **Daily Note**: `./Scripts/daily_note.sh` for today's note
4. **Weekly Review**: `./Scripts/weekly_review.sh`

### Web Dashboard (NEW!)
```bash
# Start web interface
./Scripts/start_web.sh

# Access at: http://127.0.0.1:5000
```

**Web Features:**
- 🌐 Modern web interface
- 🔍 Interactive search with real-time results
- 📊 Statistics dashboard
- 📝 Notes browser
- ⚙️ Settings management

See **[WEB_DASHBOARD_GUIDE.md](WEB_DASHBOARD_GUIDE.md)** for complete web dashboard documentation and **[SETUP_WIZARD_GUIDE.md](SETUP_WIZARD_GUIDE.md)** for setup wizard details.

## 🔧 Automation Features

- **Smart File Creation**: Automatic metadata, tags, and linking
- **Natural Language Processing**: AI-powered search and categorization
- **Template System**: Pre-built structures for different note types
- **Auto-linking**: Automatic connection between related notes
- **Daily Notes**: Automated daily note creation with prompts

## 📝 Note Types

- **Daily Notes**: Daily reflections and tasks
- **Project Notes**: Project planning and progress
- **Meeting Notes**: Meeting summaries and action items
- **Research Notes**: Research findings and sources
- **Book Notes**: Book summaries and insights
- **Idea Notes**: Quick ideas and concepts

## 🎯 Areas of Focus

- **Work**: Professional development and projects
- **Personal**: Personal goals and development
- **Health**: Physical and mental well-being
- **Learning**: Skills and knowledge acquisition
- **Relationships**: Personal and professional connections
- **Finance**: Financial planning and management
- **Kids**: Family and children-related notes

## 🔍 Search & Retrieval

- **Full-text Search**: Search across all notes and content
- **Tag-based Filtering**: Filter by tags and categories
- **Semantic Search**: 🆕 AI-powered content understanding (runs locally, no API costs!)
- **Link Navigation**: Navigate through connected notes

### 🧠 Semantic Search (NEW!)

Intelligent search that understands meaning, not just keywords:

```bash
# Setup (one time)
pip install -r requirements.txt
./Scripts/rebuild_index.sh

# Semantic search
./Scripts/search.sh -s "productivity tips"
./Scripts/search.sh -s "how to learn faster"
```

**Features:**
- ✅ Understands context and meaning
- ✅ Finds related concepts automatically
- ✅ 100% local (privacy-first)
- ✅ No API costs

See [SEMANTIC_SEARCH_GUIDE.md](SEMANTIC_SEARCH_GUIDE.md) for full documentation.

## 📱 Usage Examples

```bash
# Create a new project note
./Scripts/create_note.sh "Website Redesign" "Projects" "Work"

# Regular search (exact matches)
./Scripts/search.sh "machine learning projects"

# Semantic search (understands meaning)
./Scripts/search.sh -s "productivity tips"
./Scripts/search.sh -s "dealing with stress"

# Create daily note
./Scripts/daily_note.sh

# Generate weekly review
./Scripts/weekly_review.sh

# Rebuild search indexes
./Scripts/rebuild_index.sh

# Check index freshness (auto-refresh enabled by default)
python3 Scripts/index_manager.py --status
```

**Auto-Refresh**: Search indexes automatically refresh when stale. Configure in `Config/index_config.yaml`.
See **[AUTO_REFRESH_GUIDE.md](AUTO_REFRESH_GUIDE.md)** for details.

## 🛠️ Requirements

### System Requirements
- **Python**: 3.8+ (3.9+ recommended)
- **Shell**: Bash 4.0+ or Zsh
- **OS**: macOS 10.15+, Linux (Ubuntu 18.04+), Windows 10+ (WSL2 recommended)
- **Memory**: 4GB+ RAM (8GB+ recommended for large note collections)
- **Storage**: 1GB+ free space

### Dependencies
- **Required**: Python 3, pip, Git
- **Recommended**: jq (JSON processor), VS Code
- **Optional**: CUDA (for GPU acceleration)

### Quick Compatibility & Dependency Check
```bash
# Check if your system is compatible
./Scripts/check_compatibility.sh

# Check all dependencies (recommended before setup)
./Scripts/check_dependencies.sh

# Auto-install missing dependencies
./Scripts/check_dependencies.sh --fix
```

### Platform-Specific Installation
```bash
# macOS
brew install python3 jq git

# Ubuntu/Debian
sudo apt install python3 python3-pip jq git

# CentOS/RHEL
sudo yum install python3 python3-pip jq git

# Windows (WSL2)
sudo apt install python3 python3-pip jq git
```

See **[CROSS_PLATFORM_COMPATIBILITY.md](CROSS_PLATFORM_COMPATIBILITY.md)** for detailed platform setup guides.

### Docker Deployment (Recommended)
```bash
# Quick Docker setup
./Scripts/docker-setup.sh setup

# Development environment
./Scripts/docker-dev.sh start

# View status
./Scripts/docker-setup.sh status
```

See **[DOCKER_GUIDE.md](DOCKER_GUIDE.md)** for complete Docker documentation.

## 🧪 Testing & Quality

**Test Coverage**: 61%+ with 40+ tests  
**CI/CD**: ✅ GitHub Actions configured  
**Status**: ✅ All tests passing  
**Logging**: ✅ Comprehensive error handling and logging

```bash
# Run tests
python3 -m pytest tests/ -m "unit and not slow"

# View coverage
python3 -m pytest tests/ --cov=Scripts --cov-report=html
open htmlcov/index.html

# View logs
./Scripts/view_logs.sh view
./Scripts/view_logs.sh stats
```

See **[TESTING.md](TESTING.md)** for testing guide, **[TEST_SUITE_SUMMARY.md](TEST_SUITE_SUMMARY.md)** for test results, and **[LOGGING_AND_ERROR_HANDLING.md](LOGGING_AND_ERROR_HANDLING.md)** for logging documentation.

## 📚 Learn More

- [Second Brain Methodology](https://fortelabs.co/blog/para/)
- [Building a Second Brain](https://www.buildingasecondbrain.com/)
- [Obsidian](https://obsidian.md/) - Alternative note-taking app
- [Notion](https://notion.so/) - Alternative workspace app

---

*Built with ❤️ for personal knowledge management*
