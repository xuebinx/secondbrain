"""
Integration tests for Second Brain system
Tests end-to-end workflows and script interactions
"""

import os
import sys
import json
import subprocess
import tempfile
import shutil
from pathlib import Path
import pytest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'Scripts'))


class TestSearchIntegration:
    """Test search workflow integration"""
    
    @pytest.mark.integration
    def test_build_and_search_workflow(self, sample_notes_dir, temp_dir):
        """Test complete build → search workflow"""
        from semantic_search import SemanticSearchEngine
        from unittest.mock import patch
        
        # Build embeddings
        with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
            with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cache.pkl')):
                with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'meta.json')):
                    with patch('semantic_search.SentenceTransformer'):
                        engine = SemanticSearchEngine(force_cpu=True)
                        embeddings = engine.build_embeddings(search_dirs=[sample_notes_dir])
        
        # Verify embeddings were created
        assert len(embeddings) > 0
        
        # Perform search
        results = engine.search("productivity tips", top_k=3)
        
        # Verify results
        assert isinstance(results, list)
        for path, score, metadata in results:
            assert os.path.exists(path) or path.endswith('.md')
            assert 0.0 <= score <= 1.0
    
    @pytest.mark.integration
    def test_ai_assistant_with_semantic_search(self, sample_notes_dir, temp_dir):
        """Test AI assistant integration with semantic search"""
        from ai_assistant import SecondBrainAI
        from semantic_search import SemanticSearchEngine
        from unittest.mock import patch
        
        # Build search index for AI assistant
        search_index = {
            "indexed_at": "2025-10-14T00:00:00Z",
            "files": []
        }
        
        for root, dirs, files in os.walk(sample_notes_dir):
            for file in files:
                if file.endswith('.md'):
                    file_path = os.path.join(root, file)
                    with open(file_path, 'r') as f:
                        content = f.read()
                    
                    search_index["files"].append({
                        "path": file_path,
                        "filename": file,
                        "content": content,
                        "tags": "",
                        "word_count": len(content.split())
                    })
        
        # Save index
        index_file = os.path.join(temp_dir, 'search_index.json')
        with open(index_file, 'w') as f:
            json.dump(search_index, f)
        
        # Process a note
        test_note = os.path.join(sample_notes_dir, "productivity.md")
        
        with patch('ai_assistant.SEARCH_INDEX_FILE', index_file):
            with patch('ai_assistant.CONFIG_FILE', os.path.join(temp_dir, 'config.yaml')):
                with patch('ai_assistant.AI_CACHE_FILE', os.path.join(temp_dir, 'ai_cache.json')):
                    ai = SecondBrainAI()
                    result = ai.process_note(test_note)
        
        # Verify analysis
        assert 'analysis' in result
        assert 'insights' in result
        assert 'related_notes' in result
    
    @pytest.mark.integration
    @pytest.mark.slow
    def test_incremental_update_workflow(self, sample_notes_dir, temp_dir):
        """Test incremental index update workflow"""
        from semantic_search import SemanticSearchEngine
        from unittest.mock import patch
        import time
        
        with patch('semantic_search.SentenceTransformer'):
            # Initial build
            with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
                with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cache.pkl')):
                    with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'meta.json')):
                        engine = SemanticSearchEngine(force_cpu=True)
                        initial_embeddings = engine.build_embeddings(search_dirs=[sample_notes_dir])
                        initial_count = len(initial_embeddings)
            
            # Add new note
            new_note = os.path.join(sample_notes_dir, "new_integration_test.md")
            with open(new_note, 'w') as f:
                f.write("# New Note\n\nIntegration test content.")
            
            time.sleep(0.1)  # Ensure different timestamp
            
            # Incremental build
            with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
                with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cache.pkl')):
                    with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'meta.json')):
                        engine2 = SemanticSearchEngine(force_cpu=True)
                        updated_embeddings = engine2.build_embeddings(search_dirs=[sample_notes_dir])
            
            # Should have one more embedding
            assert len(updated_embeddings) == initial_count + 1
            
            # Old embeddings should still be cached
            assert len(engine2.embeddings_cache) == initial_count + 1


