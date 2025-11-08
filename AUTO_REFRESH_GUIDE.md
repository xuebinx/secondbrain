# 🔄 Auto-Refresh Guide for Search Indexes

## Overview

The Second Brain semantic search system includes intelligent auto-refresh functionality that keeps your search indexes up-to-date without manual intervention.

## 🎯 Key Features

- ✅ **Automatic Staleness Detection**: Checks index age before searches
- ✅ **Configurable Refresh Intervals**: Set custom age thresholds
- ✅ **Smart Performance Limits**: Prevents auto-rebuild on large collections
- ✅ **Incremental Updates**: Only processes changed files
- ✅ **Manual Override**: Disable auto-refresh when needed
- ✅ **Status Monitoring**: Check index freshness anytime

## 🚀 Quick Start

### Check Index Status
```bash
# View comprehensive index status
python3 Scripts/index_manager.py --status

# Check if semantic index is stale
python3 Scripts/index_manager.py --check semantic

# Check from semantic search
python3 Scripts/semantic_search.py --check-index
```

### Search with Auto-Refresh (Default)
```bash
# Auto-refresh enabled by default
./Scripts/search.sh -s "your query"

# Or using Python directly
python3 Scripts/semantic_search.py --search "your query"
```

### Disable Auto-Refresh
```bash
# Disable for specific search
./Scripts/search.sh -s "your query" --no-auto-refresh

# Or using Python
python3 Scripts/semantic_search.py --search "your query" --no-auto-refresh
```

## ⚙️ Configuration

### Configuration File
Edit `Config/index_config.yaml` to customize auto-refresh behavior:

```yaml
# Auto-refresh settings
auto_refresh:
  enabled: true              # Enable/disable auto-refresh
  max_age_days: 7           # Rebuild if older than 7 days
  check_on_search: true     # Check before each search
  rebuild_on_stale: true    # Auto-rebuild if stale

# Semantic embeddings settings  
semantic:
  max_age_days: 7           # Semantic index max age
  incremental_update: true  # Only update changed files
  cache_enabled: true

# JSON search index settings
json_index:
  max_age_days: 3           # JSON index max age
  track_file_changes: true

# Performance settings
performance:
  max_files_for_auto_rebuild: 1000  # File count limit
  warn_on_large_rebuild: true
  show_progress: true

# Notification settings
notifications:
  show_rebuild_message: true
  show_age_warning: true
  quiet_mode: false
```

### Common Configurations

#### Conservative (Manual Control)
```yaml
auto_refresh:
  enabled: false
  max_age_days: 30
  rebuild_on_stale: false
```

#### Aggressive (Always Fresh)
```yaml
auto_refresh:
  enabled: true
  max_age_days: 1
  rebuild_on_stale: true
  
semantic:
  max_age_days: 1
  
json_index:
  max_age_days: 1
```

#### Balanced (Recommended)
```yaml
auto_refresh:
  enabled: true
  max_age_days: 7
  rebuild_on_stale: true
  
semantic:
  max_age_days: 7
  
json_index:
  max_age_days: 3
```

## 📊 Index Management Commands

### Status Checking
```bash
# Full status report
python3 Scripts/index_manager.py --status

# Check if stale
python3 Scripts/index_manager.py --check semantic
python3 Scripts/index_manager.py --check json
python3 Scripts/index_manager.py --check both

# Get index age
python3 Scripts/index_manager.py --age semantic
python3 Scripts/index_manager.py --age json

# Check if should rebuild
python3 Scripts/index_manager.py --should-rebuild

# JSON output for scripting
python3 Scripts/index_manager.py --status --json
```

### Manual Rebuilding
```bash
# Rebuild semantic index
python3 Scripts/semantic_search.py --build

# Force complete rebuild
python3 Scripts/semantic_search.py --build --force

# Rebuild both indexes
./Scripts/rebuild_index.sh
```

## 🔍 How It Works

### Auto-Refresh Flow

1. **Search Initiated**: User runs search command
2. **Age Check**: System checks index age
3. **Staleness Detection**: Compares age against configured threshold
4. **File Count Check**: Ensures file count within auto-rebuild limit
5. **Auto-Rebuild**: If stale and within limits, rebuilds automatically
6. **Search Execution**: Performs search with fresh index

### Example Scenarios

#### Scenario 1: Fresh Index
```
User: ./Scripts/search.sh -s "machine learning"
System: ✅ Index is 2 days old (fresh)
System: 🔍 Searching...
Result: Search results displayed
```

#### Scenario 2: Stale Index (Auto-Rebuild)
```
User: ./Scripts/search.sh -s "machine learning"
System: ⚠️  Semantic index is 10 days old (rebuilding...)
System: 🔨 Building embeddings... (3 new, 4 cached)
System: ✅ Embeddings built successfully!
System: 🔍 Searching...
Result: Search results displayed
```

#### Scenario 3: Large Collection (Warning)
```
User: ./Scripts/search.sh -s "machine learning"
System: ⚠️  Semantic index is 10 days old
System: ⚠️  Large collection (5000 files). Consider manual rebuild.
System: 💡 Disable auto-refresh in Config/index_config.yaml if needed
System: 🔍 Searching with current index...
Result: Search results displayed
```

