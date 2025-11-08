#!/usr/bin/env python3
"""
Semantic Search Module for Second Brain
Uses sentence-transformers for local, AI-powered semantic search
"""

import os
import sys
import json
import pickle
import argparse
from pathlib import Path
from datetime import datetime
from typing import List, Dict, Tuple, Any
import numpy as np
import platform

# Import index manager for auto-refresh
try:
    from index_manager import IndexManager
    INDEX_MANAGER_AVAILABLE = True
except ImportError:
    INDEX_MANAGER_AVAILABLE = False

# Import logger for error handling and logging
try:
    from logger import get_logger, ErrorContext, log_script_execution, log_script_completion
    LOGGER_AVAILABLE = True
except ImportError:
    LOGGER_AVAILABLE = False
    # Fallback: create dummy logger
    class DummyLogger:
        def debug(self, msg): pass
        def info(self, msg): pass
        def warning(self, msg): pass
        def error(self, msg, **kwargs): print(f"ERROR: {msg}")
        def exception(self, msg, **kwargs): print(f"EXCEPTION: {msg}")
    
    def get_logger(*args, **kwargs):
        return DummyLogger()

# Check if sentence-transformers is available
try:
    from sentence_transformers import SentenceTransformer
    import torch
    SEMANTIC_SEARCH_AVAILABLE = True
except ImportError:
    SEMANTIC_SEARCH_AVAILABLE = False
    print("Warning: sentence-transformers not installed. Run: pip install sentence-transformers")

# Configuration
EMBEDDINGS_CACHE_FILE = os.path.join("Config", "embeddings_cache.pkl")
EMBEDDINGS_METADATA_FILE = os.path.join("Config", "embeddings_metadata.json")
MODEL_NAME = "all-MiniLM-L6-v2"  # Fast, efficient model (384 dimensions)
SEARCH_DIRS = ["Areas", "Projects", "Resources", "Knowledge", "Templates"]


