#!/usr/bin/env python3
"""
Index Manager for Second Brain
Handles automatic index refresh and staleness detection
"""

import os
import sys
import json
import yaml
from datetime import datetime, timedelta
from pathlib import Path
from typing import Dict, Tuple, Optional

# Configuration files
CONFIG_FILE = "Config/index_config.yaml"
EMBEDDINGS_METADATA_FILE = os.path.join("Config", "embeddings_metadata.json")
JSON_INDEX_FILE = os.path.join("Config", "search_index.json")

class IndexManager:
    """Manages search index freshness and auto-refresh"""
    
    def __init__(self, config_file: str = CONFIG_FILE):
        """Initialize the index manager"""
        self.config = self.load_config(config_file)
        
    def load_config(self, config_file: str) -> Dict:
        """Load configuration from YAML file"""
        default_config = {
            'auto_refresh': {
                'enabled': True,
                'max_age_days': 7,
                'check_on_search': True,
                'rebuild_on_stale': True
            },
            'semantic': {
                'max_age_days': 7,
                'incremental_update': True,
                'cache_enabled': True
            },
            'json_index': {
                'max_age_days': 3,
                'track_file_changes': True
            },
            'performance': {
                'max_files_for_auto_rebuild': 1000,
                'warn_on_large_rebuild': True,
                'show_progress': True
            },
            'notifications': {
                'show_rebuild_message': True,
                'show_age_warning': True,
                'quiet_mode': False
            }
        }
        
        try:
            if os.path.exists(config_file):
                with open(config_file, 'r') as f:
                    user_config = yaml.safe_load(f) or {}
                    # Merge with defaults
                    for key, value in user_config.items():
                        if key in default_config and isinstance(value, dict):
                            default_config[key].update(value)
                        else:
                            default_config[key] = value
        except Exception as e:
            print(f"Warning: Could not load config: {e}")
        
        return default_config
    
    def get_index_age(self, index_type: str = "semantic") -> Optional[timedelta]:
        """Get the age of the specified index"""
        if index_type == "semantic":
            metadata_file = EMBEDDINGS_METADATA_FILE
            
            if not os.path.exists(metadata_file):
                return None
            
            try:
                with open(metadata_file, 'r') as f:
                    metadata = json.load(f)
                
                # Find most recent indexed time
                if metadata:
                    latest_time = None
                    for file_meta in metadata.values():
                        if 'indexed_at' in file_meta:
                            indexed_at = datetime.fromisoformat(file_meta['indexed_at'])
                            if latest_time is None or indexed_at > latest_time:
                                latest_time = indexed_at
                    
                    if latest_time:
                        return datetime.now() - latest_time
            except Exception as e:
                print(f"Warning: Could not read metadata: {e}")
                return None
        
        elif index_type == "json":
            if not os.path.exists(JSON_INDEX_FILE):
                return None
            
            try:
                with open(JSON_INDEX_FILE, 'r') as f:
                    index_data = json.load(f)
                
                if 'indexed_at' in index_data:
                    indexed_at = datetime.fromisoformat(index_data['indexed_at'].replace('Z', '+00:00'))
                    return datetime.now() - indexed_at.replace(tzinfo=None)
            except Exception as e:
                print(f"Warning: Could not read JSON index: {e}")
                return None
        
        return None
    
    def is_index_stale(self, index_type: str = "semantic") -> Tuple[bool, Optional[timedelta]]:
        """Check if index is stale and needs rebuilding"""
        age = self.get_index_age(index_type)
        
        if age is None:
            # Index doesn't exist
            return True, None
        
        if index_type == "semantic":
            max_age = timedelta(days=self.config['semantic']['max_age_days'])
        elif index_type == "json":
            max_age = timedelta(days=self.config['json_index']['max_age_days'])
        else:
            max_age = timedelta(days=self.config['auto_refresh']['max_age_days'])
        
        is_stale = age > max_age
        return is_stale, age
    
    def should_auto_rebuild(self, index_type: str = "semantic") -> bool:
        """Determine if index should be automatically rebuilt"""
        if not self.config['auto_refresh']['enabled']:
            return False
        
        if not self.config['auto_refresh']['rebuild_on_stale']:
            return False
        
        is_stale, age = self.is_index_stale(index_type)
        return is_stale
    
    def count_markdown_files(self) -> int:
        """Count total markdown files in search directories"""
        search_dirs = ["Areas", "Projects", "Resources", "Knowledge", "Templates"]
        count = 0
        
        for search_dir in search_dirs:
            if os.path.exists(search_dir):
                for root, dirs, files in os.walk(search_dir):
                    count += sum(1 for f in files if f.endswith('.md'))
        
        return count
    
    def check_file_count_limit(self) -> Tuple[bool, int]:
        """Check if file count is within auto-rebuild limit"""
        file_count = self.count_markdown_files()
        max_files = self.config['performance']['max_files_for_auto_rebuild']
        
        within_limit = file_count <= max_files
        return within_limit, file_count
    
    def get_index_status(self) -> Dict:
        """Get comprehensive index status"""
        semantic_stale, semantic_age = self.is_index_stale("semantic")
        json_stale, json_age = self.is_index_stale("json")
        within_limit, file_count = self.check_file_count_limit()
        
        status = {
            'semantic': {
                'exists': semantic_age is not None,
                'stale': semantic_stale,
                'age': semantic_age,
                'age_days': semantic_age.days if semantic_age else None,
                'max_age_days': self.config['semantic']['max_age_days']
            },
            'json': {
                'exists': json_age is not None,
                'stale': json_stale,
                'age': json_age,
                'age_days': json_age.days if json_age else None,
                'max_age_days': self.config['json_index']['max_age_days']
            },
            'performance': {
                'file_count': file_count,
                'within_limit': within_limit,
                'max_files': self.config['performance']['max_files_for_auto_rebuild']
            },
            'auto_refresh': {
                'enabled': self.config['auto_refresh']['enabled'],
                'should_rebuild_semantic': self.should_auto_rebuild('semantic') and within_limit,
                'should_rebuild_json': self.should_auto_rebuild('json') and within_limit
            }
        }
        
        return status
    
    def print_status(self, quiet: bool = False):
        """Print index status in human-readable format"""
        status = self.get_index_status()
        
        if quiet and not (status['semantic']['stale'] or status['json']['stale']):
            return
        
        print("\n📊 Index Status:")
        print("=" * 60)
        
        # Semantic index
        sem = status['semantic']
        if sem['exists']:
            age_str = f"{sem['age_days']} days" if sem['age_days'] is not None else "unknown"
            stale_marker = "❌ STALE" if sem['stale'] else "✅ Fresh"
            print(f"🧠 Semantic Index: {stale_marker}")
            print(f"   Age: {age_str} (max: {sem['max_age_days']} days)")
        else:
            print("🧠 Semantic Index: ❌ Not built")
        
        # JSON index
        json_idx = status['json']
        if json_idx['exists']:
            age_str = f"{json_idx['age_days']} days" if json_idx['age_days'] is not None else "unknown"
            stale_marker = "❌ STALE" if json_idx['stale'] else "✅ Fresh"
            print(f"📋 JSON Index: {stale_marker}")
            print(f"   Age: {age_str} (max: {json_idx['max_age_days']} days)")
        else:
            print("📋 JSON Index: ❌ Not built")
        
        # Performance info
        perf = status['performance']
        print(f"\n📈 Files: {perf['file_count']} (limit: {perf['max_files']})")
        
        # Auto-refresh recommendations
        auto = status['auto_refresh']
        if auto['enabled']:
            print(f"\n🔄 Auto-refresh: ✅ Enabled")
            if auto['should_rebuild_semantic']:
                print("   💡 Semantic index will auto-rebuild on next search")
            if auto['should_rebuild_json']:
                print("   💡 JSON index will auto-rebuild on next search")
        else:
            print(f"\n🔄 Auto-refresh: ❌ Disabled")
        
        print("=" * 60)
    
    def needs_refresh_message(self, index_type: str = "semantic") -> Optional[str]:
        """Get message if index needs refresh"""
        if not self.config['notifications']['show_age_warning']:
            return None
        
        is_stale, age = self.is_index_stale(index_type)
        
        if not is_stale:
            return None
        
        if age is None:
            return f"⚠️  {index_type.capitalize()} index not found. Build with: ./Scripts/rebuild_index.sh"
        
        age_days = age.days
        if index_type == "semantic":
            max_days = self.config['semantic']['max_age_days']
        else:
            max_days = self.config['json_index']['max_age_days']
        
        return f"⚠️  {index_type.capitalize()} index is {age_days} days old (max: {max_days} days). Consider rebuilding."


