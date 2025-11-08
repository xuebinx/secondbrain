#!/usr/bin/env python3
"""
AI Assistant for Second Brain
Provides natural language processing and AI-powered features
"""

import os
import sys
import json
import argparse
import subprocess
from pathlib import Path
from datetime import datetime
import re
from typing import List, Dict, Any, Optional

# Try to import PyYAML
try:
    import yaml
    YAML_AVAILABLE = True
except ImportError:
    YAML_AVAILABLE = False
    print("Warning: PyYAML not installed. Install with: pip install pyyaml")

# Configuration
CONFIG_FILE = "Config/config.yaml"
SEARCH_INDEX_FILE = "Config/search_index.json"
AI_CACHE_FILE = "Config/ai_cache.json"

class SecondBrainAI:
    def __init__(self):
        self.config = self.load_config()
        self.search_index = self.load_search_index()
        self.ai_cache = self.load_ai_cache()
        
    def load_config(self) -> Dict[str, Any]:
        """Load configuration file with proper YAML parsing"""
        # Default configuration
        default_config = {
            'name': 'Second Brain',
            'version': '1.0',
            'search': {
                'max_results': 50,
                'semantic_enabled': True,
                'cache_enabled': True
            },
            'ai': {
                'enabled': True,
                'model': 'all-MiniLM-L6-v2',
                'device': 'auto'
            },
            'editor': {
                'default': 'nano',
                'auto_open': True
            }
        }
        
        try:
            if os.path.exists(CONFIG_FILE):
                if YAML_AVAILABLE:
                    # Use PyYAML for proper parsing
                    with open(CONFIG_FILE, 'r', encoding='utf-8') as f:
                        user_config = yaml.safe_load(f)
                    
                    # Merge user config with defaults (deep merge)
                    if user_config:
                        config = self._deep_merge(default_config, user_config)
                    else:
                        config = default_config
                else:
                    # Fallback to simple parsing if PyYAML not available
                    print("Warning: Using basic YAML parsing. Install PyYAML for better support.")
                    config = self._simple_yaml_parse(CONFIG_FILE)
                    # Merge with defaults
                    for key, value in default_config.items():
                        if key not in config:
                            config[key] = value
                
                return config
            else:
                # Create default config file
                self._create_default_config(CONFIG_FILE, default_config)
                return default_config
                
        except yaml.YAMLError as e:
            print(f"Error parsing YAML config: {e}")
            print("Using default configuration")
            return default_config
        except Exception as e:
            print(f"Warning: Could not load config: {e}")
            return default_config
    
    def _deep_merge(self, base: Dict, updates: Dict) -> Dict:
        """Deep merge two dictionaries"""
        result = base.copy()
        
        for key, value in updates.items():
            if key in result and isinstance(result[key], dict) and isinstance(value, dict):
                result[key] = self._deep_merge(result[key], value)
            else:
                result[key] = value
        
        return result
    
    def _simple_yaml_parse(self, filepath: str) -> Dict[str, Any]:
        """Fallback simple YAML parsing for when PyYAML is not available"""
        config = {}
        current_section = None
        
        with open(filepath, 'r', encoding='utf-8') as f:
            for line in f:
                line = line.strip()
                
                # Skip comments and empty lines
                if not line or line.startswith('#'):
                    continue
                
                # Check for section headers (no leading space, ends with colon)
                if ':' in line and not line.startswith(' '):
                    if line.endswith(':'):
                        # Section header
                        current_section = line[:-1].strip()
                        config[current_section] = {}
                    else:
                        # Simple key-value
                        key, value = line.split(':', 1)
                        config[key.strip()] = self._parse_value(value.strip())
                
                # Check for nested values (leading space)
                elif ':' in line and line.startswith(' ') and current_section:
                    key, value = line.split(':', 1)
                    config[current_section][key.strip()] = self._parse_value(value.strip())
        
        return config
    
    def _parse_value(self, value: str) -> Any:
        """Parse a YAML value to appropriate Python type"""
        value = value.strip().strip('"').strip("'")
        
        # Boolean values
        if value.lower() in ('true', 'yes'):
            return True
        if value.lower() in ('false', 'no'):
            return False
        
        # None/null
        if value.lower() in ('null', 'none', '~', ''):
            return None
        
        # Numbers
        try:
            if '.' in value:
                return float(value)
            return int(value)
        except ValueError:
            pass
        
        # String
        return value
    
    def _create_default_config(self, filepath: str, config: Dict[str, Any]):
        """Create default configuration file"""
        try:
            os.makedirs(os.path.dirname(filepath), exist_ok=True)
            
            if YAML_AVAILABLE:
                with open(filepath, 'w', encoding='utf-8') as f:
                    yaml.dump(config, f, default_flow_style=False, sort_keys=False)
                print(f"Created default configuration at {filepath}")
            else:
                # Create simple YAML format
                with open(filepath, 'w', encoding='utf-8') as f:
                    f.write("# Second Brain Configuration\n")
                    f.write(f"# Created: {datetime.now().isoformat()}\n\n")
                    self._write_simple_yaml(f, config)
                print(f"Created default configuration at {filepath}")
        except Exception as e:
            print(f"Warning: Could not create default config: {e}")
    
    def _write_simple_yaml(self, f, data: Dict, indent: int = 0):
        """Write simple YAML format"""
        for key, value in data.items():
            if isinstance(value, dict):
                f.write(f"{'  ' * indent}{key}:\n")
                self._write_simple_yaml(f, value, indent + 1)
            else:
                if isinstance(value, str):
                    f.write(f"{'  ' * indent}{key}: \"{value}\"\n")
                elif isinstance(value, bool):
                    f.write(f"{'  ' * indent}{key}: {'true' if value else 'false'}\n")
                elif value is None:
                    f.write(f"{'  ' * indent}{key}: null\n")
                else:
                    f.write(f"{'  ' * indent}{key}: {value}\n")
    
    def load_search_index(self) -> Dict[str, Any]:
        """Load search index"""
        try:
            if os.path.exists(SEARCH_INDEX_FILE):
                with open(SEARCH_INDEX_FILE, 'r') as f:
                    return json.load(f)
            else:
                return {"files": []}
        except Exception as e:
            print(f"Warning: Could not load search index: {e}")
            return {"files": []}
    
    def load_ai_cache(self) -> Dict[str, Any]:
        """Load AI response cache"""
        try:
            if os.path.exists(AI_CACHE_FILE):
                with open(AI_CACHE_FILE, 'r') as f:
                    return json.load(f)
            else:
                return {}
        except Exception as e:
            print(f"Warning: Could not load AI cache: {e}")
            return {}
    
    def save_ai_cache(self):
        """Save AI response cache"""
        try:
            os.makedirs(os.path.dirname(AI_CACHE_FILE), exist_ok=True)
            with open(AI_CACHE_FILE, 'w') as f:
                json.dump(self.ai_cache, f, indent=2)
        except Exception as e:
            print(f"Warning: Could not save AI cache: {e}")
    
    def get_config(self, key_path: str, default: Any = None) -> Any:
        """
        Get configuration value using dot notation
        
        Args:
            key_path: Path to config key (e.g., 'search.max_results')
            default: Default value if key not found
            
        Returns:
            Configuration value or default
        """
        keys = key_path.split('.')
        value = self.config
        
        try:
            for key in keys:
                value = value[key]
            return value
        except (KeyError, TypeError):
            return default
    
    def set_config(self, key_path: str, value: Any) -> bool:
        """
        Set configuration value using dot notation
        
        Args:
            key_path: Path to config key (e.g., 'search.max_results')
            value: Value to set
            
        Returns:
            True if successful, False otherwise
        """
        keys = key_path.split('.')
        
        # Navigate to parent
        target = self.config
        for key in keys[:-1]:
            if key not in target:
                target[key] = {}
            target = target[key]
        
        # Set value
        target[keys[-1]] = value
        return True
    
    def save_config(self) -> bool:
        """Save configuration to file"""
        try:
            os.makedirs(os.path.dirname(CONFIG_FILE), exist_ok=True)
            
            if YAML_AVAILABLE:
                with open(CONFIG_FILE, 'w', encoding='utf-8') as f:
                    yaml.dump(self.config, f, default_flow_style=False, sort_keys=False)
            else:
                with open(CONFIG_FILE, 'w', encoding='utf-8') as f:
                    f.write("# Second Brain Configuration\n")
                    f.write(f"# Updated: {datetime.now().isoformat()}\n\n")
                    self._write_simple_yaml(f, self.config)
            
            return True
        except Exception as e:
            print(f"Error saving configuration: {e}")
            return False
    
    def analyze_note_content(self, content: str) -> Dict[str, Any]:
        """Analyze note content for insights"""
        analysis = {
            "word_count": len(content.split()),
            "tags": re.findall(r'#(\w+)', content),
            "links": re.findall(r'\[\[([^\]]+)\]\]', content),
            "tasks": re.findall(r'- \[ \](.+)', content),
            "completed_tasks": re.findall(r'- \[x\](.+)', content),
            "key_topics": self.extract_key_topics(content),
            "sentiment": self.analyze_sentiment(content),
            "readability": self.calculate_readability(content)
        }
        return analysis
    
    def extract_key_topics(self, content: str) -> List[str]:
        """Extract key topics from content"""
        # Simple keyword extraction based on frequency and importance
        words = re.findall(r'\b\w+\b', content.lower())
        word_freq = {}
        
        # Filter out common words
        stop_words = {'the', 'a', 'an', 'and', 'or', 'but', 'in', 'on', 'at', 'to', 'for', 'of', 'with', 'by', 'is', 'are', 'was', 'were', 'be', 'been', 'have', 'has', 'had', 'do', 'does', 'did', 'will', 'would', 'could', 'should', 'may', 'might', 'can', 'this', 'that', 'these', 'those', 'i', 'you', 'he', 'she', 'it', 'we', 'they', 'me', 'him', 'her', 'us', 'them'}
        
        for word in words:
            if word not in stop_words and len(word) > 3:
                word_freq[word] = word_freq.get(word, 0) + 1
        
        # Return top 5 most frequent words
        sorted_words = sorted(word_freq.items(), key=lambda x: x[1], reverse=True)
        return [word for word, freq in sorted_words[:5]]
    
    def analyze_sentiment(self, content: str) -> str:
        """Simple sentiment analysis"""
        positive_words = {'good', 'great', 'excellent', 'amazing', 'wonderful', 'fantastic', 'awesome', 'love', 'like', 'enjoy', 'happy', 'excited', 'motivated', 'inspired', 'successful', 'achieved', 'completed', 'finished', 'learned', 'discovered', 'improved', 'better', 'best'}
        negative_words = {'bad', 'terrible', 'awful', 'horrible', 'hate', 'dislike', 'sad', 'angry', 'frustrated', 'disappointed', 'failed', 'lost', 'missed', 'worried', 'anxious', 'stressed', 'difficult', 'hard', 'challenging', 'problem', 'issue', 'error', 'mistake'}
        
        words = set(re.findall(r'\b\w+\b', content.lower()))
        positive_count = len(words.intersection(positive_words))
        negative_count = len(words.intersection(negative_words))
        
        if positive_count > negative_count:
            return "positive"
        elif negative_count > positive_count:
            return "negative"
        else:
            return "neutral"
    
    def calculate_readability(self, content: str) -> Dict[str, Any]:
        """Calculate readability metrics"""
        sentences = re.split(r'[.!?]+', content)
        words = content.split()
        syllables = self.count_syllables(content)
        
        if len(sentences) == 0 or len(words) == 0:
            return {"flesch_reading_ease": 0, "grade_level": "Unknown"}
        
        # Flesch Reading Ease
        flesch_score = 206.835 - (1.015 * (len(words) / len(sentences))) - (84.6 * (syllables / len(words)))
        flesch_score = max(0, min(100, flesch_score))
        
        # Grade level approximation
        if flesch_score >= 90:
            grade = "5th grade"
        elif flesch_score >= 80:
            grade = "6th grade"
        elif flesch_score >= 70:
            grade = "7th grade"
        elif flesch_score >= 60:
            grade = "8th-9th grade"
        elif flesch_score >= 50:
            grade = "10th-12th grade"
        elif flesch_score >= 30:
            grade = "College"
        else:
            grade = "College graduate"
        
        return {
            "flesch_reading_ease": round(flesch_score, 1),
            "grade_level": grade,
            "sentences": len(sentences),
            "words": len(words),
            "syllables": syllables
        }
    
    def count_syllables(self, text: str) -> int:
        """Count syllables in text (approximate)"""
        text = text.lower()
        count = 0
        vowels = "aeiouy"
        on_vowel = False
        
        for char in text:
            is_vowel = char in vowels
            if is_vowel and not on_vowel:
                count += 1
            on_vowel = is_vowel
        
        return max(1, count)
    
    def generate_insights(self, content: str) -> List[str]:
        """Generate insights about the content"""
        analysis = self.analyze_note_content(content)
        insights = []
        
        # Task insights
        if analysis["tasks"]:
            insights.append(f"📋 You have {len(analysis['tasks'])} incomplete tasks")
        if analysis["completed_tasks"]:
            insights.append(f"✅ You completed {len(analysis['completed_tasks'])} tasks")
        
        # Content insights
        if analysis["word_count"] > 500:
            insights.append("📝 This is a substantial note with detailed content")
        elif analysis["word_count"] < 100:
            insights.append("💡 This is a concise note - consider expanding on key points")
        
        # Tag insights
        if analysis["tags"]:
            insights.append(f"🏷️ Note is tagged with: {', '.join(analysis['tags'])}")
        
        # Sentiment insights
        if analysis["sentiment"] == "positive":
            insights.append("😊 Note has a positive tone")
        elif analysis["sentiment"] == "negative":
            insights.append("😔 Note has a negative tone - consider what's challenging you")
        
        # Readability insights
        readability = analysis["readability"]
        if readability["flesch_reading_ease"] > 80:
            insights.append("📖 Content is very easy to read")
        elif readability["flesch_reading_ease"] < 30:
            insights.append("📚 Content is complex - consider simplifying language")
        
        return insights
    
    def suggest_improvements(self, content: str) -> List[str]:
        """Suggest improvements for the note"""
        analysis = self.analyze_note_content(content)
        suggestions = []
        
        # Task suggestions
        if not analysis["tasks"] and not analysis["completed_tasks"]:
            suggestions.append("💡 Consider adding actionable tasks to make this note more actionable")
        
        # Tag suggestions
        if not analysis["tags"]:
            suggestions.append("🏷️ Add tags to make this note easier to find and categorize")
        
        # Link suggestions
        if not analysis["links"]:
            suggestions.append("🔗 Add links to related notes to build connections in your knowledge base")
        
        # Content suggestions
        if analysis["word_count"] < 50:
            suggestions.append("📝 Consider expanding this note with more details or examples")
        
        # Structure suggestions
        if not re.search(r'^##\s+', content, re.MULTILINE):
            suggestions.append("📋 Consider adding sections with ## headers to organize your thoughts")
        
        return suggestions
    
    def find_related_notes(self, content: str, limit: int = 5) -> List[Dict[str, Any]]:
        """Find related notes based on content similarity"""
        if not self.search_index.get("files"):
            return []
        
        # Extract key topics
        key_topics = self.extract_key_topics(content)
        related_notes = []
        
        for file_info in self.search_index["files"]:
            if "content" not in file_info:
                continue
            
            # Calculate similarity score
            similarity = 0
            file_content = file_info["content"].lower()
            
            for topic in key_topics:
                if topic.lower() in file_content:
                    similarity += 1
            
            if similarity > 0:
                related_notes.append({
                    "path": file_info["path"],
                    "filename": file_info["filename"],
                    "similarity": similarity,
                    "tags": file_info.get("tags", "").split(),
                    "word_count": file_info.get("word_count", 0)
                })
        
        # Sort by similarity and return top results
        related_notes.sort(key=lambda x: x["similarity"], reverse=True)
        return related_notes[:limit]
    
    def generate_summary(self, content: str, max_length: int = 200) -> str:
        """Generate a summary of the content"""
        sentences = re.split(r'[.!?]+', content)
        if not sentences:
            return "No content to summarize"
        
        # Simple summary: first few sentences
        summary = ""
        for sentence in sentences:
            if len(summary + sentence) < max_length:
                summary += sentence + ". "
            else:
                break
        
        return summary.strip() or "Content is too short to summarize"
    
    def process_note(self, file_path: str) -> Dict[str, Any]:
        """Process a note file and return analysis"""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            analysis = self.analyze_note_content(content)
            insights = self.generate_insights(content)
            suggestions = self.suggest_improvements(content)
            related_notes = self.find_related_notes(content)
            summary = self.generate_summary(content)
            
            return {
                "file_path": file_path,
                "analysis": analysis,
                "insights": insights,
                "suggestions": suggestions,
                "related_notes": related_notes,
                "summary": summary,
                "processed_at": datetime.now().isoformat()
            }
        except Exception as e:
            return {"error": str(e), "file_path": file_path}
    
    def interactive_analysis(self, file_path: str):
        """Interactive analysis of a note"""
        result = self.process_note(file_path)
        
        if "error" in result:
            print(f"❌ Error processing file: {result['error']}")
            return
        
        print(f"\n🧠 AI Analysis of: {file_path}")
        print("=" * 50)
        
        # Show summary
        print(f"\n📝 Summary:")
        print(f"   {result['summary']}")
        
        # Show insights
        if result["insights"]:
            print(f"\n💡 Insights:")
            for insight in result["insights"]:
                print(f"   {insight}")
        
        # Show suggestions
        if result["suggestions"]:
            print(f"\n🔧 Suggestions:")
            for suggestion in result["suggestions"]:
                print(f"   {suggestion}")
        
        # Show related notes
        if result["related_notes"]:
            print(f"\n🔗 Related Notes:")
            for note in result["related_notes"]:
                print(f"   📄 {note['filename']} (similarity: {note['similarity']})")
                print(f"      📍 {note['path']}")
        
        # Show detailed analysis
        analysis = result["analysis"]
        print(f"\n📊 Detailed Analysis:")
        print(f"   📝 Word count: {analysis['word_count']}")
        print(f"   🏷️ Tags: {', '.join(analysis['tags']) if analysis['tags'] else 'None'}")
        print(f"   🔗 Links: {', '.join(analysis['links']) if analysis['links'] else 'None'}")
        print(f"   ✅ Tasks: {len(analysis['tasks'])} incomplete, {len(analysis['completed_tasks'])} completed")
        print(f"   😊 Sentiment: {analysis['sentiment']}")
        print(f"   📖 Readability: {analysis['readability']['flesch_reading_ease']} ({analysis['readability']['grade_level']})")