class TestCacheManagement:
    """Test cache persistence and management"""
    
    @pytest.mark.integration
    def test_cache_persistence_across_sessions(self, sample_notes_dir, temp_dir):
        """Test that cache persists across different sessions"""
        from semantic_search import SemanticSearchEngine
        from unittest.mock import patch
        
        cache_file = os.path.join(temp_dir, 'persistent_cache.pkl')
        meta_file = os.path.join(temp_dir, 'persistent_meta.json')
        
        with patch('semantic_search.SentenceTransformer'):
            # Session 1: Build cache
            with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
                with patch('semantic_search.EMBEDDINGS_CACHE_FILE', cache_file):
                    with patch('semantic_search.EMBEDDINGS_METADATA_FILE', meta_file):
                        engine1 = SemanticSearchEngine(force_cpu=True)
                        engine1.build_embeddings(search_dirs=[sample_notes_dir])
                        count1 = len(engine1.embeddings_cache)
            
            # Verify files exist
            assert os.path.exists(cache_file)
            assert os.path.exists(meta_file)
            
            # Session 2: Load from cache
            with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
                with patch('semantic_search.EMBEDDINGS_CACHE_FILE', cache_file):
                    with patch('semantic_search.EMBEDDINGS_METADATA_FILE', meta_file):
                        engine2 = SemanticSearchEngine(force_cpu=True)
                        count2 = len(engine2.embeddings_cache)
            
            # Should have same number of embeddings
            assert count1 == count2
    
    @pytest.mark.integration
    def test_cache_invalidation_workflow(self, sample_notes_dir, temp_dir):
        """Test cache invalidation when files change"""
        from semantic_search import SemanticSearchEngine
        from unittest.mock import patch
        import time
        
        test_file = os.path.join(sample_notes_dir, "cache_test.md")
        cache_file = os.path.join(temp_dir, 'invalidation_cache.pkl')
        meta_file = os.path.join(temp_dir, 'invalidation_meta.json')
        
        # Create initial file
        with open(test_file, 'w') as f:
            f.write("# Original Content")
        
        with patch('semantic_search.SentenceTransformer'):
            # Build initial cache
            with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
                with patch('semantic_search.EMBEDDINGS_CACHE_FILE', cache_file):
                    with patch('semantic_search.EMBEDDINGS_METADATA_FILE', meta_file):
                        engine1 = SemanticSearchEngine(force_cpu=True)
                        engine1.build_embeddings(search_dirs=[sample_notes_dir])
                        original_hash = engine1.metadata.get(test_file, {}).get('file_hash')
            
            # Modify file
            time.sleep(0.1)
            with open(test_file, 'w') as f:
                f.write("# Modified Content\n\nThis is completely different.")
            
            # Rebuild - should detect change
            with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
                with patch('semantic_search.EMBEDDINGS_CACHE_FILE', cache_file):
                    with patch('semantic_search.EMBEDDINGS_METADATA_FILE', meta_file):
                        engine2 = SemanticSearchEngine(force_cpu=True)
                        engine2.build_embeddings(search_dirs=[sample_notes_dir])
                        new_hash = engine2.metadata.get(test_file, {}).get('file_hash')
            
            # Hash should be different
            assert original_hash != new_hash