class SemanticSearchEngine:
    """Semantic search engine using sentence transformers"""
    
    def __init__(self, model_name: str = MODEL_NAME, force_cpu: bool = False):
        """Initialize the semantic search engine"""
        self.logger = get_logger("SemanticSearch")
        
        self.logger.info("Initializing semantic search engine")
        self.logger.debug(f"Model: {model_name}, Force CPU: {force_cpu}")
        
        if not SEMANTIC_SEARCH_AVAILABLE:
            error_msg = "sentence-transformers not installed. Run: pip install sentence-transformers"
            self.logger.error(error_msg)
            raise ImportError(error_msg)
        
        self.model_name = model_name
        self.model = None
        self.embeddings_cache = {}
        self.metadata = {}
        self.device = 'cpu' if force_cpu else ('cuda' if torch.cuda.is_available() else 'cpu')
        
        print(f"🧠 Initializing semantic search engine...")
        print(f"📦 Model: {model_name}")
        print(f"💻 Device: {self.device}")
        print(f"🖥️  Platform: {platform.system()} {platform.release()}")
        
        self.logger.info(f"Device selected: {self.device}")
        self.logger.info(f"Platform: {platform.system()} {platform.release()}")
        
        self._load_model()
        self._load_cache()
    
    def _load_model(self):
        """Load the sentence transformer model"""
        self.logger.info(f"Loading model: {self.model_name}")
        try:
            self.model = SentenceTransformer(self.model_name, device=self.device)
            print(f"✅ Model loaded successfully!")
            self.logger.info("Model loaded successfully")
        except Exception as e:
            error_msg = f"Error loading model: {e}"
            print(f"❌ {error_msg}")
            self.logger.error(error_msg, exc_info=True)
            raise
    
    def _load_cache(self):
        """Load cached embeddings"""
        self.logger.info("Loading embeddings cache")
        try:
            if os.path.exists(EMBEDDINGS_CACHE_FILE):
                with open(EMBEDDINGS_CACHE_FILE, 'rb') as f:
                    self.embeddings_cache = pickle.load(f)
                print(f"📦 Loaded {len(self.embeddings_cache)} cached embeddings")
                self.logger.info(f"Loaded {len(self.embeddings_cache)} cached embeddings")
            
            if os.path.exists(EMBEDDINGS_METADATA_FILE):
                with open(EMBEDDINGS_METADATA_FILE, 'r') as f:
                    self.metadata = json.load(f)
                self.logger.info(f"Loaded metadata for {len(self.metadata)} files")
        except Exception as e:
            warning_msg = f"Could not load cache: {e}"
            print(f"⚠️  Warning: {warning_msg}")
            self.logger.warning(warning_msg, exc_info=True)
            self.embeddings_cache = {}
            self.metadata = {}
    
    def _save_cache(self):
        """Save embeddings cache"""
        try:
            os.makedirs(os.path.dirname(EMBEDDINGS_CACHE_FILE), exist_ok=True)
            
            with open(EMBEDDINGS_CACHE_FILE, 'wb') as f:
                pickle.dump(self.embeddings_cache, f)
            
            with open(EMBEDDINGS_METADATA_FILE, 'w') as f:
                json.dump(self.metadata, f, indent=2)
            
            print(f"💾 Saved {len(self.embeddings_cache)} embeddings to cache")
        except Exception as e:
            print(f"⚠️  Warning: Could not save cache: {e}")
    
    def _get_file_hash(self, file_path: str) -> str:
        """Get a hash of the file for cache invalidation"""
        try:
            stat = os.stat(file_path)
            return f"{stat.st_mtime}_{stat.st_size}"
        except Exception:
            return ""
    
    def _read_file_content(self, file_path: str) -> str:
        """Read and clean file content"""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # Remove metadata section at the bottom
            if '---' in content:
                parts = content.split('---')
                if len(parts) > 1:
                    content = '---'.join(parts[:-1])
            
            return content.strip()
        except Exception as e:
            print(f"⚠️  Warning: Could not read {file_path}: {e}")
            return ""
    
    def _extract_title(self, content: str) -> str:
        """Extract title from markdown content"""
        lines = content.split('\n')
        for line in lines:
            if line.startswith('# '):
                return line[2:].strip()
        return "Untitled"
    
    def find_all_notes(self, search_dirs: List[str] = None) -> List[str]:
        """Find all markdown files in search directories"""
        if search_dirs is None:
            search_dirs = SEARCH_DIRS
        
        notes = []
        for search_dir in search_dirs:
            if os.path.exists(search_dir):
                for root, dirs, files in os.walk(search_dir):
                    for file in files:
                        if file.endswith('.md'):
                            notes.append(os.path.join(root, file))
        
        return notes
    
    def build_embeddings(self, force_rebuild: bool = False, search_dirs: List[str] = None) -> Dict[str, np.ndarray]:
        """Build embeddings for all notes"""
        print(f"\n🔨 Building embeddings...")
        
        notes = self.find_all_notes(search_dirs)
        print(f"📝 Found {len(notes)} notes")
        
        new_embeddings = 0
        cached_embeddings = 0
        
        for i, note_path in enumerate(notes):
            file_hash = self._get_file_hash(note_path)
            
            # Check if we have a valid cached embedding
            if not force_rebuild and note_path in self.embeddings_cache:
                cached_hash = self.metadata.get(note_path, {}).get('file_hash', '')
                if cached_hash == file_hash:
                    cached_embeddings += 1
                    if (i + 1) % 10 == 0:
                        print(f"⚡ Progress: {i + 1}/{len(notes)} ({cached_embeddings} cached, {new_embeddings} new)")
                    continue
            
            # Generate new embedding
            content = self._read_file_content(note_path)
            if not content:
                continue
            
            try:
                # Generate embedding
                embedding = self.model.encode(content, convert_to_numpy=True)
                
                # Cache it
                self.embeddings_cache[note_path] = embedding
                self.metadata[note_path] = {
                    'file_hash': file_hash,
                    'title': self._extract_title(content),
                    'word_count': len(content.split()),
                    'indexed_at': datetime.now().isoformat()
                }
                
                new_embeddings += 1
                
                if (i + 1) % 10 == 0:
                    print(f"⚡ Progress: {i + 1}/{len(notes)} ({cached_embeddings} cached, {new_embeddings} new)")
            
            except Exception as e:
                print(f"⚠️  Warning: Could not process {note_path}: {e}")
        
        # Remove deleted files from cache
        existing_notes = set(notes)
        cached_notes = set(self.embeddings_cache.keys())
        deleted_notes = cached_notes - existing_notes
        
        for note_path in deleted_notes:
            del self.embeddings_cache[note_path]
            if note_path in self.metadata:
                del self.metadata[note_path]
        
        if deleted_notes:
            print(f"🗑️  Removed {len(deleted_notes)} deleted notes from cache")
        
        # Save cache
        self._save_cache()
        
        print(f"\n✅ Embeddings built successfully!")
        print(f"   📦 Total: {len(self.embeddings_cache)} notes")
        print(f"   ✨ New: {new_embeddings}")
        print(f"   ⚡ Cached: {cached_embeddings}")
        print(f"   🗑️  Removed: {len(deleted_notes)}")
        
        return self.embeddings_cache
    
    def search(self, query: str, top_k: int = 10, min_score: float = 0.0, auto_refresh: bool = True) -> List[Tuple[str, float, Dict]]:
        """
        Perform semantic search
        
        Args:
            query: Search query
            top_k: Number of top results to return
            min_score: Minimum similarity score (0-1)
            auto_refresh: Auto-rebuild index if stale (default: True)
        
        Returns:
            List of (file_path, similarity_score, metadata) tuples
        """
        # Check if index needs refresh
        if auto_refresh and INDEX_MANAGER_AVAILABLE:
            try:
                manager = IndexManager()
                if manager.should_auto_rebuild('semantic'):
                    status = manager.get_index_status()
                    age_days = status['semantic']['age_days']
                    
                    print(f"\n⚠️  Semantic index is {age_days} days old (rebuilding...)")
                    print("💡 This may take a few moments for the first search")
                    
                    # Check file count
                    if not status['performance']['within_limit']:
                        file_count = status['performance']['file_count']
                        print(f"⚠️  Large collection ({file_count} files). Consider manual rebuild.")
                        print("💡 Disable auto-refresh in Config/index_config.yaml if needed")
                    else:
                        # Auto-rebuild
                        self.build_embeddings(force_rebuild=False)
            except Exception as e:
                print(f"⚠️  Auto-refresh check failed: {e}")
        
        if not self.embeddings_cache:
            print("⚠️  No embeddings found. Please build embeddings first.")
            return []
        
        print(f"\n🔍 Searching for: '{query}'")
        
        # Generate query embedding
        query_embedding = self.model.encode(query, convert_to_numpy=True)
        
        # Calculate similarities
        results = []
        for note_path, note_embedding in self.embeddings_cache.items():
            # Cosine similarity
            similarity = np.dot(query_embedding, note_embedding) / (
                np.linalg.norm(query_embedding) * np.linalg.norm(note_embedding)
            )
            
            if similarity >= min_score:
                metadata = self.metadata.get(note_path, {})
                results.append((note_path, float(similarity), metadata))
        
        # Sort by similarity (descending)
        results.sort(key=lambda x: x[1], reverse=True)
        
        # Return top-k results
        return results[:top_k]
    
    def display_results(self, results: List[Tuple[str, float, Dict]], show_content: bool = False):
        """Display search results in a nice format"""
        if not results:
            print("❌ No results found")
            return
        
        print(f"\n✨ Found {len(results)} results:\n")
        
        for i, (file_path, score, metadata) in enumerate(results, 1):
            title = metadata.get('title', os.path.basename(file_path))
            word_count = metadata.get('word_count', 0)
            
            print(f"{i}. {title}")
            print(f"   📍 Path: {file_path}")
            print(f"   ⭐ Score: {score:.4f} ({int(score * 100)}% match)")
            print(f"   📝 Words: {word_count}")
            
            if show_content:
                content = self._read_file_content(file_path)
                preview = ' '.join(content.split()[:50])
                print(f"   📖 Preview: {preview}...")
            
            print()


