# 🧠 Semantic Search Guide

## Overview

Your Second Brain now includes **semantic search** - an AI-powered search that understands the *meaning* of your queries, not just exact word matches.

### What is Semantic Search?

- **Traditional Search**: Finds exact word matches ("machine learning" only finds notes with those exact words)
- **Semantic Search**: Understands meaning ("AI projects" will find notes about "neural networks", "deep learning", "GPT", etc.)

### Key Features

- ✅ **100% Local** - Runs on your machine, no API costs
- ✅ **Intelligent** - Understands context and meaning
- ✅ **Fast** - Cached embeddings for quick searches
- ✅ **Private** - Your data never leaves your computer
- ✅ **Similarity Scores** - See how well results match (0-100%)

---

## 🚀 Quick Start

### 1. Install Dependencies

```bash
# Install Python dependencies
pip install -r requirements.txt
```

This will install `sentence-transformers` which powers the semantic search.

### 2. Build the Embeddings Index

Before you can search, you need to create embeddings for your notes:

```bash
# Build the index (first time)
./Scripts/rebuild_index.sh
```

This process:
- Scans all your markdown notes
- Generates AI embeddings (numerical representations)
- Caches them for future use
- Takes ~1-2 minutes for 100 notes on first run

### 3. Search!

```bash
# Semantic search
./Scripts/search.sh -s "productivity tips"

# Or use Python directly for more options
./Scripts/semantic_search.py --search "machine learning projects"
```

---

## 📖 Usage Examples

### Basic Semantic Search

```bash
# Search for content about productivity
./Scripts/search.sh -s "productivity"

# Search for project-related notes
./Scripts/search.sh -s "project planning strategies"

# Find notes about learning
./Scripts/search.sh -s "how to learn faster"
```

### Advanced Options (Python Direct)

```bash
# Limit to top 5 results
./Scripts/semantic_search.py -s "health habits" -k 5

# Set minimum similarity threshold (0.0-1.0)
./Scripts/semantic_search.py -s "finance" --min-score 0.3

# Show content preview
./Scripts/semantic_search.py -s "meeting notes" --preview

# Force rebuild all embeddings
./Scripts/semantic_search.py --build --force

# Show statistics
./Scripts/semantic_search.py --stats
```

### Managing the Index

```bash
# Rebuild both JSON and semantic indexes
./Scripts/rebuild_index.sh

# Rebuild only semantic embeddings
./Scripts/rebuild_index.sh -s

# Force complete rebuild (ignore cache)
./Scripts/rebuild_index.sh -f

# Show index statistics
./Scripts/rebuild_index.sh --stats
```

---

## 🔍 How It Works

### The Technology

Semantic search uses a **sentence transformer model** called `all-MiniLM-L6-v2`:

- **Model Size**: ~80MB (downloads on first use)
- **Speed**: Very fast, optimized for semantic search
- **Accuracy**: State-of-the-art for similarity matching
- **Language**: Primarily English, some multilingual support

### The Process

1. **Embedding Generation**
   - Each note is converted to a 384-dimensional vector
   - Vectors capture semantic meaning
   - Similar content = similar vectors

2. **Search**
   - Your query is converted to a vector
   - Cosine similarity calculated with all note vectors
   - Results ranked by similarity score

3. **Caching**
   - Embeddings cached in `Config/embeddings_cache.pkl`
   - Only new/modified notes are re-processed
   - Lightning-fast subsequent searches

---

## 💡 Tips & Best Practices

### When to Use Semantic vs Regular Search

**Use Semantic Search When:**
- Looking for concepts, not exact phrases
- Exploring related topics
- Finding notes you remember conceptually but not exact words
- Discovering unexpected connections

**Use Regular Search When:**
- Looking for exact phrases or code snippets
- Searching for specific tags
- Finding a note by exact title

### Keeping Embeddings Fresh

```bash
# Run weekly to keep index updated
./Scripts/rebuild_index.sh

# Or add to cron for automatic updates
# Every Sunday at 2 AM:
# 0 2 * * 0 cd /path/to/second-brain && ./Scripts/rebuild_index.sh
```

### Optimizing Search Quality

1. **Write descriptive notes** - More content = better embeddings
2. **Use natural language queries** - "how to be more productive" works better than "productivity"
3. **Rebuild after adding many notes** - Keep embeddings fresh
4. **Check similarity scores** - Scores above 50% are usually relevant

---

## 🎯 Performance

### Speed

- **First build**: ~1-2 minutes for 100 notes
- **Incremental updates**: Only processes new/changed notes
- **Search time**: < 1 second for 1000 notes

### Resource Usage

