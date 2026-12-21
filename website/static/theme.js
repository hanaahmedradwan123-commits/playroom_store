(() => {
    const preferenceKey = 'playroom-theme';
    const root = document.documentElement;

    try {
        if (localStorage.getItem(preferenceKey) === 'dark') root.dataset.theme = 'dark';
    } catch {
        // The toggle still works for this page if storage is unavailable.
    }

    document.addEventListener('DOMContentLoaded', () => {
        const button = document.querySelector('.theme-toggle');
        if (!button) return;

        button.setAttribute('aria-pressed', String(root.dataset.theme === 'dark'));
        button.hidden = false;
        button.addEventListener('click', () => {
            const dark = root.dataset.theme !== 'dark';
            if (dark) root.dataset.theme = 'dark';
            else delete root.dataset.theme;
            button.setAttribute('aria-pressed', String(dark));

            try {
                localStorage.setItem(preferenceKey, dark ? 'dark' : 'light');
            } catch {
                // Applying the theme does not depend on saving it.
            }
        });
    });
})();