def main():
    """Main CLI interface"""
    # Log script execution
    if LOGGER_AVAILABLE:
        log_script_execution("semantic_search.py", sys.argv[1:])
    
    parser = argparse.ArgumentParser(
        description="Semantic Search for Second Brain",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  %(prog)s --build                           # Build embeddings index
  %(prog)s --search "machine learning"       # Search for content
  %(prog)s -s "productivity tips" -k 5       # Search with top 5 results
  %(prog)s --build --force                   # Rebuild all embeddings
  %(prog)s -s "meeting notes" --preview      # Search with content preview
        """
    )
    
    parser.add_argument('-b', '--build', action='store_true', help='Build embeddings index')
    parser.add_argument('-s', '--search', type=str, help='Search query')
    parser.add_argument('-k', '--top-k', type=int, default=10, help='Number of results (default: 10)')
    parser.add_argument('--min-score', type=float, default=0.0, help='Minimum similarity score 0-1 (default: 0.0)')
    parser.add_argument('--force', action='store_true', help='Force rebuild all embeddings')
    parser.add_argument('--preview', action='store_true', help='Show content preview in results')
    parser.add_argument('--cpu', action='store_true', help='Force CPU usage (disable GPU)')
    parser.add_argument('--model', type=str, default=MODEL_NAME, help=f'Model name (default: {MODEL_NAME})')
    parser.add_argument('--stats', action='store_true', help='Show embeddings statistics')
    parser.add_argument('--no-auto-refresh', action='store_true', help='Disable automatic index refresh')
    parser.add_argument('--check-index', action='store_true', help='Check index status and exit')
    
    args = parser.parse_args()
    
    # Initialize search engine
    try:
        engine = SemanticSearchEngine(model_name=args.model, force_cpu=args.cpu)
    except ImportError:
        print("\n❌ Error: sentence-transformers not installed")
        print("📦 Install it with: pip install sentence-transformers")
        sys.exit(1)
    except Exception as e:
        print(f"\n❌ Error initializing search engine: {e}")
        sys.exit(1)
    
    # Check index status
    if args.check_index:
        if INDEX_MANAGER_AVAILABLE:
            try:
                manager = IndexManager()
                manager.print_status(quiet=False)
            except Exception as e:
                print(f"Error checking index: {e}")
        else:
            print("Index manager not available")
        return
    
    # Show statistics
    if args.stats:
        print(f"\n📊 Embeddings Statistics:")
        print(f"   Total notes indexed: {len(engine.embeddings_cache)}")
        if engine.metadata:
            total_words = sum(m.get('word_count', 0) for m in engine.metadata.values())
            print(f"   Total words indexed: {total_words:,}")
            if engine.metadata:
                latest = max(engine.metadata.values(), key=lambda x: x.get('indexed_at', ''))
                print(f"   Last updated: {latest.get('indexed_at', 'Unknown')}")
        
        # Also show index status if manager available
        if INDEX_MANAGER_AVAILABLE:
            try:
                manager = IndexManager()
                print()
                manager.print_status(quiet=False)
            except Exception as e:
                pass
        return
    
    # Build embeddings
    if args.build:
        engine.build_embeddings(force_rebuild=args.force)
        return
    
    # Search
    if args.search:
        auto_refresh = not args.no_auto_refresh
        results = engine.search(args.search, top_k=args.top_k, min_score=args.min_score, auto_refresh=auto_refresh)
        engine.display_results(results, show_content=args.preview)
        return
    
    # No action specified
    parser.print_help()


if __name__ == "__main__":
    try:
        main()
        if LOGGER_AVAILABLE:
            log_script_completion("semantic_search.py", success=True)
    except KeyboardInterrupt:
        print("\n⚠️  Operation cancelled by user")
        if LOGGER_AVAILABLE:
            logger = get_logger("SemanticSearch")
            logger.warning("Operation cancelled by user")
            log_script_completion("semantic_search.py", success=False, error_msg="User interrupted")
        sys.exit(130)
    except Exception as e:
        print(f"\n❌ Fatal error: {e}")
        if LOGGER_AVAILABLE:
            logger = get_logger("SemanticSearch")
            logger.exception(f"Fatal error: {e}")
            log_script_completion("semantic_search.py", success=False, error_msg=str(e))
        sys.exit(1)

