"""
Unit tests for ai_assistant.py module
"""

import os
import sys
import json
import tempfile
from unittest.mock import Mock, MagicMock, patch
import pytest

# Import the module to test
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'Scripts'))

from ai_assistant import SecondBrainAI


class TestSecondBrainAI:
    """Test suite for SecondBrainAI class"""
    
    @pytest.fixture
    def ai_assistant(self, temp_dir):
        """Create AI assistant instance"""
        with patch('ai_assistant.CONFIG_FILE', os.path.join(temp_dir, 'config.yaml')):
            with patch('ai_assistant.SEARCH_INDEX_FILE', os.path.join(temp_dir, 'index.json')):
                with patch('ai_assistant.AI_CACHE_FILE', os.path.join(temp_dir, 'cache.json')):
                    ai = SecondBrainAI()
                    return ai
    
    @pytest.mark.unit
    def test_initialization(self, ai_assistant):
        """Test AI assistant initializes correctly"""
        assert ai_assistant.config is not None
        assert ai_assistant.search_index is not None
        assert ai_assistant.ai_cache is not None
    
    @pytest.mark.unit
    def test_analyze_note_content(self, ai_assistant, sample_note_content):
        """Test content analysis"""
        analysis = ai_assistant.analyze_note_content(sample_note_content)
        
        assert 'word_count' in analysis
        assert 'tags' in analysis
        assert 'links' in analysis
        assert 'tasks' in analysis
        assert 'completed_tasks' in analysis
        assert 'key_topics' in analysis
        assert 'sentiment' in analysis
        assert 'readability' in analysis
        
        # Verify specific values
        assert analysis['word_count'] > 0
        assert len(analysis['tags']) > 0
        assert '#project' in analysis['tags'] or 'project' in analysis['tags']
    
    @pytest.mark.unit
    def test_extract_key_topics(self, ai_assistant):
        """Test key topic extraction"""
        content = """
        Machine learning and artificial intelligence are transforming the world.
        Neural networks and deep learning are powerful techniques.
        Data science and machine learning go hand in hand.
        """
        
        topics = ai_assistant.extract_key_topics(content)
        
        assert isinstance(topics, list)
        assert len(topics) <= 5  # Should return top 5
        
        # Should filter out common stop words
        assert 'the' not in topics
        assert 'and' not in topics
    
    @pytest.mark.unit
    def test_analyze_sentiment_positive(self, ai_assistant):
        """Test sentiment analysis - positive"""
        positive_content = """
        I am so happy and excited about this project!
        Everything is going great and we achieved amazing results.
        The team is wonderful and I love working with them.
        """
        
        sentiment = ai_assistant.analyze_sentiment(positive_content)
        assert sentiment == "positive"
    
    @pytest.mark.unit
    def test_analyze_sentiment_negative(self, ai_assistant):
        """Test sentiment analysis - negative"""
        negative_content = """
        This is terrible and awful. Everything failed.
        I hate this difficult problem and feel frustrated.
        The situation is bad and getting worse.
        """
        
        sentiment = ai_assistant.analyze_sentiment(negative_content)
        assert sentiment == "negative"
    
    @pytest.mark.unit
    def test_analyze_sentiment_neutral(self, ai_assistant):
        """Test sentiment analysis - neutral"""
        neutral_content = """
        The meeting is scheduled for tomorrow.
        Please review the document.
        The project timeline has been updated.
        """
        
        sentiment = ai_assistant.analyze_sentiment(neutral_content)
        assert sentiment == "neutral"
    
    @pytest.mark.unit
    def test_calculate_readability(self, ai_assistant):
        """Test readability metrics"""
        content = "This is a simple sentence. It is easy to read. Very clear."
        
        readability = ai_assistant.calculate_readability(content)
        
        assert 'flesch_reading_ease' in readability
        assert 'grade_level' in readability
        assert 'sentences' in readability
        assert 'words' in readability
        assert 'syllables' in readability
        
        # Flesch score should be 0-100
        assert 0 <= readability['flesch_reading_ease'] <= 100
    
    @pytest.mark.unit
    def test_count_syllables(self, ai_assistant):
        """Test syllable counting"""
        # Simple words
        assert ai_assistant.count_syllables("cat") >= 1
        assert ai_assistant.count_syllables("running") >= 2
        assert ai_assistant.count_syllables("education") >= 3
        
        # Edge cases
        assert ai_assistant.count_syllables("") == 1  # Minimum 1
        assert ai_assistant.count_syllables("a") == 1
    
    @pytest.mark.unit
    def test_generate_insights(self, ai_assistant):
        """Test insight generation"""
        content = """# Project Planning

## Tasks
- [ ] Task 1
- [ ] Task 2
- [x] Completed task

This is great progress and exciting work!

#project #planning #work
"""
        
        insights = ai_assistant.generate_insights(content)
        
        assert isinstance(insights, list)
        assert len(insights) > 0
        
        # Should mention tasks
        task_insights = [i for i in insights if 'task' in i.lower()]
        assert len(task_insights) > 0
    
    @pytest.mark.unit
    def test_suggest_improvements(self, ai_assistant):
        """Test improvement suggestions"""
        # Minimal note without tags or links
        minimal_content = "This is a short note."
        
        suggestions = ai_assistant.suggest_improvements(minimal_content)
        
        assert isinstance(suggestions, list)
        assert len(suggestions) > 0
        
        # Should suggest adding tags
        tag_suggestions = [s for s in suggestions if 'tag' in s.lower()]
        assert len(tag_suggestions) > 0
    
    @pytest.mark.unit
    def test_find_related_notes(self, ai_assistant):
        """Test finding related notes"""
        # Setup mock search index
        ai_assistant.search_index = {
            "files": [
                {
                    "path": "note1.md",
                    "filename": "note1.md",
                    "content": "machine learning and AI",
                    "tags": "#ai #ml",
                    "word_count": 50
                },
                {
                    "path": "note2.md",
                    "filename": "note2.md",
                    "content": "cooking recipes",
                    "tags": "#cooking",
                    "word_count": 100
                }
            ]
        }
        
        # Search for AI-related content
        content = "I'm working on neural networks and deep learning"
        related = ai_assistant.find_related_notes(content, limit=5)
        
        assert isinstance(related, list)
        
        # Should find the ML note
        if len(related) > 0:
            assert any('note1.md' in r['path'] for r in related)
    
    @pytest.mark.unit
    def test_generate_summary(self, ai_assistant):
        """Test summary generation"""
        content = """
        This is the first sentence. This is the second sentence.
        This is the third sentence. This is a longer sentence that might exceed the limit.
        """
        
        summary = ai_assistant.generate_summary(content, max_length=100)
        
        assert isinstance(summary, str)
        assert len(summary) <= 120  # Some buffer for sentence completion
        assert len(summary) > 0
    
    @pytest.mark.unit
    def test_process_note(self, ai_assistant, temp_dir):
        """Test full note processing"""
        # Create a test note file
        note_file = os.path.join(temp_dir, "test_note.md")
        with open(note_file, 'w') as f:
            f.write("""# Test Note

This is a test note with good content and exciting ideas!

## Tasks
- [ ] Task 1
- [x] Done task

#test #sample
""")
        
        result = ai_assistant.process_note(note_file)
        
        assert 'file_path' in result
        assert 'analysis' in result
        assert 'insights' in result
        assert 'suggestions' in result
        assert 'summary' in result
        assert 'processed_at' in result
        
        # Should have positive sentiment
        assert result['analysis']['sentiment'] == 'positive'
    
    @pytest.mark.unit
    def test_process_nonexistent_note(self, ai_assistant):
        """Test processing non-existent file"""
        result = ai_assistant.process_note("/nonexistent/file.md")
        
        assert 'error' in result
    
    @pytest.mark.unit
    def test_tags_extraction(self, ai_assistant):
        """Test tag extraction from content"""
        content = """
        This note has #productivity and #health tags.
        Also #learning and #work.
        """
        
        analysis = ai_assistant.analyze_note_content(content)
        tags = analysis['tags']
        
        assert 'productivity' in tags
        assert 'health' in tags
        assert 'learning' in tags
        assert 'work' in tags
    
    @pytest.mark.unit
    def test_links_extraction(self, ai_assistant):
        """Test wiki-style link extraction"""
        content = """
        See [[related note]] and [[another note]].
        Also check [[third note]].
        """
        
        analysis = ai_assistant.analyze_note_content(content)
        links = analysis['links']
        
        assert 'related note' in links
        assert 'another note' in links
        assert 'third note' in links
    
    @pytest.mark.unit
    def test_tasks_extraction(self, ai_assistant):
        """Test task extraction"""
        content = """
        - [ ] Incomplete task 1
        - [x] Completed task 1
        - [ ] Incomplete task 2
        - [x] Completed task 2
        - Regular list item
        """
        
        analysis = ai_assistant.analyze_note_content(content)
        
        assert len(analysis['tasks']) == 2
        assert len(analysis['completed_tasks']) == 2
    
    @pytest.mark.unit
    def test_cache_operations(self, ai_assistant, temp_dir):
        """Test AI cache save/load"""
        ai_assistant.ai_cache = {
            "test_key": "test_value",
            "another_key": {"nested": "data"}
        }
        
        cache_file = os.path.join(temp_dir, 'ai_cache.json')
        
        with patch('ai_assistant.AI_CACHE_FILE', cache_file):
            ai_assistant.save_ai_cache()
        
        # Verify file was created
        assert os.path.exists(cache_file)
        
        # Load and verify
        with open(cache_file, 'r') as f:
            loaded = json.load(f)
        
        assert loaded == ai_assistant.ai_cache