class TestEndToEndWorkflows:
    """Test complete end-to-end workflows"""
    
    @pytest.mark.integration
    @pytest.mark.slow
    def test_complete_note_lifecycle(self, temp_dir):
        """Test: Create note → Index → Search → Analyze"""
        from semantic_search import SemanticSearchEngine
        from ai_assistant import SecondBrainAI
        from unittest.mock import patch
        
        notes_dir = os.path.join(temp_dir, "notes")
        os.makedirs(notes_dir)
        
        # Step 1: Create a note
        note_path = os.path.join(notes_dir, "lifecycle_test.md")
        with open(note_path, 'w') as f:
            f.write("""# Lifecycle Test Note

This note tests the complete workflow from creation to analysis.

## Tasks
- [ ] Test indexing
- [ ] Test search
- [x] Create note

Great progress on this exciting project!

#test #integration #workflow
""")
        
        # Step 2: Index the note
        with patch('semantic_search.SentenceTransformer'):
            with patch('semantic_search.SEARCH_DIRS', [notes_dir]):
                with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cache.pkl')):
                    with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'meta.json')):
                        search_engine = SemanticSearchEngine(force_cpu=True)
                        embeddings = search_engine.build_embeddings(search_dirs=[notes_dir])
        
        assert len(embeddings) > 0
        
        # Step 3: Search for the note
        results = search_engine.search("workflow testing", top_k=5)
        assert len(results) > 0
        
        # Step 4: Analyze the note
        with patch('ai_assistant.CONFIG_FILE', os.path.join(temp_dir, 'config.yaml')):
            with patch('ai_assistant.SEARCH_INDEX_FILE', os.path.join(temp_dir, 'index.json')):
                with patch('ai_assistant.AI_CACHE_FILE', os.path.join(temp_dir, 'ai_cache.json')):
                    ai = SecondBrainAI()
                    analysis = ai.process_note(note_path)
        
        # Verify analysis
        assert 'analysis' in analysis
        assert analysis['analysis']['sentiment'] == 'positive'
        assert len(analysis['analysis']['tasks']) > 0
        assert len(analysis['analysis']['tags']) > 0
    
    @pytest.mark.integration
    def test_multi_note_search_ranking(self, sample_notes_dir, temp_dir):
        """Test search ranking across multiple notes"""
        from semantic_search import SemanticSearchEngine
        from unittest.mock import patch
        
        with patch('semantic_search.SentenceTransformer'):
            with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
                with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'rank_cache.pkl')):
                    with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'rank_meta.json')):
                        engine = SemanticSearchEngine(force_cpu=True)
                        engine.build_embeddings(search_dirs=[sample_notes_dir])
        
        # Search with specific query
        results = engine.search("productivity and habits", top_k=10)
        
        # Results should be ranked by relevance
        if len(results) > 1:
            scores = [score for _, score, _ in results]
            # Scores should be in descending order
            assert scores == sorted(scores, reverse=True)


class TestErrorHandling:
    """Test error handling in integrated workflows"""
    
    @pytest.mark.integration
    def test_corrupted_cache_recovery(self, temp_dir):
        """Test recovery from corrupted cache files"""
        from semantic_search import SemanticSearchEngine
        from unittest.mock import patch
        
        cache_file = os.path.join(temp_dir, 'corrupted_cache.pkl')
        
        # Create corrupted cache
        with open(cache_file, 'w') as f:
            f.write("This is not a valid pickle file!")
        
        # Should handle gracefully
        with patch('semantic_search.SentenceTransformer'):
            with patch('semantic_search.EMBEDDINGS_CACHE_FILE', cache_file):
                with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'meta.json')):
                    engine = SemanticSearchEngine(force_cpu=True)
                    
                    # Should start with empty cache
                    assert len(engine.embeddings_cache) == 0
    
    @pytest.mark.integration
    def test_missing_files_cleanup(self, sample_notes_dir, temp_dir):
        """Test cleanup of deleted files from cache"""
        from semantic_search import SemanticSearchEngine
        from unittest.mock import patch
        import time
        
        # Create temporary note
        temp_note = os.path.join(sample_notes_dir, "temporary_note.md")
        with open(temp_note, 'w') as f:
            f.write("# Temporary Note")
        
        with patch('semantic_search.SentenceTransformer'):
            # Build cache with temporary note
            with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
                with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cleanup_cache.pkl')):
                    with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'cleanup_meta.json')):
                        engine1 = SemanticSearchEngine(force_cpu=True)
                        engine1.build_embeddings(search_dirs=[sample_notes_dir])
                        count_with_temp = len(engine1.embeddings_cache)
            
            # Delete temporary note
            os.remove(temp_note)
            time.sleep(0.1)
            
            # Rebuild - should clean up deleted file
            with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
                with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cleanup_cache.pkl')):
                    with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'cleanup_meta.json')):
                        engine2 = SemanticSearchEngine(force_cpu=True)
                        engine2.build_embeddings(search_dirs=[sample_notes_dir])
                        count_after_cleanup = len(engine2.embeddings_cache)
            
            # Should have one less embedding
            assert count_after_cleanup == count_with_temp - 1

