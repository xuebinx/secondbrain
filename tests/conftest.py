"""
Pytest configuration and shared fixtures for Second Brain tests
"""

import os
import sys
import json
import tempfile
import shutil
from pathlib import Path
from typing import Dict, List
import pytest

# Add Scripts directory to path for imports
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'Scripts'))


@pytest.fixture
def temp_dir():
    """Create a temporary directory for test files"""
    temp_path = tempfile.mkdtemp()
    yield temp_path
    shutil.rmtree(temp_path)


@pytest.fixture
def sample_notes_dir(temp_dir):
    """Create a directory with sample markdown notes"""
    notes_dir = os.path.join(temp_dir, "notes")
    os.makedirs(notes_dir)
    
    # Sample note 1: Personal productivity
    with open(os.path.join(notes_dir, "productivity.md"), 'w') as f:
        f.write("""# Productivity Tips

## Getting Things Done
- Focus on one task at a time
- Use the Pomodoro technique
- Minimize distractions

## Morning Routine
- Wake up early
- Exercise for 30 minutes
- Review daily goals

#productivity #personal #habits
""")
    
    # Sample note 2: Machine learning
    with open(os.path.join(notes_dir, "machine_learning.md"), 'w') as f:
        f.write("""# Machine Learning Projects

## Current Projects
- Neural network for image classification
- Natural language processing with transformers
- Reinforcement learning agent

## Learning Resources
- Deep Learning course
- PyTorch documentation

#machinelearning #ai #projects
""")
    
    # Sample note 3: Health and fitness
    with open(os.path.join(notes_dir, "health.md"), 'w') as f:
        f.write("""# Health and Fitness Goals

## Exercise Plan
- [ ] Run 3 times per week
- [ ] Strength training 2 times per week
- [x] Yoga on weekends

## Nutrition
- Eat more vegetables
- Reduce sugar intake
- Stay hydrated

#health #fitness #goals
""")
    
    # Sample note 4: Meeting notes
    with open(os.path.join(notes_dir, "meeting.md"), 'w') as f:
        f.write("""# Team Meeting - Project Alpha

## Attendees
- John, Sarah, Mike

## Discussion Points
- Project timeline review
- Budget allocation
- Next sprint planning

## Action Items
- [ ] Update project roadmap
- [ ] Schedule design review
- [x] Send meeting notes

#meeting #work #project
""")
    
    # Sample note 5: Empty note
    with open(os.path.join(notes_dir, "empty.md"), 'w') as f:
        f.write("")
    
    # Sample note 6: Book notes
    with open(os.path.join(notes_dir, "atomic_habits.md"), 'w') as f:
        f.write("""# Book: Atomic Habits

## Key Insights
- Small changes compound over time
- Focus on systems, not goals
- Make good habits obvious, attractive, easy, and satisfying

## Favorite Quotes
> "You do not rise to the level of your goals. You fall to the level of your systems."

## Action Items
- [ ] Implement habit stacking
- [ ] Track habits daily

#books #habits #learning
""")
    
    yield notes_dir


@pytest.fixture
def sample_config(temp_dir):
    """Create a sample configuration file"""
    config_dir = os.path.join(temp_dir, "Config")
    os.makedirs(config_dir)
    
    config_file = os.path.join(config_dir, "config.yaml")
    with open(config_file, 'w') as f:
        f.write("""# Test Configuration
version: "1.0"
created: "2025-10-14T00:00:00Z"

default_area: "Personal"
default_template: "note"
auto_link: true
auto_tag: true

search_engine: "semantic"
max_search_results: 50
""")
    
    yield config_file


@pytest.fixture
def sample_search_index(temp_dir):
    """Create a sample search index JSON"""
    config_dir = os.path.join(temp_dir, "Config")
    os.makedirs(config_dir, exist_ok=True)
    
    index_file = os.path.join(config_dir, "search_index.json")
    index_data = {
        "indexed_at": "2025-10-14T00:00:00Z",
        "files": [
            {
                "path": "notes/productivity.md",
                "filename": "productivity.md",
                "content": "productivity tips",
                "tags": "#productivity #personal",
                "word_count": 50
            }
        ]
    }
    
    with open(index_file, 'w') as f:
        json.dump(index_data, f)
    
    yield index_file


@pytest.fixture
def mock_embeddings():
    """Create mock embeddings for testing"""
    import numpy as np
    
    embeddings = {
        "note1.md": np.random.rand(384).astype(np.float32),
        "note2.md": np.random.rand(384).astype(np.float32),
        "note3.md": np.random.rand(384).astype(np.float32),
    }
    
    return embeddings


@pytest.fixture
def mock_metadata():
    """Create mock metadata for testing"""
    metadata = {
        "note1.md": {
            "file_hash": "123456_1000",
            "title": "Test Note 1",
            "word_count": 100,
            "indexed_at": "2025-10-14T00:00:00Z"
        },
        "note2.md": {
            "file_hash": "234567_2000",
            "title": "Test Note 2",
            "word_count": 200,
            "indexed_at": "2025-10-14T00:00:00Z"
        },
        "note3.md": {
            "file_hash": "345678_3000",
            "title": "Test Note 3",
            "word_count": 150,
            "indexed_at": "2025-10-14T00:00:00Z"
        }
    }
    
    return metadata


@pytest.fixture
def sample_note_content():
    """Sample note content for analysis"""
    return """# Project Planning

## Overview
This is an exciting new project that will improve productivity and efficiency.
We are making great progress and learning valuable lessons.

## Tasks
- [ ] Complete initial design
- [x] Setup development environment
- [ ] Write documentation

## Links
- [[related_note]]
- [[another_note]]

#project #planning #work
"""


@pytest.fixture(autouse=True)
def reset_sys_path():
    """Reset sys.path after each test"""
    original_path = sys.path.copy()
    yield
    sys.path = original_path


@pytest.fixture
def mock_sentence_transformer(monkeypatch):
    """Mock the SentenceTransformer to avoid downloading models in tests"""
    import numpy as np
    
    class MockModel:
        def __init__(self, *args, **kwargs):
            self.device = 'cpu'
        
        def encode(self, text, convert_to_numpy=True):
            # Return deterministic embeddings based on text length
            if isinstance(text, str):
                # Use text length to generate reproducible embeddings
                np.random.seed(len(text))
                return np.random.rand(384).astype(np.float32)
            else:
                return [self.encode(t) for t in text]
    
    # Mock the SentenceTransformer import
    try:
        from unittest.mock import MagicMock
        mock_st = MagicMock()
        mock_st.SentenceTransformer = MockModel
        monkeypatch.setattr('sentence_transformers.SentenceTransformer', MockModel)
    except ImportError:
        pass
    
    return MockModel


@pytest.fixture
def captured_output():
    """Capture stdout and stderr for testing CLI output"""
    import io
    from contextlib import redirect_stdout, redirect_stderr
    
    stdout_capture = io.StringIO()
    stderr_capture = io.StringIO()
    
    with redirect_stdout(stdout_capture), redirect_stderr(stderr_capture):
        yield stdout_capture, stderr_capture

