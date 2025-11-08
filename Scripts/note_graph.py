#!/usr/bin/env python3
"""
Note Linking Graph Builder
Parses note links and generates graph visualizations
"""

import os
import re
import json
import sys
from pathlib import Path
from typing import Dict, List, Set, Tuple, Optional
from collections import defaultdict, Counter
import argparse
from datetime import datetime

# Add Scripts directory to path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

try:
    from logger import get_logger
except ImportError:
    def get_logger(name):
        import logging
        return logging.getLogger(name)

class NoteGraphBuilder:
    """Builds and analyzes note linking graphs"""
    
    def __init__(self, root_dir: str = "."):
        self.root_dir = Path(root_dir)
        self.logger = get_logger("NoteGraphBuilder")
        self.notes = {}  # filename -> note data
        self.links = defaultdict(set)  # source -> {targets}
        self.backlinks = defaultdict(set)  # target -> {sources}
        self.orphaned_notes = set()
        
    def scan_notes(self) -> None:
        """Scan all markdown files and extract note data"""
        self.logger.info("Scanning notes for links...")
        
        search_dirs = ["Areas", "Projects", "Resources", "Knowledge", "Templates"]
        note_count = 0
        
        for search_dir in search_dirs:
            dir_path = self.root_dir / search_dir
            if dir_path.exists():
                for md_file in dir_path.rglob("*.md"):
                    try:
                        note_data = self._parse_note(md_file)
                        if note_data:
                            self.notes[note_data['filename']] = note_data
                            note_count += 1
                    except Exception as e:
                        self.logger.warning(f"Error parsing {md_file}: {e}")
        
        self.logger.info(f"Found {note_count} notes")
    
    def _parse_note(self, file_path: Path) -> Optional[Dict]:
        """Parse a single note file and extract metadata and links"""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # Extract basic metadata
            filename = file_path.name
            relative_path = str(file_path.relative_to(self.root_dir))
            
            # Extract title (first # heading)
            title_match = re.search(r'^#\s+(.+)$', content, re.MULTILINE)
            title = title_match.group(1).strip() if title_match else filename.replace('.md', '')
            
            # Extract links [[note_name]] or [[note_name|display_name]]
            links = self._extract_links(content)
            
            # Extract tags
            tags = self._extract_tags(content)
            
            # Get file stats
            stat = file_path.stat()
            
            return {
                'filename': filename,
                'title': title,
                'path': relative_path,
                'content': content,
                'links': links,
                'tags': tags,
                'word_count': len(content.split()),
                'char_count': len(content),
                'modified': datetime.fromtimestamp(stat.st_mtime).isoformat(),
                'size': stat.st_size
            }
            
        except Exception as e:
            self.logger.error(f"Error parsing {file_path}: {e}")
            return None
    
    def _extract_links(self, content: str) -> List[Dict]:
        """Extract [[note]] links from content"""
        # Pattern for [[note]] or [[note|display]]
        link_pattern = r'\[\[([^\]]+)\]\]'
        links = []
        
        for match in re.finditer(link_pattern, content):
            link_text = match.group(1)
            
            # Split note name and display name
            if '|' in link_text:
                note_name, display_name = link_text.split('|', 1)
            else:
                note_name = link_text
                display_name = note_name
            
            links.append({
                'note_name': note_name.strip(),
                'display_name': display_name.strip(),
                'position': match.start()
            })
        
        return links
    
    def _extract_tags(self, content: str) -> List[str]:
        """Extract tags from content"""
        # Look for #tag patterns
        tag_pattern = r'#([a-zA-Z0-9_]+)'
        tags = re.findall(tag_pattern, content)
        return list(set(tags))  # Remove duplicates
    
    def build_graph(self) -> None:
        """Build the note linking graph"""
        self.logger.info("Building note linking graph...")
        
        # Clear existing data
        self.links.clear()
        self.backlinks.clear()
        
        # Build links
        for filename, note_data in self.notes.items():
            for link in note_data['links']:
                target_note = link['note_name']
                
                # Add forward link
                self.links[filename].add(target_note)
                
                # Add backlink
                self.backlinks[target_note].add(filename)
        
        # Find orphaned notes (no incoming or outgoing links)
        self.orphaned_notes = set()
        for filename in self.notes:
            has_outgoing = filename in self.links and len(self.links[filename]) > 0
            has_incoming = filename in self.backlinks and len(self.backlinks[filename]) > 0
            
            if not has_outgoing and not has_incoming:
                self.orphaned_notes.add(filename)
        
        self.logger.info(f"Graph built: {len(self.links)} notes with outgoing links, {len(self.orphaned_notes)} orphaned notes")
    
    def generate_dot(self) -> str:
        """Generate DOT format for graph visualization"""
        dot_lines = [
            "digraph NoteGraph {",
            "    rankdir=LR;",
            "    node [shape=box, style=filled, fontname=\"Arial\"];",
            "    edge [fontname=\"Arial\", fontsize=10];",
            ""
        ]
        
        # Add nodes with different colors based on type
        for filename, note_data in self.notes.items():
            # Determine node color based on directory
            path = note_data['path']
            if 'Areas/' in path:
                color = "lightblue"
            elif 'Projects/' in path:
                color = "lightgreen"
            elif 'Resources/' in path:
                color = "lightyellow"
            elif 'Knowledge/' in path:
                color = "lightcoral"
            elif 'Templates/' in path:
                color = "lightgray"
            else:
                color = "white"
            
            # Add orphaned note styling
            if filename in self.orphaned_notes:
                color = "lightpink"
                style = "filled, dashed"
            else:
                style = "filled"
            
            # Clean title for DOT
            clean_title = note_data['title'].replace('"', '\\"').replace('\n', ' ')
            if len(clean_title) > 30:
                clean_title = clean_title[:27] + "..."
            
            dot_lines.append(f'    "{filename}" [label="{clean_title}", fillcolor="{color}", style="{style}"];')
        
        dot_lines.append("")
        
        # Add edges
        for source, targets in self.links.items():
            for target in targets:
                # Only add edge if target note exists
                if target in self.notes:
                    dot_lines.append(f'    "{source}" -> "{target}";')
        
        dot_lines.append("}")
        
        return "\n".join(dot_lines)
    
    def generate_json(self) -> Dict:
        """Generate JSON format for web visualization"""
        nodes = []
        edges = []
        
        # Add nodes
        for filename, note_data in self.notes.items():
            # Determine category
            path = note_data['path']
            if 'Areas/' in path:
                category = "Area"
            elif 'Projects/' in path:
                category = "Project"
            elif 'Resources/' in path:
                category = "Resource"
            elif 'Knowledge/' in path:
                category = "Knowledge"
            elif 'Templates/' in path:
                category = "Template"
            else:
                category = "Other"
            
            nodes.append({
                'id': filename,
                'title': note_data['title'],
                'path': note_data['path'],
                'category': category,
                'tags': note_data['tags'],
                'word_count': note_data['word_count'],
                'modified': note_data['modified'],
                'is_orphaned': filename in self.orphaned_notes,
                'link_count': len(note_data['links']),
                'backlink_count': len(self.backlinks.get(filename, set()))
            })
        
        # Add edges
        for source, targets in self.links.items():
            for target in targets:
                if target in self.notes:
                    edges.append({
                        'source': source,
                        'target': target
                    })
        
        return {
            'nodes': nodes,
            'edges': edges,
            'stats': self.get_stats()
        }
    
    def get_stats(self) -> Dict:
        """Get graph statistics"""
        total_notes = len(self.notes)
        notes_with_links = len(self.links)
        total_links = sum(len(targets) for targets in self.links.values())
        orphaned_count = len(self.orphaned_notes)
        
        # Find most connected notes
        link_counts = {filename: len(links) for filename, links in self.links.items()}
        most_connected = sorted(link_counts.items(), key=lambda x: x[1], reverse=True)[:5]
        
        # Find most referenced notes
        backlink_counts = {filename: len(backlinks) for filename, backlinks in self.backlinks.items()}
        most_referenced = sorted(backlink_counts.items(), key=lambda x: x[1], reverse=True)[:5]
        
        return {
            'total_notes': total_notes,
            'notes_with_links': notes_with_links,
            'total_links': total_links,
            'orphaned_notes': orphaned_count,
            'most_connected': most_connected,
            'most_referenced': most_referenced,
            'link_density': total_links / total_notes if total_notes > 0 else 0
        }
    
    def find_orphaned_notes(self) -> List[Dict]:
        """Get detailed information about orphaned notes"""
        orphaned = []
        for filename in self.orphaned_notes:
            if filename in self.notes:
                note_data = self.notes[filename]
                orphaned.append({
                    'filename': filename,
                    'title': note_data['title'],
                    'path': note_data['path'],
                    'word_count': note_data['word_count'],
                    'modified': note_data['modified']
                })
        return sorted(orphaned, key=lambda x: x['modified'], reverse=True)
    
    def find_cycles(self) -> List[List[str]]:
        """Find cycles in the note graph"""
        # Simple cycle detection using DFS
        visited = set()
        rec_stack = set()
        cycles = []
        
        def dfs(node, path):
            if node in rec_stack:
                # Found a cycle
                cycle_start = path.index(node)
                cycles.append(path[cycle_start:] + [node])
                return
            
            if node in visited:
                return
            
            visited.add(node)
            rec_stack.add(node)
            
            for neighbor in self.links.get(node, set()):
                if neighbor in self.notes:  # Only follow existing notes
                    dfs(neighbor, path + [node])
            
            rec_stack.remove(node)
        
        for node in self.notes:
            if node not in visited:
                dfs(node, [])
        
        return cycles