def main():
    """CLI interface for index manager"""
    import argparse
    
    parser = argparse.ArgumentParser(
        description="Second Brain Index Manager",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  %(prog)s --status                 # Show index status
  %(prog)s --check semantic         # Check if semantic index is stale
  %(prog)s --should-rebuild         # Check if auto-rebuild is needed
  %(prog)s --age semantic           # Show semantic index age
        """
    )
    
    parser.add_argument('--status', action='store_true', help='Show index status')
    parser.add_argument('--check', choices=['semantic', 'json', 'both'], help='Check if index is stale')
    parser.add_argument('--should-rebuild', action='store_true', help='Check if should auto-rebuild')
    parser.add_argument('--age', choices=['semantic', 'json'], help='Show index age')
    parser.add_argument('--quiet', action='store_true', help='Minimal output')
    parser.add_argument('--json', action='store_true', help='Output as JSON')
    
    args = parser.parse_args()
    
    manager = IndexManager()
    
    if args.status:
        if args.json:
            import json
            print(json.dumps(manager.get_index_status(), default=str, indent=2))
        else:
            manager.print_status(quiet=args.quiet)
    
    elif args.check:
        if args.check == 'both':
            sem_stale, sem_age = manager.is_index_stale('semantic')
            json_stale, json_age = manager.is_index_stale('json')
            if args.json:
                import json
                print(json.dumps({
                    'semantic': {'stale': sem_stale, 'age': str(sem_age) if sem_age else None},
                    'json': {'stale': json_stale, 'age': str(json_age) if json_age else None}
                }, indent=2))
            else:
                if sem_stale:
                    print("Semantic index: STALE")
                else:
                    print("Semantic index: Fresh")
                if json_stale:
                    print("JSON index: STALE")
                else:
                    print("JSON index: Fresh")
                sys.exit(1 if (sem_stale or json_stale) else 0)
        else:
            is_stale, age = manager.is_index_stale(args.check)
            if args.json:
                import json
                print(json.dumps({
                    'stale': is_stale,
                    'age': str(age) if age else None
                }, indent=2))
            else:
                if is_stale:
                    print(f"{args.check.capitalize()} index: STALE")
                    if age:
                        print(f"Age: {age.days} days")
                    sys.exit(1)
                else:
                    print(f"{args.check.capitalize()} index: Fresh")
                    sys.exit(0)
    
    elif args.should_rebuild:
        should_sem = manager.should_auto_rebuild('semantic')
        should_json = manager.should_auto_rebuild('json')
        
        if args.json:
            import json
            print(json.dumps({
                'semantic': should_sem,
                'json': should_json,
                'any': should_sem or should_json
            }, indent=2))
        else:
            if should_sem:
                print("Should rebuild semantic index: YES")
            if should_json:
                print("Should rebuild JSON index: YES")
            sys.exit(0 if (should_sem or should_json) else 1)
    
    elif args.age:
        age = manager.get_index_age(args.age)
        if age:
            print(f"{age.days} days, {age.seconds // 3600} hours")
        else:
            print("Index not found")
            sys.exit(1)
    
    else:
        parser.print_help()


if __name__ == "__main__":
    main()