def main():
    parser = argparse.ArgumentParser(description="AI Assistant for Second Brain")
    parser.add_argument("file", nargs="?", help="File to analyze")
    parser.add_argument("-a", "--analyze", action="store_true", help="Analyze note content")
    parser.add_argument("-i", "--insights", action="store_true", help="Show insights only")
    parser.add_argument("-s", "--suggestions", action="store_true", help="Show suggestions only")
    parser.add_argument("-r", "--related", action="store_true", help="Show related notes only")
    parser.add_argument("-c", "--cache", action="store_true", help="Show AI cache info")
    parser.add_argument("--clear-cache", action="store_true", help="Clear AI cache")
    
    args = parser.parse_args()
    
    ai = SecondBrainAI()
    
    if args.clear_cache:
        ai.ai_cache = {}
        ai.save_ai_cache()
        print("✅ AI cache cleared")
        return
    
    if args.cache:
        print(f"📊 AI Cache Info:")
        print(f"   Cached responses: {len(ai.ai_cache)}")
        print(f"   Cache file: {AI_CACHE_FILE}")
        return
    
    if not args.file:
        print("❌ Please specify a file to analyze")
        print("Usage: python ai_assistant.py <file> [options]")
        return
    
    if not os.path.exists(args.file):
        print(f"❌ File not found: {args.file}")
        return
    
    if args.analyze or not any([args.insights, args.suggestions, args.related]):
        ai.interactive_analysis(args.file)
    else:
        result = ai.process_note(args.file)
        
        if "error" in result:
            print(f"❌ Error: {result['error']}")
            return
        
        if args.insights:
            print("💡 Insights:")
            for insight in result["insights"]:
                print(f"   {insight}")
        
        if args.suggestions:
            print("🔧 Suggestions:")
            for suggestion in result["suggestions"]:
                print(f"   {suggestion}")
        
        if args.related:
            print("🔗 Related Notes:")
            for note in result["related_notes"]:
                print(f"   📄 {note['filename']} (similarity: {note['similarity']})")
                print(f"      📍 {note['path']}")

if __name__ == "__main__":
    main()