def main():
    parser = argparse.ArgumentParser(description="Build note linking graph")
    parser.add_argument("--root", default=".", help="Root directory to scan")
    parser.add_argument("--format", choices=["dot", "json"], default="json", help="Output format")
    parser.add_argument("--output", help="Output file (default: stdout)")
    parser.add_argument("--orphaned", action="store_true", help="Show only orphaned notes")
    parser.add_argument("--cycles", action="store_true", help="Find cycles in the graph")
    parser.add_argument("--stats", action="store_true", help="Show graph statistics")
    
    args = parser.parse_args()
    
    # Build the graph
    builder = NoteGraphBuilder(args.root)
    builder.scan_notes()
    builder.build_graph()
    
    if args.orphaned:
        orphaned = builder.find_orphaned_notes()
        output = json.dumps(orphaned, indent=2)
    elif args.cycles:
        cycles = builder.find_cycles()
        output = json.dumps(cycles, indent=2)
    elif args.stats:
        stats = builder.get_stats()
        output = json.dumps(stats, indent=2)
    elif args.format == "dot":
        output = builder.generate_dot()
    else:  # json
        output = json.dumps(builder.generate_json(), indent=2)
    
    if args.output:
        with open(args.output, 'w') as f:
            f.write(output)
        print(f"Output written to {args.output}")
    else:
        print(output)

if __name__ == "__main__":
    main()
