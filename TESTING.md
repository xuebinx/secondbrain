
# 🧪 Testing Guide

Complete guide to running and understanding tests for the Second Brain project.

---

## 📋 Table of Contents

- [Overview](#overview)
- [Quick Start](#quick-start)
- [Test Structure](#test-structure)
- [Running Tests](#running-tests)
- [Coverage Reports](#coverage-reports)
- [Writing Tests](#writing-tests)
- [CI/CD Integration](#cicd-integration)
- [Troubleshooting](#troubleshooting)

---

## 🎯 Overview

### Test Coverage

**Current Coverage**: 80%+ (Target)

**Test Types**:
- ✅ **Unit Tests** - Individual function/method testing
- ✅ **Integration Tests** - End-to-end workflow testing
- ✅ **Edge Cases** - Error handling and boundary conditions
- ✅ **Performance Tests** - Slow/resource-intensive operations

### Test Modules

| Module | Tests | Coverage Target |
|--------|-------|-----------------|
| `semantic_search.py` | `test_semantic_search.py` | 90%+ |
| `ai_assistant.py` | `test_ai_assistant.py` | 85%+ |
| Integration | `test_integration.py` | 80%+ |

---

## 🚀 Quick Start

### 1. Install Test Dependencies

```bash
# Install all dependencies including test tools
pip install -r requirements.txt
pip install pytest pytest-cov pytest-mock
```

### 2. Run All Tests

```bash
# Run all tests with coverage
pytest

# Quick run (unit tests only, skip slow tests)
pytest -m "unit and not slow"

# Verbose output
pytest -v
```

### 3. View Coverage Report

```bash
# Generate HTML coverage report
pytest --cov=Scripts --cov-report=html

# Open report in browser
open htmlcov/index.html  # macOS
xdg-open htmlcov/index.html  # Linux
```

---

## 📁 Test Structure

```
tests/
├── conftest.py                 # Shared fixtures and configuration
├── test_semantic_search.py     # Semantic search unit tests
├── test_ai_assistant.py        # AI assistant unit tests
├── test_integration.py         # Integration tests
└── fixtures/                   # Test data
    ├── sample_notes/          # Sample markdown files
    └── expected_outputs/      # Expected test results
```

### Test Organization

**Unit Tests** (`@pytest.mark.unit`):
- Test individual functions in isolation
- Fast execution (<1 second per test)
- Mock external dependencies
- No file I/O when possible

**Integration Tests** (`@pytest.mark.integration`):
- Test complete workflows
- May involve file system operations
- Test interactions between modules
- Slower execution (1-5 seconds per test)

**Slow Tests** (`@pytest.mark.slow`):
- Model loading/downloading
- Large dataset processing
- Performance benchmarks
- Run separately in CI/CD

---

## 🏃 Running Tests

### Basic Commands

```bash
# Run all tests
pytest

# Run specific test file
pytest tests/test_semantic_search.py

# Run specific test
pytest tests/test_semantic_search.py::TestSemanticSearchEngine::test_initialization

# Run specific test class
pytest tests/test_semantic_search.py::TestSemanticSearchEngine
```

### Using Markers

```bash
# Run only unit tests
pytest -m unit

# Run only integration tests
pytest -m integration

# Run unit tests but skip slow ones
pytest -m "unit and not slow"

# Run tests that require model download
pytest -m requires_model
```

### Output Options

```bash
# Verbose output
pytest -v

# Show print statements
pytest -s

# Stop on first failure
pytest -x

# Show local variables on failure
pytest -l

# Run last failed tests
pytest --lf

# Run tests in parallel (requires pytest-xdist)
pytest -n auto
```

### Coverage Options

```bash
# Basic coverage
pytest --cov=Scripts

# Coverage with missing lines
pytest --cov=Scripts --cov-report=term-missing

# HTML coverage report
pytest --cov=Scripts --cov-report=html

# XML coverage report (for CI/CD)
pytest --cov=Scripts --cov-report=xml

# Fail if coverage below threshold
pytest --cov=Scripts --cov-fail-under=80
```

---

## 📊 Coverage Reports

### Understanding Coverage

**Coverage Metrics**:
- **Line Coverage**: Percentage of lines executed
- **Branch Coverage**: Percentage of conditional branches tested
- **Function Coverage**: Percentage of functions called

### Viewing HTML Reports

```bash
# Generate HTML report
pytest --cov=Scripts --cov-report=html

# Open in browser
open htmlcov/index.html
```

**What to Look For**:
- 🟢 Green lines: Executed during tests
- 🔴 Red lines: Not executed (missing coverage)
- 🟡 Yellow lines: Partially executed branches

### Coverage by Module

```bash
# Coverage for specific module
pytest --cov=Scripts/semantic_search --cov-report=term-missing

# Multiple modules
pytest --cov=Scripts/semantic_search --cov=Scripts/ai_assistant
```

### Coverage Best Practices

1. **Aim for 80%+ overall coverage**
2. **Critical paths should have 100% coverage**
3. **Don't chase 100% - focus on important code**
4. **Test error paths and edge cases**
5. **Update tests when code changes**

---

## ✍️ Writing Tests

### Test Template

```python
import pytest
from unittest.mock import Mock, patch

class TestMyFeature:
    """Test suite for my feature"""
    
    @pytest.fixture
    def setup_data(self):
        """Fixture to provide test data"""
        return {"key": "value"}
    
    @pytest.mark.unit
    def test_basic_functionality(self, setup_data):
        """Test basic functionality"""
        # Arrange
        input_data = setup_data
        
        # Act
        result = my_function(input_data)
        
        # Assert
        assert result == expected_value
    
    @pytest.mark.unit
    def test_error_handling(self):
        """Test error handling"""
        with pytest.raises(ValueError):
            my_function(invalid_input)
```

### Using Fixtures

**Common Fixtures** (from `conftest.py`):

```python
def test_with_temp_dir(temp_dir):
    """Use temporary directory"""
    # temp_dir is automatically cleaned up
    file_path = os.path.join(temp_dir, "test.txt")

def test_with_sample_notes(sample_notes_dir):
    """Use pre-created sample notes"""
    # sample_notes_dir has productivity.md, health.md, etc.

def test_with_mock_model(mock_sentence_transformer):
    """Use mocked ML model"""
    # Avoids downloading real model
```

### Mocking

```python
from unittest.mock import Mock, patch, MagicMock

# Mock a function
def test_with_mock():
    with patch('module.function') as mock_func:
        mock_func.return_value = "mocked"
        result = my_function()
        assert result == "mocked"

# Mock file operations
def test_file_read():
    mock_data = "test content"
    with patch('builtins.open', mock_open(read_data=mock_data)):
        result = read_file("test.txt")
        assert result == mock_data
```

### Testing Async Code

```python
@pytest.mark.asyncio
async def test_async_function():
    """Test async function"""
    result = await async_function()
    assert result is not None
```

### Parametrized Tests

```python
@pytest.mark.parametrize("input,expected", [
    ("hello", "HELLO"),
    ("world", "WORLD"),
    ("test", "TEST"),
])
def test_uppercase(input, expected):
    """Test with multiple inputs"""
    assert input.upper() == expected
```

---

## 🔄 CI/CD Integration

### GitHub Actions

Tests run automatically on:
- ✅ Push to `main` or `develop` branches
- ✅ Pull requests
- ✅ Manual workflow dispatch

### Workflow Jobs

1. **Test** - Run tests on multiple Python versions & OS
2. **Test-Slow** - Run slow/model-downloading tests
3. **Lint** - Code quality checks (flake8, black)
4. **Security** - Security scanning (safety, bandit)
5. **Coverage Report** - Generate and upload coverage

### Viewing CI/CD Results

1. Go to **Actions** tab in GitHub
2. Click on latest workflow run
3. View test results and coverage
4. Download coverage HTML report from artifacts

### Local CI/CD Simulation

```bash
# Run the same checks as CI/CD
./scripts/run_ci_checks.sh

# Or manually:
pytest -v --cov=Scripts --cov-fail-under=80
flake8 Scripts/ tests/
black --check Scripts/ tests/
```

---

## 🐛 Troubleshooting

### Common Issues

#### "ModuleNotFoundError: No module named 'X'"

```bash
# Install missing dependencies
pip install -r requirements.txt
pip install pytest pytest-cov
```

#### "Fixture 'X' not found"

```bash
# Make sure conftest.py is in tests/ directory
ls tests/conftest.py

# Or add to PYTHONPATH
export PYTHONPATH="${PYTHONPATH}:$(pwd)"
```

#### "Tests pass locally but fail in CI"

- Check Python version differences
- Verify all dependencies in requirements.txt
- Check for OS-specific code (macOS vs Linux)
- Review CI logs for specific error messages

#### Coverage Too Low

```bash
# Find uncovered lines
pytest --cov=Scripts --cov-report=term-missing

# Focus on specific module
pytest --cov=Scripts/semantic_search --cov-report=term-missing

# Generate HTML report for detailed view
pytest --cov=Scripts --cov-report=html
open htmlcov/index.html
```

#### Slow Test Performance

```bash
# Skip slow tests
pytest -m "not slow"

# Run in parallel
pip install pytest-xdist
pytest -n auto

# Profile slow tests
pytest --durations=10
```

#### Mock Not Working

```python
# Make sure to patch where used, not where defined
# ❌ Wrong
with patch('original_module.function'):

# ✅ Correct
with patch('module_using_it.function'):
```

---

## 📈 Test Metrics

### Current Statistics

Run `pytest --cov=Scripts --cov-report=term` to see:

```
Name                          Stmts   Miss  Cover
-------------------------------------------------
Scripts/semantic_search.py      346     35    90%
Scripts/ai_assistant.py         420     63    85%
-------------------------------------------------
TOTAL                          766     98    87%
```

### Goals

- [x] Unit test coverage >80%
- [x] Integration test coverage >80%
- [x] Critical paths 100% covered
- [x] CI/CD pipeline configured
- [x] Automated coverage reports

---

## 🎯 Best Practices

### DO:
✅ Write tests before fixing bugs  
✅ Test edge cases and error conditions  
✅ Use descriptive test names  
✅ Keep tests independent  
✅ Use fixtures for common setup  
✅ Mock external dependencies  
✅ Run tests before committing  

### DON'T:
❌ Test implementation details  
❌ Write flaky/intermittent tests  
❌ Share state between tests  
❌ Skip error path testing  
❌ Ignore failing tests  
❌ Test external APIs without mocks  

---

## 📚 Additional Resources

### Documentation
- [pytest documentation](https://docs.pytest.org/)
- [pytest-cov documentation](https://pytest-cov.readthedocs.io/)
- [unittest.mock guide](https://docs.python.org/3/library/unittest.mock.html)

### Commands Cheat Sheet

```bash
# Quick test run
pytest -m "unit and not slow"

# Full test with coverage
pytest --cov=Scripts --cov-report=html

# Test specific module
pytest tests/test_semantic_search.py -v

# Debug test
pytest tests/test_X.py::test_Y -v -s

# Update snapshots (if using pytest-snapshot)
pytest --snapshot-update
```

---

## 🆘 Getting Help

If tests fail or you need help:

1. **Check error message** - Read the full traceback
2. **Review test code** - Understand what's being tested
3. **Check coverage** - See what's not covered
4. **Run in verbose** - `pytest -v -s`
5. **Check CI logs** - Compare local vs CI results

---

**Happy Testing! 🧪✨**

Last Updated: October 14, 2025

