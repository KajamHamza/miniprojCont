const API_URL = '/api'; // Nginx will proxy this to backend

async function fetchNotes() {
    const response = await fetch(`${API_URL}/notes`);
    const notes = await response.json();
    const list = document.getElementById('notes-list');
    list.innerHTML = '';
    notes.forEach(note => {
        const div = document.createElement('div');
        div.className = 'note';
        div.innerHTML = `
            <p>${note.content}</p>
            <button class="delete-btn" onclick="deleteNote(${note.id})">Delete</button>
        `;
        list.appendChild(div);
    });
}

async function addNote() {
    const content = document.getElementById('note-content').value;
    if (!content) return;
    await fetch(`${API_URL}/add`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ content })
    });
    document.getElementById('note-content').value = '';
    fetchNotes();
}

async function deleteNote(id) {
    await fetch(`${API_URL}/delete/${id}`, { method: 'DELETE' });
    fetchNotes();
}

fetchNotes();
