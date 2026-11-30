(function () {
    const pending = new WeakMap();
    function duration(element) {
        return parseFloat(getComputedStyle(element).getPropertyValue("--duration-fast")) || 0;
    }

    function showFeedback(element) {
        const previous = pending.get(element);
        if (previous) {
            clearTimeout(previous.timer);
            if (previous.animation) previous.animation.cancel();
        }
        const state = {};
        pending.set(element, state);
        if (!element.textContent.trim()) return;

        state.animation = element.animate([
            { opacity: 0, transform: "translateY(4px)" },
            { opacity: 1, transform: "translateY(0)" }
        ], { duration: duration(element), easing: "ease-out" });
        if (element.dataset.autoDismiss === "false") return;

        state.timer = setTimeout(async function () {
            state.animation = element.animate([{ opacity: 1 }, { opacity: 0 }], {
                duration: duration(element), easing: "ease-in", fill: "forwards"
            });
            try {
                await state.animation.finished;
                if (pending.get(element) !== state) return;
                if (element.classList.contains("bookmark-status")) {
                    element.textContent = "";
                } else {
                    element.remove();
                }
            } catch (error) {
                // A newer message cancels the previous fade.
            }
        }, 4000);
    }

    document.querySelectorAll("[data-auto-dismiss]").forEach(showFeedback);
    document.querySelectorAll(".bookmark-status").forEach(function (element) {
        new MutationObserver(function () { showFeedback(element); }).observe(element, {
            childList: true, characterData: true, subtree: true
        });
    });
})();
