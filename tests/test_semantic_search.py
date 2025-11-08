"""
Unit tests for semantic_search.py module
"""

import os
import sys
import json
import pickle
import tempfile
import shutil
from pathlib import Path
from unittest.mock import Mock, MagicMock, patch, mock_open
import pytest
import numpy as np

# Import the module to test
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'Scripts'))


class TestSemanticSearchEngine:
    """Test suite for SemanticSearchEngine class"""
    
    @pytest.fixture
    def mock_model(self):
        """Mock sentence transformer model"""
        mock = MagicMock()
        mock.encode.return_value = np.random.rand(384).astype(np.float32)
        return mock
    
    @pytest.fixture
    def search_engine(self, temp_dir, monkeypatch):
        """Create a search engine instance with mocked model"""
        # Mock the model to avoid downloading
        mock_model = MagicMock()
        mock_model.encode.return_value = np.random.rand(384).astype(np.float32)
        
        with patch('semantic_search.SentenceTransformer', return_value=mock_model):
            with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cache.pkl')):
                with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'meta.json')):
                    from semantic_search import SemanticSearchEngine
                    engine = SemanticSearchEngine(force_cpu=True)
                    return engine
    
    @pytest.mark.unit
    def test_initialization(self, search_engine):
        """Test that search engine initializes correctly"""
        assert search_engine.model is not None
        assert search_engine.embeddings_cache == {}
        assert search_engine.metadata == {}
        assert search_engine.device == 'cpu'
    
    @pytest.mark.unit
    def test_get_file_hash(self, search_engine, temp_dir):
        """Test file hash generation"""
        # Create a test file
        test_file = os.path.join(temp_dir, "test.md")
        with open(test_file, 'w') as f:
            f.write("test content")
        
        hash1 = search_engine._get_file_hash(test_file)
        assert hash1 is not None
        assert isinstance(hash1, str)
        
        # Hash should be consistent
        hash2 = search_engine._get_file_hash(test_file)
        assert hash1 == hash2
        
        # Hash should change when file is modified
        import time
        time.sleep(0.1)
        with open(test_file, 'a') as f:
            f.write("\nmore content")
        
        hash3 = search_engine._get_file_hash(test_file)
        assert hash1 != hash3
    
    @pytest.mark.unit
    def test_read_file_content(self, search_engine, temp_dir):
        """Test file content reading"""
        test_file = os.path.join(temp_dir, "test.md")
        content = """# Test Note

This is test content.

---
*Created: 2025-10-14*
"""
        with open(test_file, 'w') as f:
            f.write(content)
        
        result = search_engine._read_file_content(test_file)
        
        # Should read content and remove metadata
        assert "Test Note" in result
        assert "test content" in result
        # Metadata section should be removed
        assert "*Created:" not in result
    
    @pytest.mark.unit
    def test_extract_title(self, search_engine):
        """Test title extraction from markdown"""
        content1 = "# My Title\n\nSome content"
        assert search_engine._extract_title(content1) == "My Title"
        
        content2 = "Some content\n## Not a title"
        assert search_engine._extract_title(content2) == "Untitled"
        
        content3 = ""
        assert search_engine._extract_title(content3) == "Untitled"
    
    @pytest.mark.unit
    def test_find_all_notes(self, search_engine, sample_notes_dir):
        """Test finding all markdown notes"""
        with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
            notes = search_engine.find_all_notes([sample_notes_dir])
        
        assert len(notes) > 0
        assert all(note.endswith('.md') for note in notes)
        
        # Check that specific files are found
        filenames = [os.path.basename(n) for n in notes]
        assert 'productivity.md' in filenames
        assert 'machine_learning.md' in filenames
    
    @pytest.mark.unit
    def test_save_and_load_cache(self, search_engine, temp_dir):
        """Test cache persistence"""
        # Create some mock data
        search_engine.embeddings_cache = {
            "test.md": np.random.rand(384).astype(np.float32)
        }
        search_engine.metadata = {
            "test.md": {
                "title": "Test",
                "word_count": 100
            }
        }
        
        # Save cache
        with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cache.pkl')):
            with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'meta.json')):
                search_engine._save_cache()
        
        # Verify files were created
        assert os.path.exists(os.path.join(temp_dir, 'cache.pkl'))
        assert os.path.exists(os.path.join(temp_dir, 'meta.json'))
        
        # Load cache in new instance
        with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cache.pkl')):
            with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'meta.json')):
                with patch('semantic_search.SentenceTransformer'):
                    from semantic_search import SemanticSearchEngine
                    new_engine = SemanticSearchEngine(force_cpu=True)
                    
                    assert len(new_engine.embeddings_cache) == 1
                    assert "test.md" in new_engine.metadata
    
    @pytest.mark.unit
    @pytest.mark.slow
    def test_build_embeddings(self, search_engine, sample_notes_dir, temp_dir):
        """Test embedding generation"""
        with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
            with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cache.pkl')):
                with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'meta.json')):
                    embeddings = search_engine.build_embeddings(search_dirs=[sample_notes_dir])
        
        # Should have created embeddings for all notes
        assert len(embeddings) > 0
        
        # Each embedding should be a numpy array
        for key, embedding in embeddings.items():
            assert isinstance(embedding, np.ndarray)
            assert embedding.shape == (384,)
        
        # Metadata should be populated
        assert len(search_engine.metadata) == len(embeddings)
    
    @pytest.mark.unit
    def test_search(self, search_engine):
        """Test semantic search functionality"""
        # Setup mock embeddings
        search_engine.embeddings_cache = {
            "note1.md": np.array([1.0] * 384, dtype=np.float32),
            "note2.md": np.array([0.5] * 384, dtype=np.float32),
            "note3.md": np.array([0.0] * 384, dtype=np.float32),
        }
        
        search_engine.metadata = {
            "note1.md": {"title": "Note 1", "word_count": 100},
            "note2.md": {"title": "Note 2", "word_count": 200},
            "note3.md": {"title": "Note 3", "word_count": 150},
        }
        
        # Mock the model to return a query embedding
        search_engine.model.encode.return_value = np.array([0.8] * 384, dtype=np.float32)
        
        # Perform search
        results = search_engine.search("test query", top_k=2)
        
        # Should return top 2 results
        assert len(results) <= 2
        
        # Each result should be a tuple of (path, score, metadata)
        for path, score, metadata in results:
            assert isinstance(path, str)
            assert isinstance(score, float)
            assert isinstance(metadata, dict)
            assert 0.0 <= score <= 1.0
    
    @pytest.mark.unit
    def test_search_with_min_score(self, search_engine):
        """Test search with minimum score threshold"""
        # Setup mock embeddings
        search_engine.embeddings_cache = {
            "high_match.md": np.array([1.0] * 384, dtype=np.float32),
            "low_match.md": np.array([0.1] * 384, dtype=np.float32),
        }
        
        search_engine.metadata = {
            "high_match.md": {"title": "High Match", "word_count": 100},
            "low_match.md": {"title": "Low Match", "word_count": 100},
        }
        
        # Mock the model
        search_engine.model.encode.return_value = np.array([0.9] * 384, dtype=np.float32)
        
        # Search with high threshold
        results = search_engine.search("test", top_k=10, min_score=0.5)
        
        # Should only return high scoring results
        for path, score, _ in results:
            assert score >= 0.5
    
    @pytest.mark.unit
    def test_search_empty_cache(self, search_engine):
        """Test search with no embeddings"""
        search_engine.embeddings_cache = {}
        
        results = search_engine.search("test query")
        
        assert results == []
    
    @pytest.mark.unit
    def test_incremental_build(self, search_engine, sample_notes_dir, temp_dir):
        """Test incremental embedding updates"""
        # First build
        with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
            with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cache.pkl')):
                with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'meta.json')):
                    embeddings1 = search_engine.build_embeddings(search_dirs=[sample_notes_dir])
                    initial_count = len(embeddings1)
        
        # Add a new note
        new_note = os.path.join(sample_notes_dir, "new_note.md")
        with open(new_note, 'w') as f:
            f.write("# New Note\n\nThis is a new note.")
        
        # Second build (should only process new note)
        with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
            with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cache.pkl')):
                with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'meta.json')):
                    embeddings2 = search_engine.build_embeddings(search_dirs=[sample_notes_dir])
        
        # Should have one more embedding
        assert len(embeddings2) == initial_count + 1
    
    @pytest.mark.unit
    def test_cache_invalidation_on_file_change(self, search_engine, sample_notes_dir, temp_dir):
        """Test that cache is invalidated when files change"""
        import time
        
        test_file = os.path.join(sample_notes_dir, "test.md")
        with open(test_file, 'w') as f:
            f.write("# Original Content")
        
        # Build initial embeddings
        with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
            with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cache.pkl')):
                with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'meta.json')):
                    search_engine.build_embeddings(search_dirs=[sample_notes_dir])
                    original_hash = search_engine.metadata.get(test_file, {}).get('file_hash')
        
        # Modify the file
        time.sleep(0.1)
        with open(test_file, 'w') as f:
            f.write("# Modified Content\n\nThis content has changed.")
        
        # Rebuild - should detect change
        with patch('semantic_search.SEARCH_DIRS', [sample_notes_dir]):
            with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cache.pkl')):
                with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'meta.json')):
                    search_engine.build_embeddings(search_dirs=[sample_notes_dir])
                    new_hash = search_engine.metadata.get(test_file, {}).get('file_hash')
        
        # Hash should have changed
        assert original_hash != new_hash


