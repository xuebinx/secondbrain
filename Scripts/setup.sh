#!/bin/bash

# Second Brain Setup Script
# This script initializes the complete Second Brain structure

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

echo "🧠 Setting up Second Brain..."
echo ""

# Check if interactive mode
INTERACTIVE=true
if [ "$1" = "--non-interactive" ] || [ "$1" = "-n" ]; then
    INTERACTIVE=false
fi

# Run setup wizard if interactive and not already configured
if [ "$INTERACTIVE" = true ] && [ -f "Scripts/setup_wizard.sh" ]; then
    if [ ! -f "Config/user_preferences.yaml" ]; then
        echo -e "${PURPLE}🎯 Starting interactive setup wizard...${NC}"
        echo ""
        ./Scripts/setup_wizard.sh
        echo ""
    else
        echo -e "${BLUE}ℹ️  Configuration already exists${NC}"
        echo -e "${YELLOW}💡 To reconfigure, run: ./Scripts/setup_wizard.sh${NC}"
        echo ""
    fi
fi

# Check dependencies first
if [ -f "Scripts/check_dependencies.sh" ]; then
    echo -e "${BLUE}🔍 Checking dependencies...${NC}"
    if ./Scripts/check_dependencies.sh --quiet; then
        echo -e "${GREEN}✅ All dependencies satisfied${NC}"
    else
        echo -e "${YELLOW}⚠️  Some dependencies are missing${NC}"
        echo -e "${YELLOW}💡 Run './Scripts/check_dependencies.sh' for details${NC}"
        echo -e "${YELLOW}💡 Or run './Scripts/check_dependencies.sh --fix' to auto-install${NC}"
        echo ""
        if [ "$INTERACTIVE" = true ]; then
            read -p "Continue anyway? (y/N) " -n 1 -r
            echo
            if [[ ! $REPLY =~ ^[Yy]$ ]]; then
                exit 1
            fi
        fi
    fi
    echo ""
fi

# Create main directory structure
echo "📁 Creating directory structure..."

# Areas subdirectories
mkdir -p "Areas/Work"
mkdir -p "Areas/Personal"
mkdir -p "Areas/Health"
mkdir -p "Areas/Learning"
mkdir -p "Areas/Relationships"
mkdir -p "Areas/Finance"

# Projects subdirectories
mkdir -p "Projects/Active"
mkdir -p "Projects/Planning"
mkdir -p "Projects/Completed"

# Resources subdirectories
mkdir -p "Resources/Tools"
mkdir -p "Resources/References"
mkdir -p "Resources/Books"
mkdir -p "Resources/Courses"
mkdir -p "Resources/Articles"

# Archive subdirectories
mkdir -p "Archive/$(date +%Y)"
mkdir -p "Archive/$(date +%Y)/$(date +%m)"

# Templates subdirectories
mkdir -p "Templates/Notes"
mkdir -p "Templates/Projects"
mkdir -p "Templates/Meetings"
mkdir -p "Templates/Reviews"

# Config subdirectories
mkdir -p "Config/Preferences"
mkdir -p "Config/Shortcuts"

# Knowledge subdirectories (preserving existing structure)
mkdir -p "Knowledge/Notes"
mkdir -p "Knowledge/Research"
mkdir -p "Knowledge/Insights"

echo "✅ Directory structure created successfully!"

# Create initial configuration files
echo "⚙️ Creating configuration files..."

# Main config file
cat > "Config/config.yaml" << EOF
# Second Brain Configuration
version: "1.0"
created: "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

# Default settings
default_area: "Personal"
default_template: "note"
auto_link: true
auto_tag: true
daily_note_format: "YYYY-MM-DD"
weekly_review_day: "Sunday"

# Search settings
search_engine: "semantic"
index_interval: "daily"
max_search_results: 50

# Export settings
export_formats: ["md", "pdf", "html"]
backup_enabled: true
backup_interval: "weekly"
EOF

# Create .gitignore
cat > ".gitignore" << EOF
# Second Brain .gitignore
.DS_Store
*.tmp
*.log
Config/Preferences/personal.yaml
Archive/
*.pdf
*.docx
*.pptx
*.xlsx
EOF

# Create initial templates
echo "📝 Creating note templates..."

# Daily note template
cat > "Templates/Notes/daily_note.md" << EOF
# Daily Note - {{date}}

## 🎯 Today's Focus
- 

## ✅ Tasks
- [ ] 

## 📝 Notes
- 

## 🔄 Carry Forward
- 

## 🌟 Wins
- 

## 📚 Learning
- 

---
*Created: {{timestamp}}*
EOF

# Project template
cat > "Templates/Projects/project_note.md" << EOF
# {{title}}

## 📋 Project Overview
- **Status**: {{status}}
- **Start Date**: {{start_date}}
- **Target Date**: {{target_date}}
- **Priority**: {{priority}}

## 🎯 Goals
- 

## 📝 Notes
- 

## ✅ Action Items
- [ ] 

## 🔗 Related
- 

---
*Created: {{timestamp}}*
EOF

# Meeting template
cat > "Templates/Meetings/meeting_note.md" << EOF
# Meeting: {{title}}

## 📅 Details
- **Date**: {{date}}
- **Time**: {{time}}
- **Participants**: {{participants}}
- **Location**: {{location}}

## 📋 Agenda
- 

## 📝 Notes
- 

## ✅ Action Items
- [ ] 

## 🔄 Next Steps
- 

---
*Created: {{timestamp}}*
EOF

# Make scripts executable
chmod +x Scripts/*.sh

echo "✅ Setup completed successfully!"
echo ""
echo "🚀 Your Second Brain is ready! Next steps:"
echo "1. Run './Scripts/create_note.sh' to create your first note"
echo "2. Run './Scripts/daily_note.sh' to create today's note"
echo "3. Check the README.md for more usage instructions"
echo ""
echo "Happy note-taking! 🧠✨"
