(function () {
    const toggle = document.getElementById("account-menu-toggle");
    const menu = document.getElementById("account-menu");
    if (!toggle || !menu) return;

    let closing = false;
    async function closeMenu() {
        if (!menu.open || closing) return;
        closing = true;
        menu.classList.add("is-closing");
        // Keep focus trapped and the backdrop in place until the exit finishes.
        await Promise.all(menu.getAnimations().map(function (animation) {
            return animation.finished.catch(function () {});
        }));
        menu.close();
    }

    toggle.addEventListener("click", function () {
        menu.showModal();
        toggle.setAttribute("aria-expanded", "true");
    });
    menu.addEventListener("close", function () {
        closing = false;
        menu.classList.remove("is-closing");
        toggle.setAttribute("aria-expanded", "false");
    });
    menu.addEventListener("cancel", function (event) {
        event.preventDefault();
        closeMenu();
    });
    menu.addEventListener("click", function (event) {
        const bounds = menu.getBoundingClientRect();
        if (event.target === menu &&
                (event.clientX < bounds.left || event.clientX > bounds.right ||
                 event.clientY < bounds.top || event.clientY > bounds.bottom)) {
            closeMenu();
        }
    });
})();
