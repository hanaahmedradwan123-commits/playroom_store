// Progressive enhancement: the original select remains the source of form values,
// validation, server-rendered selections and change events for every portal.
(() => {
    if (typeof HTMLDialogElement === 'undefined' || !HTMLDialogElement.prototype.showModal) return;
    const controls = [...document.querySelectorAll('select')];
    if (!controls.length) return;
    const dialog = document.createElement('dialog');
    dialog.className = 'playroom-picker';
    dialog.id = 'playroom-picker';
    dialog.setAttribute('aria-labelledby', 'playroom-picker-title');
    dialog.innerHTML = '<div class="picker-head"><div><h2 id="playroom-picker-title"></h2><p class="picker-caption"></p></div><button type="button" class="picker-close" aria-label="Close options">×</button></div><div class="picker-search-wrap" hidden><input type="search" class="picker-search" aria-label="Search options" placeholder="Search options…"></div><div class="picker-options"></div><p class="picker-empty" role="status" hidden>No matching options.</p><div class="picker-footer" hidden><button type="button" class="picker-done">Done</button></div>';
    document.body.append(dialog);
    const title = dialog.querySelector('h2'), caption = dialog.querySelector('.picker-caption');
    const searchWrap = dialog.querySelector('.picker-search-wrap'), search = dialog.querySelector('.picker-search');
    const list = dialog.querySelector('.picker-options'), empty = dialog.querySelector('.picker-empty');
    const footer = dialog.querySelector('.picker-footer'), closeButton = dialog.querySelector('.picker-close');
    let active = null;
    function position() {
        if (!active || !dialog.open) return;
        const rect = active.button.getBoundingClientRect();
        const width = Math.min(Math.max(rect.width, 280), 420, innerWidth - 24);
        const left = Math.max(12, Math.min(rect.left, innerWidth - width - 12));
        const below = innerHeight - rect.bottom - 12, above = rect.top - 12;
        const desired = Math.min(440, dialog.querySelector('.picker-head').offsetHeight + searchWrap.offsetHeight + list.scrollHeight + footer.offsetHeight + empty.offsetHeight + 4);
        const useBelow = below >= desired + 6 || below >= above;
        const space = (useBelow ? below : above) - 6;
        const centered = space < Math.min(desired, 260);
        const maxHeight = Math.max(100, Math.min(440, centered ? innerHeight - 24 : space));
        dialog.classList.toggle('picker-centered', centered);
        dialog.style.setProperty('--picker-width', width + 'px');
        dialog.style.setProperty('--picker-left', left + 'px');
        dialog.style.setProperty('--picker-top', (useBelow ? Math.max(12, rect.bottom + 6) : Math.max(12, rect.top - Math.min(desired, maxHeight) - 6)) + 'px');
        dialog.style.setProperty('--picker-height', maxHeight + 'px');
    }
    function close() { if (dialog.open) dialog.close(); }
    dialog.addEventListener('close', () => {
        if (!active || dialog.open) return;
        const control = active; active = null;
        control.button.setAttribute('aria-expanded', 'false');
        control.button.focus({preventScroll:true});
    });
    closeButton.addEventListener('click', close);
    footer.querySelector('button').addEventListener('click', close);
    dialog.addEventListener('click', event => {
        if (event.target !== dialog) return;
        const r = dialog.getBoundingClientRect();
        if (event.clientX < r.left || event.clientX > r.right || event.clientY < r.top || event.clientY > r.bottom) close();
    });
    window.addEventListener('resize', position);
    function filter() {
        const query = search.value.trim().toLocaleLowerCase();
        let count = 0;
        for (const row of list.children) {
            row.hidden = !row.textContent.toLocaleLowerCase().includes(query);
            if (!row.hidden) count++;
        }
        empty.hidden = count !== 0;
    }
    search.addEventListener('input', filter);
    function focusOptions(direction, current) {
        const items = [...list.querySelectorAll('button:not(:disabled), input:not(:disabled)')].filter(el => !el.closest('.picker-option').hidden);
        if (!items.length) return;
        const index = items.indexOf(current);
        const next = direction === 'Home' ? 0 : direction === 'End' ? items.length - 1 : index < 0 ? (direction === 'ArrowDown' ? 0 : items.length - 1) : (index + (direction === 'ArrowDown' ? 1 : -1) + items.length) % items.length;
        items[next].focus();
    }
    dialog.addEventListener('keydown', event => {
        if (!['ArrowDown','ArrowUp','Home','End'].includes(event.key)) return;
        if (event.target === search && ['Home','End'].includes(event.key)) return;
        event.preventDefault(); focusOptions(event.key, event.target);
    });
    function open(control, keyboard = false) {
        if (dialog.open || control.select.matches(':disabled')) return;
        active = control;
        const {select, button, name} = control;
        title.textContent = name;
        caption.textContent = select.multiple ? 'Choose one or more options.' : 'Choose an option.';
        footer.hidden = !select.multiple;
        searchWrap.hidden = select.options.length < 8;
        search.value = '';
        list.replaceChildren();
        for (const option of select.options) {
            const disabled = option.disabled || Boolean(option.closest('optgroup')?.disabled);
            const row = document.createElement(select.multiple ? 'label' : 'button');
            row.className = 'picker-option';
            const text = document.createElement('span'); text.textContent = option.label;
            if (select.multiple) {
                const check = document.createElement('input');
                check.type = 'checkbox'; check.checked = option.selected; check.disabled = disabled;
                row.append(check, text);
                check.addEventListener('change', () => {
                    option.selected = check.checked; control.commit();
                });
            } else {
                row.type = 'button'; row.disabled = disabled;
                row.setAttribute('aria-pressed', String(option.selected));
                const mark = document.createElement('span'); mark.className = 'picker-mark'; mark.setAttribute('aria-hidden', 'true'); mark.textContent = option.selected ? '✓' : '';
                row.append(text, mark);
                row.addEventListener('click', () => {
                    const changed = select.selectedIndex !== option.index;
                    select.selectedIndex = option.index;
                    close();
                    if (changed) control.commit(); else control.sync();
                });
            }
            list.append(row);
        }
        filter(); button.setAttribute('aria-expanded', 'true');
        dialog.classList.remove('picker-centered');
        dialog.showModal(); position();
        const selected = list.querySelector('[aria-pressed="true"]:not(:disabled), input:checked:not(:disabled)');
        if (keyboard && selected) selected.focus();
        else if (keyboard) focusOptions('Home', null);
        else closeButton.focus({preventScroll:true});
        if (selected) selected.scrollIntoView({block:'nearest'});
    }
    controls.forEach((select, index) => {
        const label = select.labels?.[0];
        const name = select.getAttribute('aria-label') || (label && [...label.childNodes].filter(n => n.nodeType === Node.TEXT_NODE).map(n => n.textContent.trim()).filter(Boolean).join(' ')) || select.name.replaceAll('_',' ') || 'Options';
        const wrapper = document.createElement('span'); wrapper.className = 'playroom-select-wrap';
        const button = document.createElement('button'); button.className = 'playroom-select-trigger'; button.type = 'button';
        button.setAttribute('aria-haspopup','dialog'); button.setAttribute('aria-controls', dialog.id); button.setAttribute('aria-expanded','false');
        const value = document.createElement('span'); value.className = 'picker-value';
        const arrow = document.createElement('span'); arrow.className = 'picker-chevron'; arrow.setAttribute('aria-hidden','true');
        button.append(value,arrow);
        const error = document.createElement('small'); error.className = 'picker-validation'; error.id = 'picker-validation-' + index; error.hidden = true; error.setAttribute('role','alert');
        wrapper.append(button,error);
        select.after(wrapper);
        const help = document.getElementById(select.id + '-help');
        if (select.multiple && help) help.textContent = 'Choose all that apply.';
        const describedBy = [select.getAttribute('aria-describedby'),error.id].filter(Boolean).join(' ');
        button.setAttribute('aria-describedby',describedBy);
        const control = {select, button, name,
            sync() {
                const chosen = [...select.selectedOptions];
                const display = select.multiple ? (chosen.length > 1 ? chosen.length + ' selected' : chosen[0]?.label || 'Select options') : (chosen[0]?.label || 'Select an option');
                value.textContent = display;
                button.setAttribute('aria-label', name + ': ' + display + (select.required ? ', required' : ''));
                button.classList.toggle('picker-placeholder', !chosen.length || (!select.multiple && !select.value));
                button.disabled = select.matches(':disabled');
                if (select.validity.valid) {error.hidden=true; button.removeAttribute('aria-invalid');}
                if (select.getAttribute('aria-invalid') === 'true') button.setAttribute('aria-invalid','true');
            },
            commit() {
                control.sync();
                select.dispatchEvent(new Event('input',{bubbles:true}));
                select.dispatchEvent(new Event('change',{bubbles:true}));
            }
        };
        select.hidden = true;
        control.sync();
        button.addEventListener('click', event => {event.preventDefault(); open(control, event.detail === 0);});
        button.addEventListener('keydown', event => {
            if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {event.preventDefault(); open(control,true);}
        });
        select.addEventListener('change', control.sync);
        select.addEventListener('invalid', event => {
            event.preventDefault();
            error.textContent = select.validationMessage || 'Choose an option.';
            error.hidden = false; button.setAttribute('aria-invalid','true');
            if (select.form?.querySelector(':invalid') === select) button.focus();
        });
        select.form?.addEventListener('reset', () => queueMicrotask(control.sync));
        // Clicking a label still focuses the enhanced control.
        label?.addEventListener('click', event => {
            if (event.target === label) {event.preventDefault(); button.focus();}
        });
    });
})();