## 🎛️ Advanced Usage

### Scripting with Index Manager

```bash
#!/bin/bash

# Check if index needs rebuild
if python3 Scripts/index_manager.py --check semantic --quiet; then
    echo "Index is fresh"
else
    echo "Index is stale, rebuilding..."
    python3 Scripts/semantic_search.py --build
fi
```

### Automated Maintenance

```bash
# Add to crontab for weekly maintenance
# Every Sunday at 2 AM:
0 2 * * 0 cd /path/to/second-brain && ./Scripts/rebuild_index.sh

# Or check and rebuild if needed:
0 2 * * 0 cd /path/to/second-brain && python3 Scripts/index_manager.py --should-rebuild && ./Scripts/rebuild_index.sh
```

### JSON Output for Integration

```bash
# Get status as JSON
status=$(python3 Scripts/index_manager.py --status --json)
echo "$status" | jq '.semantic.stale'

# Check multiple conditions
python3 Scripts/index_manager.py --check both --json | jq '.semantic.stale or .json.stale'
```

## 🔧 Troubleshooting

### Index Always Rebuilding
```bash
# Check current settings
cat Config/index_config.yaml

# Increase max_age_days
# Edit Config/index_config.yaml:
auto_refresh:
  max_age_days: 30  # Increase threshold
```

### Index Never Rebuilds
```bash
# Check if auto-refresh is enabled
python3 Scripts/index_manager.py --status

# Enable in config
# Edit Config/index_config.yaml:
auto_refresh:
  enabled: true
  rebuild_on_stale: true
```

### Performance Issues
```bash
# Reduce file count limit
# Edit Config/index_config.yaml:
performance:
  max_files_for_auto_rebuild: 500  # Lower limit

# Or disable for large collections
auto_refresh:
  enabled: false
```

### "Index not found" Errors
```bash
# Build index first time
python3 Scripts/semantic_search.py --build

# Or use rebuild script
./Scripts/rebuild_index.sh
```

## 📈 Best Practices

### 1. Set Appropriate Thresholds
- **Daily work**: 1-3 days
- **Weekly review**: 7 days
- **Archival**: 30+ days

### 2. Monitor File Count
- **< 100 files**: Auto-refresh always safe
- **100-1000 files**: Auto-refresh recommended
- **> 1000 files**: Consider manual rebuilds

### 3. Use Incremental Updates
```yaml
semantic:
  incremental_update: true  # Only process changed files
```

### 4. Schedule Regular Maintenance
```bash
# Weekly cron job
0 2 * * 0 cd /path/to/second-brain && ./Scripts/rebuild_index.sh
```

### 5. Disable for CI/CD
```bash
# In CI/CD pipelines, disable auto-refresh
python3 Scripts/semantic_search.py --search "query" --no-auto-refresh
```

## 🎯 Configuration Examples

### Personal Knowledge Base
```yaml
auto_refresh:
  enabled: true
  max_age_days: 7
  max_files_for_auto_rebuild: 500
```

### Team Wiki
```yaml
auto_refresh:
  enabled: true
  max_age_days: 1  # Always fresh
  max_files_for_auto_rebuild: 2000
```

### Archive/Research
```yaml
auto_refresh:
  enabled: false  # Manual only
  max_age_days: 90
```

### CI/CD Testing
```yaml
auto_refresh:
  enabled: false  # Disable for tests
  check_on_search: false
```

## 📊 Status Output Explained

```
📊 Index Status:
============================================================
🧠 Semantic Index: ✅ Fresh
   Age: 2 days (max: 7 days)
📋 JSON Index: ❌ STALE
   Age: 58 days (max: 3 days)

📈 Files: 7 (limit: 1000)

🔄 Auto-refresh: ✅ Enabled
   💡 JSON index will auto-rebuild on next search
============================================================
```

**Legend:**
- **✅ Fresh**: Index within age threshold
- **❌ STALE**: Index exceeds age threshold
- **Age**: Days since last update
- **Max**: Configured threshold from config file
- **Files**: Current markdown file count
- **Limit**: Max files for auto-rebuild

## 🚀 Performance Impact

### With Auto-Refresh
- **First search after staleness**: +5-30 seconds (rebuild time)
- **Subsequent searches**: < 1 second (using fresh index)
- **Net benefit**: Always accurate results

### Without Auto-Refresh
- **All searches**: < 1 second
- **Risk**: Outdated results if index not maintained

## 🔐 Security Considerations

- Auto-refresh runs with current user permissions
- No network access required
- All operations local to filesystem
- Configuration file should be properly secured

## 📚 Related Documentation

- [Semantic Search Guide](SEMANTIC_SEARCH_GUIDE.md)
- [Configuration Guide](Config/index_config.yaml)
- [Index Manager API](Scripts/index_manager.py)
- [Main README](README.md)

---

**Last Updated**: October 16, 2025  
**Version**: 1.0  
**Status**: ✅ Production Ready