class TestEdgeCases:
    """Test edge cases and error handling"""
    
    @pytest.mark.unit
    def test_empty_content_analysis(self):
        """Test analysis of empty content"""
        ai = SecondBrainAI()
        
        analysis = ai.analyze_note_content("")
        
        assert analysis['word_count'] == 0
        assert len(analysis['tags']) == 0
        assert len(analysis['links']) == 0
    
    @pytest.mark.unit
    def test_very_long_content(self):
        """Test analysis of very long content"""
        ai = SecondBrainAI()
        
        # Create long content
        long_content = " ".join(["word"] * 10000)
        
        analysis = ai.analyze_note_content(long_content)
        
        assert analysis['word_count'] == 10000
    
    @pytest.mark.unit
    def test_special_characters_in_tags(self):
        """Test tags with special characters"""
        ai = SecondBrainAI()
        
        content = "#tag-with-dash #tag_with_underscore #tag123"
        
        analysis = ai.analyze_note_content(content)
        
        # Should handle various tag formats
        assert len(analysis['tags']) > 0
    
    @pytest.mark.unit
    def test_readability_edge_cases(self):
        """Test readability with edge cases"""
        ai = SecondBrainAI()
        
        # No sentences
        result1 = ai.calculate_readability("")
        assert result1['flesch_reading_ease'] == 0
        
        # Very simple
        result2 = ai.calculate_readability("Cat. Dog. Run.")
        assert result2['flesch_reading_ease'] > 0
    
    @pytest.mark.unit
    def test_summary_empty_content(self):
        """Test summary generation with empty content"""
        ai = SecondBrainAI()
        
        summary = ai.generate_summary("")
        
        # Empty content returns either empty string or minimal summary
        assert summary in ["No content to summarize", "Content is too short to summarize", "."]
    
    @pytest.mark.unit
    def test_find_related_notes_empty_index(self):
        """Test finding related notes with empty index"""
        ai = SecondBrainAI()
        ai.search_index = {"files": []}
        
        related = ai.find_related_notes("test content")
        
        assert related == []

