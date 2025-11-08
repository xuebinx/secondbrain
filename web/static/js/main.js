// Second Brain Web Dashboard - Main JavaScript

// Utility functions
function showError(message) {
    const toast = document.createElement('div');
    toast.className = 'toast toast-error';
    toast.innerHTML = `<i class="fas fa-exclamation-circle"></i> ${message}`;
    document.body.appendChild(toast);
    
    setTimeout(() => {
        toast.classList.add('show');
    }, 100);
    
    setTimeout(() => {
        toast.classList.remove('show');
        setTimeout(() => toast.remove(), 300);
    }, 3000);
}

function showSuccess(message) {
    const toast = document.createElement('div');
    toast.className = 'toast toast-success';
    toast.innerHTML = `<i class="fas fa-check-circle"></i> ${message}`;
    document.body.appendChild(toast);
    
    setTimeout(() => {
        toast.classList.add('show');
    }, 100);
    
    setTimeout(() => {
        toast.classList.remove('show');
        setTimeout(() => toast.remove(), 300);
    }, 3000);
}

// Add toast styles dynamically
const toastStyles = `
<style>
.toast {
    position: fixed;
    top: 20px;
    right: 20px;
    padding: 1rem 1.5rem;
    border-radius: 0.5rem;
    color: white;
    font-weight: 500;
    box-shadow: 0 10px 15px -3px rgb(0 0 0 / 0.1);
    transform: translateX(400px);
    transition: transform 0.3s ease-in-out;
    z-index: 1000;
    display: flex;
    align-items: center;
    gap: 0.75rem;
}

.toast.show {
    transform: translateX(0);
}

.toast-error {
    background: #ef4444;
}

.toast-success {
    background: #10b981;
}
</style>
`;

document.head.insertAdjacentHTML('beforeend', toastStyles);

// API helper
async function apiCall(endpoint, method = 'GET', body = null) {
    const options = {
        method: method,
        headers: {
            'Content-Type': 'application/json'
        }
    };
    
    if (body) {
        options.body = JSON.stringify(body);
    }
    
    try {
        const response = await fetch(endpoint, options);
        
        if (!response.ok) {
            throw new Error(`HTTP ${response.status}: ${response.statusText}`);
        }
        
        return await response.json();
    } catch (error) {
        console.error('API call failed:', error);
        throw error;
    }
}

// Modal Functions
function openCreateNoteModal() {
    // Try to find the modal, with a small retry if not found immediately
    let modal = document.getElementById('createNoteModal');
    
    if (!modal) {
        // Wait a bit and try again (in case DOM is still loading)
        setTimeout(() => {
            modal = document.getElementById('createNoteModal');
            if (!modal) {
                console.error('Create note modal not found in DOM after retry');
                showError('Modal not found. Please refresh the page.');
                return;
            }
            showModal(modal);
        }, 100);
        return;
    }
    
    showModal(modal);
}

function showModal(modal) {
    modal.style.display = 'block';
    // Small delay to ensure modal is visible before focusing
    setTimeout(() => {
        const titleInput = document.getElementById('noteTitle');
        if (titleInput) {
            titleInput.focus();
        }
    }, 50);
}

function closeCreateNoteModal() {
    const modal = document.getElementById('createNoteModal');
    if (!modal) {
        console.error('Create note modal not found in DOM');
        return;
    }
    modal.style.display = 'none';
    const form = document.getElementById('createNoteForm');
    if (form) {
        form.reset();
    }
}

// Close modal when clicking outside
window.onclick = function(event) {
    const modal = document.getElementById('createNoteModal');
    if (modal && event.target === modal) {
        closeCreateNoteModal();
    }
}

// Handle Create Note Form Submission
document.addEventListener('DOMContentLoaded', function() {
    // Make sure modal functions are available globally after DOM loads
    window.openCreateNoteModal = openCreateNoteModal;
    window.closeCreateNoteModal = closeCreateNoteModal;
    
    // Debug: Check if modal exists
    const modal = document.getElementById('createNoteModal');
    if (modal) {
        console.log('✅ Create note modal found in DOM');
    } else {
        console.error('❌ Create note modal NOT found in DOM');
        console.log('Available elements with "modal" in ID:', 
            Array.from(document.querySelectorAll('[id*="modal"]')).map(el => el.id));
    }
    
    const form = document.getElementById('createNoteForm');
    if (form) {
        form.addEventListener('submit', async function(e) {
            e.preventDefault();
            
            const submitBtn = form.querySelector('button[type="submit"]');
            const originalText = submitBtn.innerHTML;
            submitBtn.disabled = true;
            submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Creating...';
            
            try {
                const formData = {
                    title: document.getElementById('noteTitle').value,
                    area: document.getElementById('noteArea').value,
                    template: document.getElementById('noteTemplate').value,
                    content: document.getElementById('noteContent').value
                };
                
                const response = await fetch('/api/notes/create', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify(formData)
                });
                
                const data = await response.json();
                
                if (response.ok && data.status === 'success') {
                    showSuccess('Note created successfully! 🎉');
                    closeCreateNoteModal();
                    
                    // Reload notes list if on notes page
                    if (typeof loadNotes === 'function') {
                        setTimeout(() => loadNotes(), 500);
                    }
                    // Reload stats if on dashboard
                    if (typeof loadStats === 'function') {
                        setTimeout(() => {
                            loadStats();
                            loadRecentNotes();
                        }, 500);
                    }
                } else {
                    showError(data.error || 'Failed to create note');
                }
            } catch (error) {
                console.error('Error creating note:', error);
                showError('Failed to create note: ' + error.message);
            } finally {
                submitBtn.disabled = false;
                submitBtn.innerHTML = originalText;
            }
        });
    }
});

// Keyboard shortcuts
document.addEventListener('keydown', function(e) {
    // Ctrl+K or Cmd+K for quick search
    if ((e.ctrlKey || e.metaKey) && e.key === 'k') {
        e.preventDefault();
        if (window.location.pathname !== '/search') {
            window.location.href = '/search';
        } else {
            document.getElementById('search-input')?.focus();
        }
    }
    
    // Ctrl+N or Cmd+N for new note
    if ((e.ctrlKey || e.metaKey) && e.key === 'n') {
        e.preventDefault();
        openCreateNoteModal();
    }
    
    // Escape to close modal
    if (e.key === 'Escape') {
        closeCreateNoteModal();
        // Also close note viewer if open
        if (typeof closeNoteViewer === 'function') {
            closeNoteViewer();
        }
        // Also close edit modal if open
        if (typeof closeEditModal === 'function') {
            closeEditModal();
        }
        // Also close preview modal if open
        if (typeof closePreviewModal === 'function') {
            closePreviewModal();
        }
    }
});

console.log('🧠 Second Brain Web Dashboard loaded');
console.log('💡 Press Ctrl+K (Cmd+K on Mac) for quick search');
console.log('💡 Press Ctrl+N (Cmd+N on Mac) to create new note');

// Test function to check modal availability
window.testModal = function() {
    const modal = document.getElementById('createNoteModal');
    console.log('Modal element:', modal);
    console.log('Modal display style:', modal ? modal.style.display : 'N/A');
    return modal;
};
