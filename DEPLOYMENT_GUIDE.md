# 🚀 Deployment Guide - Application Only (No Data)

This guide helps you deploy the Second Brain **application** to a different computer while keeping your data on the original machine or syncing it separately.

---

## 📋 What Gets Deployed

### ✅ Application Files (Included)
- All Python scripts (`Scripts/*.py`)
- Shell scripts (`Scripts/*.sh`)
- Web application (`web_app.py`, `web/` directory)
- Templates (`Templates/`)
- Configuration structure (`Config/`)
- Requirements (`requirements.txt`)
- Documentation (all `.md` files)
- Docker files (`Dockerfile`, `docker-compose.yml`)

### ❌ Data Files (Excluded by Default)
- Your notes (`Areas/`, `Projects/`, `Resources/`, `Knowledge/`)
- Search indexes (`Config/search_index.json`, `Config/embeddings_cache.pkl`)
- Search history (`Config/search_history.txt`)
- User preferences (`Config/Preferences/`)
- Logs (`logs/`)
- Archives (`Archive/`)

---

## 🎯 Deployment Scenarios

### Scenario 1: Fresh Install (No Data)
Deploy the application only, start with empty data directories.

### Scenario 2: Sync Data Separately
Deploy application, then sync data via cloud storage (Dropbox, iCloud, OneDrive, etc.)

### Scenario 3: Clone Everything
Deploy both application and data (if you want everything on the new computer)

---

## 🛠️ Method 1: Git Clone (Recommended)

### Prerequisites
- Git installed on new computer
- GitHub/GitLab repository with your code

### Steps

#### On New Computer:
```bash
# 1. Clone the repository
git clone <your-repo-url> "Second Brain"
cd "Second Brain"

# 2. Install Python dependencies
pip3 install -r requirements.txt

# 3. Create data directories
mkdir -p Areas Projects Resources Knowledge Archive Templates

# 4. Run setup
./Scripts/setup.sh

# 5. (Optional) Copy your preferences from old computer
# scp old-computer:/path/to/Second\ Brain/Config/Preferences/ ./Config/Preferences/

# 6. Start the web interface
./Scripts/start_web.sh
```

---

## 🛠️ Method 2: Archive & Transfer

### On Original Computer:

```bash
# Create deployment archive (excludes data directories)
tar --exclude='Areas' \
    --exclude='Projects' \
    --exclude='Resources' \
    --exclude='Knowledge' \
    --exclude='Archive' \
    --exclude='Config/embeddings_cache.pkl' \
    --exclude='Config/search_index.json' \
    --exclude='Config/search_history.txt' \
    --exclude='logs' \
    --exclude='__pycache__' \
    --exclude='.git' \
    --exclude='htmlcov' \
    --exclude='coverage.xml' \
    -czf second-brain-app.tar.gz \
    Scripts/ Templates/ Config/ web/ \
    web_app.py requirements.txt requirements.txt \
    Dockerfile docker-compose.yml *.md

# Verify archive
tar -tzf second-brain-app.tar.gz | head -20

# Transfer to new computer (choose one):
# Option A: Cloud storage
mv second-brain-app.tar.gz ~/Dropbox/

# Option B: USB drive
cp second-brain-app.tar.gz /Volumes/USB/

# Option C: Network transfer
scp second-brain-app.tar.gz new-computer:/tmp/
```

### On New Computer:

```bash
# 1. Extract archive
tar -xzf second-brain-app.tar.gz -C "Second Brain"
cd "Second Brain"

# 2. Create data directories
mkdir -p Areas/{Personal,Work,Health,Learning,Relationships,Finance,Kids}
mkdir -p Projects/{Active,Completed,Planning}
mkdir -p Resources/{Articles,Books,Courses,References,Tools}
mkdir -p Knowledge/{Insights,Notes,Research}
mkdir -p Archive Templates logs

# 3. Install dependencies
pip3 install -r requirements.txt

# 4. Make scripts executable
chmod +x Scripts/*.sh

# 5. Run setup
./Scripts/setup.sh

# 6. Start web interface
./Scripts/start_web.sh
```

---

## 🛠️ Method 3: Docker Deployment

### On Original Computer:

