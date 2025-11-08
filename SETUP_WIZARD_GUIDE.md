# 🎯 Interactive Setup Wizard Guide

## Overview

The Second Brain Setup Wizard provides a personalized, interactive configuration experience that tailors the system to your preferences and workflow.

## 🚀 Quick Start

### Run the Wizard

```bash
# First-time setup (wizard runs automatically)
./Scripts/setup.sh

# Run wizard separately
./Scripts/setup_wizard.sh

# Reconfigure (if already set up)
./Scripts/setup_wizard.sh
```

### Skip the Wizard

```bash
# Non-interactive setup (uses defaults)
./Scripts/setup.sh --non-interactive
```

## 📋 Wizard Sections

### **1. Personal Information**

Configures basic user details for note attribution and metadata.

**Prompts:**
- **Name**: Your name (for note attribution)
  - Default: Current system username
  - Used in: Daily notes, metadata, Git commits
  
- **Email**: Optional email address
  - Default: None
  - Used in: Metadata, Git configuration
  
- **Second Brain Name**: Custom name for your knowledge base
  - Default: "My Second Brain"
  - Used in: Headers, welcome messages

**Example:**
```
What's your name? (for note attribution)
Default: john
> John Smith

Your email (optional, for metadata)
> john@example.com

Second Brain title/name
Default: My Second Brain
> John's Knowledge Base
```

### **2. Work & Productivity**

Configures work-related preferences and daily note automation.

**Prompts:**
- **Primary Focus Area**: Main category for new notes
  - Options: Personal, Work, Learning, Health, Projects
  - Default: Personal
  
- **Work Hours**: Typical work schedule
  - Start time (default: 09:00)
  - End time (default: 17:00)
  
- **Auto Daily Notes**: Automatic daily note creation
  - Default: Yes
  - If enabled, sets reminder time

**Example:**
```
What's your primary focus area?
  1) Personal (default)
  2) Work
  3) Learning
  4) Health
  5) Projects
> 2

Your typical work start time (24h format, e.g., 09:00)
Default: 09:00
> 08:30

Create daily notes automatically? [Y/n]
> y

What time for daily note reminder? (e.g., 08:00)
Default: 08:00
> 08:00
```

### **3. Reviews & Planning**

Configures weekly and monthly review preferences.

**Prompts:**
- **Weekly Review Day**: Preferred day for weekly reviews
  - Options: Sunday, Monday, Friday, Saturday
  - Default: Sunday
  
- **Weekly Review Time**: Preferred time
  - Default: 10:00
  
- **Monthly Reviews**: Enable monthly reviews
  - Default: Yes
  - If enabled, sets day of month (1-28)

**Example:**
```
When do you prefer to do your weekly review?
  1) Sunday (default)
  2) Monday
  3) Friday
  4) Saturday
> 1

Preferred time for weekly review (e.g., 10:00)
Default: 10:00
> 14:00

Enable monthly reviews? [Y/n]
> y

Day of month for review (1-28)
Default: 1
> 1
```

### **4. Note-Taking Style**

Configures note-taking preferences and templates.

**Prompts:**
- **Preferred Editor**: Default text editor
  - Options: VS Code, Vim, Nano, System Default
  - Default: VS Code
  
- **Daily Reflection Prompts**: Include prompts in daily notes
  - Default: Yes
  
- **Gratitude Section**: Include gratitude in daily notes
  - Default: Yes
  
- **Mood Tracking**: Track mood in daily notes
  - Default: Yes
  
