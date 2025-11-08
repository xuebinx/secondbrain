#!/usr/bin/env python3
"""
Preferences Manager for Second Brain
Reads and manages user preferences from configuration
"""

import os
import yaml
from typing import Dict, Any, Optional
from datetime import datetime

PREFS_FILE = "Config/user_preferences.yaml"

class PreferencesManager:
    """Manages user preferences and configuration"""
    
    def __init__(self, prefs_file: str = PREFS_FILE):
        """Initialize preferences manager"""
        self.prefs_file = prefs_file
        self.prefs = self.load_preferences()
    
    def load_preferences(self) -> Dict[str, Any]:
        """Load user preferences from YAML file"""
        default_prefs = {
            'user': {
                'name': os.getenv('USER', 'User'),
                'email': '',
                'brain_name': 'My Second Brain'
            },
            'work': {
                'default_area': 'Personal',
                'start_time': '09:00',
                'end_time': '17:00',
                'auto_daily_notes': False,
                'daily_note_time': '08:00'
            },
            'reviews': {
                'weekly': {
                    'enabled': True,
                    'day': 'Sunday',
                    'time': '10:00'
                },
                'monthly': {
                    'enabled': False,
                    'day': 1
                }
            },
            'notes': {
                'editor': '',
                'daily_prompts': True,
                'gratitude_section': True,
                'mood_tracking': False,
                'tag_style': 'Hashtags (#tag)'
            },
            'search': {
                'semantic_enabled': True,
                'index_refresh_days': 7,
                'auto_refresh': True,
                'auto_organize': True,
                'auto_backlinks': True
            },
            'advanced': {
                'git_enabled': False,
                'git_auto_commit': False,
                'notifications': False,
                'analytics': True,
                'experimental': False
            },
            'metadata': {
                'version': '1.0',
                'created': datetime.now().isoformat(),
                'wizard_completed': False
            }
        }
        
        try:
            if os.path.exists(self.prefs_file):
                with open(self.prefs_file, 'r') as f:
                    user_prefs = yaml.safe_load(f) or {}
                    
                    # Merge with defaults
                    for section, values in user_prefs.items():
                        if section in default_prefs and isinstance(values, dict):
                            if isinstance(default_prefs[section], dict):
                                default_prefs[section].update(values)
                        else:
                            default_prefs[section] = values
        except Exception as e:
            print(f"Warning: Could not load preferences: {e}")
        
        return default_prefs
    
    def get(self, key_path: str, default: Any = None) -> Any:
        """
        Get preference value using dot notation
        
        Args:
            key_path: Path to key (e.g., 'user.name', 'work.default_area')
            default: Default value if key not found
            
        Returns:
            Preference value or default
        """
        keys = key_path.split('.')
        value = self.prefs
        
        try:
            for key in keys:
                value = value[key]
            return value
        except (KeyError, TypeError):
            return default
    
    def set(self, key_path: str, value: Any) -> bool:
        """
        Set preference value using dot notation
        
        Args:
            key_path: Path to key (e.g., 'user.name')
            value: Value to set
            
        Returns:
            True if successful, False otherwise
        """
        keys = key_path.split('.')
        
        # Navigate to parent
        target = self.prefs
        for key in keys[:-1]:
            if key not in target:
                target[key] = {}
            target = target[key]
        
        # Set value
        target[keys[-1]] = value
        return True
    
    def save(self) -> bool:
        """Save preferences to file"""
        try:
            os.makedirs(os.path.dirname(self.prefs_file), exist_ok=True)
            
            with open(self.prefs_file, 'w') as f:
                yaml.dump(self.prefs, f, default_flow_style=False, sort_keys=False)
            
            return True
        except Exception as e:
            print(f"Error saving preferences: {e}")
            return False
    
    def is_wizard_completed(self) -> bool:
        """Check if setup wizard has been completed"""
        return self.get('metadata.wizard_completed', False)
    
    def get_user_name(self) -> str:
        """Get user's name"""
        return self.get('user.name', 'User')
    
    def get_brain_name(self) -> str:
        """Get Second Brain name"""
        return self.get('user.brain_name', 'My Second Brain')
    
    def get_default_area(self) -> str:
        """Get default note area"""
        return self.get('work.default_area', 'Personal')
    
    def get_weekly_review_day(self) -> str:
        """Get preferred weekly review day"""
        return self.get('reviews.weekly.day', 'Sunday')
    
    def get_editor(self) -> Optional[str]:
        """Get preferred editor"""
        editor = self.get('notes.editor')
        return editor if editor else None
    
    def has_daily_prompts(self) -> bool:
        """Check if daily prompts are enabled"""
        return self.get('notes.daily_prompts', True)
    
    def has_gratitude_section(self) -> bool:
        """Check if gratitude section is enabled"""
        return self.get('notes.gratitude_section', True)
    
    def has_mood_tracking(self) -> bool:
        """Check if mood tracking is enabled"""
        return self.get('notes.mood_tracking', False)
    
    def is_semantic_search_enabled(self) -> bool:
        """Check if semantic search is enabled"""
        return self.get('search.semantic_enabled', True)
    
    def is_auto_refresh_enabled(self) -> bool:
        """Check if auto-refresh is enabled"""
        return self.get('search.auto_refresh', True)
    
    def is_git_enabled(self) -> bool:
        """Check if Git integration is enabled"""
        return self.get('advanced.git_enabled', False)
    
    def is_analytics_enabled(self) -> bool:
        """Check if analytics is enabled"""
        return self.get('advanced.analytics', True)
    
    def print_summary(self):
        """Print preferences summary"""
        print("\n📋 User Preferences:")
        print("=" * 60)
        print(f"User: {self.get_user_name()}")
        print(f"Second Brain: {self.get_brain_name()}")
        print(f"Default Area: {self.get_default_area()}")
        print(f"Weekly Review: {self.get_weekly_review_day()}")
        print(f"Semantic Search: {'✅ Enabled' if self.is_semantic_search_enabled() else '❌ Disabled'}")
        print(f"Git Integration: {'✅ Enabled' if self.is_git_enabled() else '❌ Disabled'}")
        print(f"Wizard Completed: {'✅ Yes' if self.is_wizard_completed() else '❌ No'}")
        print("=" * 60)