class TestSemanticSearchCLI:
    """Test command-line interface"""
    
    @pytest.mark.unit
    def test_cli_help(self):
        """Test CLI help message"""
        import subprocess
        
        result = subprocess.run(
            ['python3', 'Scripts/semantic_search.py', '--help'],
            capture_output=True,
            text=True
        )
        
        assert result.returncode == 0
        assert 'Semantic Search' in result.stdout
        assert '--search' in result.stdout
        assert '--build' in result.stdout
    
    @pytest.mark.unit
    @pytest.mark.slow
    def test_cli_stats_no_cache(self, temp_dir):
        """Test stats command with no cache"""
        with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'no_cache.pkl')):
            with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'no_meta.json')):
                import subprocess
                
                result = subprocess.run(
                    ['python3', 'Scripts/semantic_search.py', '--stats'],
                    capture_output=True,
                    text=True,
                    cwd=os.path.join(os.path.dirname(__file__), '..')
                )
                
                # Should handle missing cache gracefully
                assert 'Statistics' in result.stdout or result.returncode == 0


class TestEdgeCases:
    """Test edge cases and error handling"""
    
    @pytest.fixture
    def edge_case_engine(self, temp_dir):
        """Create a search engine for edge case testing"""
        from semantic_search import SemanticSearchEngine
        from unittest.mock import patch
        
        with patch('semantic_search.SentenceTransformer'):
            with patch('semantic_search.EMBEDDINGS_CACHE_FILE', os.path.join(temp_dir, 'cache.pkl')):
                with patch('semantic_search.EMBEDDINGS_METADATA_FILE', os.path.join(temp_dir, 'meta.json')):
                    engine = SemanticSearchEngine(force_cpu=True)
                    return engine
    
    @pytest.mark.unit
    def test_empty_note_file(self, edge_case_engine, temp_dir):
        """Test handling of empty notes"""
        empty_file = os.path.join(temp_dir, "empty.md")
        with open(empty_file, 'w') as f:
            f.write("")
        
        content = edge_case_engine._read_file_content(empty_file)
        assert content == ""
    
    @pytest.mark.unit
    def test_malformed_markdown(self, edge_case_engine, temp_dir):
        """Test handling of malformed markdown"""
        bad_file = os.path.join(temp_dir, "bad.md")
        with open(bad_file, 'w') as f:
            f.write("### ### ###\n\n```\nunclosed code block")
        
        # Should not crash
        content = edge_case_engine._read_file_content(bad_file)
        assert isinstance(content, str)
    
    @pytest.mark.unit
    def test_nonexistent_file(self, edge_case_engine):
        """Test handling of nonexistent files"""
        content = edge_case_engine._read_file_content("/nonexistent/file.md")
        assert content == ""
    
    @pytest.mark.unit
    def test_search_with_special_characters(self, edge_case_engine):
        """Test search with special characters in query"""
        # Create proper embeddings
        np.random.seed(42)
        edge_case_engine.embeddings_cache = {
            "note.md": np.random.rand(384).astype(np.float32)
        }
        edge_case_engine.metadata = {
            "note.md": {"title": "Note", "word_count": 100}
        }
        
        # Mock the model to return a proper query embedding
        edge_case_engine.model.encode.return_value = np.random.rand(384).astype(np.float32)
        
        # Should handle special characters without crashing
        results = edge_case_engine.search("query with @#$% special chars!")
        assert isinstance(results, list)