- **Memory**: ~200MB for model + embeddings
- **Disk**: ~1MB per 100 notes (cached embeddings)
- **CPU/GPU**: Uses GPU if available, falls back to CPU

---

## 🔧 Troubleshooting

### System Compatibility

First, check if your system is compatible:
```bash
./Scripts/check_compatibility.sh
```

### "sentence-transformers not installed"

```bash
pip install sentence-transformers
```

### Platform-Specific Issues

#### macOS
- **Homebrew not found**: Add to PATH: `echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zshrc`
- **Permission denied**: Use `chmod +x Scripts/*.sh`

#### Linux
- **Package manager issues**: Use auto-detection: `./Scripts/detect_package_manager.sh`
- **Python not found**: Install with your package manager: `sudo apt install python3 python3-pip`

#### Windows (WSL2)
- **Path issues**: Use forward slashes in paths
- **Line endings**: Configure Git: `git config --global core.autocrlf input`

### "Model download failed"

The first time you run semantic search, it downloads the model (~80MB). Ensure you have:
- Internet connection
- ~200MB free disk space
- Stable connection (if download interrupted, delete `~/.cache/torch/sentence_transformers/` and retry)

### "Out of memory"

```bash
# Force CPU usage (uses less memory)
./Scripts/semantic_search.py --search "query" --cpu
```

### Slow performance

```bash
# Rebuild cache if corrupted
./Scripts/rebuild_index.sh -f

# Use a smaller model (edit semantic_search.py)
# Change MODEL_NAME to "paraphrase-MiniLM-L3-v2" (faster, slightly less accurate)
```

### Results seem irrelevant

- Check similarity scores (aim for >30%)
- Try more specific queries
- Rebuild embeddings: `./Scripts/rebuild_index.sh -f`
- Ensure notes have sufficient content

---

## 🚀 Advanced Usage

### Custom Model

Edit `Scripts/semantic_search.py` and change `MODEL_NAME`:

```python
# Faster, less accurate
MODEL_NAME = "paraphrase-MiniLM-L3-v2"

# Slower, more accurate
MODEL_NAME = "all-mpnet-base-v2"

# Multilingual
MODEL_NAME = "paraphrase-multilingual-MiniLM-L12-v2"
```

### Integration with Other Tools

```python
# Use in your own Python scripts
from Scripts.semantic_search import SemanticSearchEngine

engine = SemanticSearchEngine()
engine.build_embeddings()
results = engine.search("your query", top_k=5)
```

### Batch Processing

```bash
# Search for multiple queries
for query in "productivity" "health" "learning"; do
    echo "=== Searching: $query ==="
    ./Scripts/semantic_search.py -s "$query" -k 3
    echo ""
done
```

---

## 📊 Comparison: Semantic vs Regular Search

| Feature | Regular Search | Semantic Search |
|---------|---------------|-----------------|
| Speed | ⚡⚡⚡ Instant | ⚡⚡ Very Fast |
| Setup | ✅ None | 📦 One-time build |
| Exact matches | ✅ Perfect | ⚠️ May miss exact |
| Conceptual | ❌ Poor | ✅ Excellent |
| Synonyms | ❌ No | ✅ Yes |
| Context | ❌ No | ✅ Yes |
| Typo tolerance | ❌ No | ✅ Some |

---

## 🎓 Next Steps

1. **Build your first index**: `./Scripts/rebuild_index.sh`
2. **Try some searches**: `./Scripts/search.sh -s "your topic"`
3. **Compare with regular search**: `./Scripts/search.sh "your topic"` (no -s flag)
4. **Schedule weekly rebuilds**: Add to cron or run manually
5. **Experiment with queries**: Try different phrasings to see what works best

---

## 📝 Example Queries to Try

```bash
# Conceptual searches
./Scripts/search.sh -s "ways to improve focus"
./Scripts/search.sh -s "dealing with stress"
./Scripts/search.sh -s "learning new skills"

# Project discovery
./Scripts/search.sh -s "projects about automation"
./Scripts/search.sh -s "web development work"

# Knowledge exploration
./Scripts/search.sh -s "interesting insights about productivity"
./Scripts/search.sh -s "books about personal growth"
```

---

## ❓ FAQ

**Q: Does this send my data anywhere?**  
A: No! Everything runs locally on your machine.

**Q: How often should I rebuild?**  
A: Weekly, or after adding many new notes.

**Q: Can I use this offline?**  
A: Yes, after the initial model download (~80MB).

**Q: Does it work on Linux/Windows?**  
A: Yes! Python and the model are cross-platform.

**Q: Can I customize the model?**  
A: Yes, edit `MODEL_NAME` in `semantic_search.py`.

---

**Happy searching! 🎉**

For more information, see the [main README](README.md).