def main():
    """CLI interface for preferences manager"""
    import argparse
    import json
    
    parser = argparse.ArgumentParser(
        description="Second Brain Preferences Manager"
    )
    
    parser.add_argument('--get', type=str, help='Get preference value (dot notation)')
    parser.add_argument('--set', nargs=2, metavar=('KEY', 'VALUE'), help='Set preference value')
    parser.add_argument('--summary', action='store_true', help='Show preferences summary')
    parser.add_argument('--json', action='store_true', help='Output as JSON')
    parser.add_argument('--check-wizard', action='store_true', help='Check if wizard completed')
    
    args = parser.parse_args()
    
    manager = PreferencesManager()
    
    if args.summary:
        if args.json:
            print(json.dumps(manager.prefs, default=str, indent=2))
        else:
            manager.print_summary()
    
    elif args.get:
        value = manager.get(args.get)
        if args.json:
            print(json.dumps({args.get: value}, default=str, indent=2))
        else:
            print(value if value is not None else "")
    
    elif args.set:
        key, value = args.set
        # Try to parse value as YAML
        try:
            import yaml
            parsed_value = yaml.safe_load(value)
        except:
            parsed_value = value
        
        manager.set(key, parsed_value)
        if manager.save():
            print(f"✓ Set {key} = {parsed_value}")
        else:
            print(f"✗ Failed to save preferences")
            exit(1)
    
    elif args.check_wizard:
        if manager.is_wizard_completed():
            print("Wizard completed")
            exit(0)
        else:
            print("Wizard not completed")
            exit(1)
    
    else:
        parser.print_help()


if __name__ == "__main__":
    main()