```bash
# Build Docker image (application only)
docker build -t second-brain:latest .

# Save image to file
docker save second-brain:latest -o second-brain-image.tar

# Transfer image to new computer
# (via cloud storage, USB, or network)
```

### On New Computer:

```bash
# 1. Load Docker image
docker load -i second-brain-image.tar

# 2. Create data directories
mkdir -p "Second Brain/Areas"
mkdir -p "Second Brain/Projects"
mkdir -p "Second Brain/Resources"
mkdir -p "Second Brain/Knowledge"

# 3. Run container
docker run -it \
  --name second-brain \
  -v "$(pwd)/Second Brain":/app \
  -p 5000:5000 \
  second-brain:latest

# 4. Build search index
docker exec second-brain python3 Scripts/semantic_search.py --build
```

---

## 📦 Creating a Deployment Package Script

I'll create a helper script to automate this process:

```bash
# Create: Scripts/create_deployment_package.sh
```

See the created script below for automated package creation.

---

## 🔄 Syncing Data Separately

### Option A: Cloud Storage (Dropbox, iCloud, OneDrive)

```bash
# On both computers, sync data directories only:
Dropbox/Second Brain Data/
├── Areas/
├── Projects/
├── Resources/
└── Knowledge/

# Symlink or copy sync'd directories
ln -s ~/Dropbox/Second\ Brain\ Data/Areas ./Areas
ln -s ~/Dropbox/Second\ Brain\ Data/Projects ./Projects
```

### Option B: Git LFS for Large Files

```bash
# Install Git LFS
git lfs install

# Track data directories
git lfs track "Areas/**"
git lfs track "Projects/**"
git lfs track "Resources/**"
git lfs track "Knowledge/**"

# Commit and push
git add .gitattributes
git commit -m "Track data with Git LFS"
git push
```

### Option C: rsync Over Network

```bash
# On new computer, sync data from old computer
rsync -avz --progress \
  old-computer:/path/to/Second\ Brain/Areas/ \
  ./Areas/

rsync -avz --progress \
  old-computer:/path/linked/to/Second\ Brain/Projects/ \
  ./Projects/
```

---

## ✅ Post-Deployment Checklist

After deploying to the new computer:

- [ ] Dependencies installed (`pip3 install -r requirements.txt`)
- [ ] Scripts are executable (`chmod +x Scripts/*.sh`)
- [ ] Data directories created (`Areas/`, `Projects/`, etc.)
- [ ] Configuration set up (`./Scripts/setup.sh`)
- [ ] Web interface starts (`./Scripts/start_web.sh`)
- [ ] Can create notes (`./Scripts/create_note.sh "Test" "Personal"`)
- [ ] Search works (`./Scripts/search.sh "test"`)
- [ ] Web dashboard accessible at `http://localhost:5000`

---

## 🔧 Troubleshooting

### "Command not found" Errors
```bash
# Make scripts executable
chmod +x Scripts/*.sh

# Check Python version
python3 --version  # Should be 3.8+
```

### Import Errors
```bash
# Install missing dependencies
pip3 install -r requirements.txt --upgrade

# Check Python path
export PYTHONPATH="${PYTHONPATH}:$(pwd)"
```

### Data Not Showing
```bash
# Rebuild search index
./Scripts/rebuild_index.sh

# Check file permissions
ls -la Areas/ Projects/
```

### Web Interface Won't Start
```bash
# Check if port 5000 is in use
lsof -i :5000

# Use different port
python3 web_app.py --port 8000
```

---

## 📝 Best Practices

1. **Keep Application Code Updated**: Use Git to track application changes
2. **Separate Data from Code**: Store data in cloud storage or separate location
3. **Regular Backups**: Backup your data regularly, not just your code
4. **Version Control**: Commit only application code, not data
5. **Document Changes**: Track configuration changes separately

---

## 🔗 Related Documentation

- [README.md](README.md) - Main documentation
- [SETUP_WIZARD_GUIDE.md](SETUP_WIZARD_GUIDE.md) - Initial setup
- [DOCKER_GUIDE.md](DOCKER_GUIDE.md) - Docker deployment
- [WEB_DASHBOARD_GUIDE.md](WEB_DASHBOARD_GUIDE.md) - Web interface guide

---

**Last Updated**: October 24, 2025  
**Version**: 1.0