- **Tagging Style**: Preferred tag format
  - Options: Hashtags (#tag), Wiki-style ([[tag]]), Both
  - Default: Hashtags

**Example:**
```
Preferred text editor:
  1) VS Code (default)
  2) Vim
  3) Nano
  4) System Default
> 1

Include daily reflection prompts? [Y/n]
> y

Include gratitude section in daily notes? [Y/n]
> y

Track mood in daily notes? [Y/n]
> n

Tagging preference:
  1) Hashtags (#tag) (default)
  2) Wiki-style ([[tag]])
  3) Both
> 1
```

### **5. Search & Organization**

Configures semantic search and organizational features.

**Prompts:**
- **Semantic Search**: Enable AI-powered search
  - Default: Yes
  - If enabled:
    - Index refresh interval (days)
    - Auto-refresh before searches
  
- **Auto-organize Notes**: Organize notes by date
  - Default: Yes
  
- **Auto-backlinks**: Create automatic backlinks
  - Default: Yes

**Example:**
```
Enable semantic search (AI-powered)? [Y/n]
> y

Index refresh interval (days)
Default: 7
> 7

Auto-refresh index before searches? [Y/n]
> y

Auto-organize notes by date? [Y/n]
> y

Create automatic backlinks? [Y/n]
> y
```

### **6. Advanced Features**

Configures advanced and experimental features.

**Prompts:**
- **Git Integration**: Enable version control
  - Default: Yes
  - If enabled: Auto-commit daily
  
- **System Notifications**: Enable notifications
  - Default: No
  
- **Analytics**: Track note-taking statistics
  - Default: Yes
  
- **Experimental Features**: Enable beta features
  - Default: No

**Example:**
```
Enable Git version control? [Y/n]
> y

Auto-commit changes daily? [Y/n]
> y

Enable system notifications? [y/N]
> n

Track note-taking statistics? [Y/n]
> y

Enable experimental features? [y/N]
> n
```

## 📊 Configuration Summary

After answering all prompts, the wizard shows a summary:

```
╔══════════════════════════════════════════════════════════════╗
║                  Configuration Summary                       ║
╚══════════════════════════════════════════════════════════════╝

Personal Information:
  Name: John Smith
  Second Brain: John's Knowledge Base

Work & Productivity:
  Primary Area: Work
  Work Hours: 08:30 - 17:00
  Auto Daily Notes: true

Reviews:
  Weekly Review: Sunday at 14:00
  Monthly Review: true

Note-Taking:
  Editor: VS Code
  Daily Prompts: true
  Tag Style: Hashtags (#tag)

Search & Organization:
  Semantic Search: true
  Auto-refresh: true (every 7 days)

Advanced:
  Git Integration: true
  Analytics: true

Is this configuration correct?
Proceed with setup? [Y/n]
```

## 📁 Generated Configuration

The wizard creates `Config/user_preferences.yaml`:

```yaml
# Second Brain User Preferences
# Generated by Setup Wizard on 2025-10-16

# Personal Information
user:
  name: "John Smith"
  email: "john@example.com"
  brain_name: "John's Knowledge Base"

# Work & Productivity
work:
  default_area: "Work"
  start_time: "08:30"
  end_time: "17:00"
  auto_daily_notes: true
  daily_note_time: "08:00"

# Reviews & Planning
reviews:
  weekly:
    enabled: true
    day: "Sunday"
    time: "14:00"
  monthly:
    enabled: true
    day: 1

# Note-Taking
notes:
  editor: "code"
  daily_prompts: true
  gratitude_section: true
  mood_tracking: false
  tag_style: "Hashtags (#tag)"

# Search & Organization
search:
  semantic_enabled: true
  index_refresh_days: 7
  auto_refresh: true
  auto_organize: true
  auto_backlinks: true

# Advanced Features
advanced:
  git_enabled: true
  git_auto_commit: true
  notifications: false
  analytics: true
  experimental: false

# Metadata
metadata:
  version: "1.0"
  created: "2025-10-16T14:30:00Z"
  wizard_completed: true
```

## 🔧 Managing Preferences

### View Preferences

```bash
# View all preferences
python3 Scripts/preferences_manager.py --summary

# View as JSON
python3 Scripts/preferences_manager.py --summary --json

# Get specific value
python3 Scripts/preferences_manager.py --get user.name
python3 Scripts/preferences_manager.py --get work.default_area
```

### Update Preferences

```bash
# Set a value
python3 Scripts/preferences_manager.py --set user.name "New Name"
python3 Scripts/preferences_manager.py --set work.default_area "Learning"

# Or edit the YAML file directly
nano Config/user_preferences.yaml
```

### Check Wizard Status

```bash
# Check if wizard has been completed
python3 Scripts/preferences_manager.py --check-wizard
```

## 🎨 Customization

### Pre-configured Setups

#### Student Setup
```yaml
work:
  default_area: "Learning"
  start_time: "08:00"
  end_time: "16:00"

reviews:
  weekly:
    day: "Sunday"
    time: "18:00"

notes:
  daily_prompts: true
  mood_tracking: true
```

#### Professional Setup
```yaml
work:
  default_area: "Work"
  start_time: "09:00"
  end_time: "17:00"
  auto_daily_notes: true

reviews:
  weekly:
    day: "Friday"
    time: "16:00"

advanced:
  git_enabled: true
  git_auto_commit: true
```

#### Personal Knowledge Base
```yaml
work:
  default_area: "Personal"
  auto_daily_notes: false

reviews:
  weekly:
    day: "Sunday"
    time: "10:00"

notes:
  gratitude_section: true
  mood_tracking: true
```

## 🔄 Re-running the Wizard

### Complete Reconfiguration

```bash
# Delete existing preferences
rm Config/user_preferences.yaml

# Run wizard again
./Scripts/setup_wizard.sh
```

### Selective Updates

```bash
# Run wizard (it will ask to reconfigure)
./Scripts/setup_wizard.sh

# Or update specific values
python3 Scripts/preferences_manager.py --set work.default_area "Health"
```

## 🎯 Impact of Settings

### Default Area
- Used when creating notes without specifying area
- Suggested in quick-create commands
- Default location for daily notes

### Work Hours
- Used for productivity analytics
- Determines "work time" vs "personal time"
- Affects daily note structure

### Weekly Review Day
- Suggested day for running weekly review
- Can be used with calendar integrations
- Reminder scheduling (if notifications enabled)

### Editor Preference
- Auto-opens notes in preferred editor
- Falls back to system default if not available
- Can be overridden with environment variable

### Semantic Search Settings
- Affects auto-refresh behavior
- Determines index freshness threshold
- Impacts search performance

### Git Integration
- Automatic version control of notes
- Daily auto-commits (if enabled)
- Syncs with remote repositories

## 🐛 Troubleshooting

### Wizard Won't Start
```bash
# Check if script is executable
chmod +x Scripts/setup_wizard.sh

# Run directly
./Scripts/setup_wizard.sh
```

### Configuration Not Loading
```bash
# Check file exists
ls -la Config/user_preferences.yaml

# Validate YAML syntax
python3 -c "import yaml; yaml.safe_load(open('Config/user_preferences.yaml'))"
```

### Reset to Defaults
```bash
# Backup current config
cp Config/user_preferences.yaml Config/user_preferences.yaml.backup

# Delete and re-run wizard
rm Config/user_preferences.yaml
./Scripts/setup_wizard.sh
```

## 📚 Related Documentation

- [Setup Guide](SETUP_COMPLETE.md)
- [Configuration Reference](Config/user_preferences.yaml)
- [Preferences Manager](Scripts/preferences_manager.py)
- [Main README](README.md)

---

**Last Updated**: October 16, 2025  
**Version**: 1.0  
**Status**: ✅ Production Ready
