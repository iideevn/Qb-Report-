const root = document.getElementById('report-root');
const form = document.getElementById('report-form');
const cancelBtn = document.getElementById('cancel-btn');
const titleInput = document.getElementById('report-title');
const descriptionInput = document.getElementById('report-description');
const titleCounter = document.getElementById('title-counter');
const titleLimitText = document.getElementById('title-limit-text');
const titleStatusRow = document.querySelector('.title-status-row');

const TITLE_SOFT_LIMIT = 30;

function resourceName() {
    return typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'qb-report-nui';
}

function postNui(eventName, data = {}) {
    return fetch(`https://${resourceName()}/${eventName}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data)
    });
}

function updateTitleState() {
    const currentLength = titleInput.value.length;
    const isMaxed = currentLength >= TITLE_SOFT_LIMIT;

    if (titleCounter) {
        titleCounter.textContent = `${currentLength} / ${TITLE_SOFT_LIMIT}`;
    }

    if (titleStatusRow) {
        titleStatusRow.classList.toggle('over-limit', isMaxed);
    }

    titleInput.classList.toggle('title-over-limit', isMaxed);
}

function openMenu() {
    root.classList.remove('hidden');
    titleInput.value = '';
    descriptionInput.value = '';
    updateTitleState();
    setTimeout(() => titleInput.focus(), 50);
}

function closeMenu() {
    root.classList.add('hidden');
}

window.addEventListener('message', (event) => {
    const data = event.data || {};
    if (data.action === 'open') openMenu();
    if (data.action === 'close') closeMenu();
});

cancelBtn.addEventListener('click', () => {
    postNui('close');
    closeMenu();
});

form.addEventListener('submit', (event) => {
    event.preventDefault();

    const title = titleInput.value.trim();
    const description = descriptionInput.value.trim();

    if (!title || !description) return;
    postNui('submitReport', { title, description });
    closeMenu();
});

document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') {
        postNui('close');
        closeMenu();
    }
});

if (titleInput) {
    titleInput.addEventListener('input', updateTitleState);
    updateTitleState();
}
