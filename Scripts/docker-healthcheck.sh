#!/bin/bash

# Docker Health Check Script for Second Brain
# Used by Docker HEALTHCHECK instruction

set -e

# Check if semantic search is working
if python3 Scripts/semantic_search.py --stats >/dev/null 2>&1; then
    echo "✅ Semantic search is healthy"
    exit 0
else
    echo "❌ Semantic search is not responding"
    exit 1
fi
