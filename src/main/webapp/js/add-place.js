(function () {
    const input = document.getElementById("images");
    const status = document.getElementById("photo-status");

    if (!input || !status) {
        return;
    }

    input.addEventListener("change", function () {
        const files = Array.from(input.files);
        let error = "";

        if (files.length > 3) {
            error = "Please choose no more than 3 photos.";
        } else if (files.some(function (file) {
            return file.size === 0 || file.size > 5 * 1024 * 1024;
        })) {
            error = "Each photo must be between 1 byte and 5 MB.";
        } else if (files.some(function (file) {
            return file.type !== "image/jpeg" && file.type !== "image/png";
        })) {
            error = "Only JPEG and PNG photos are supported.";
        }

        input.setCustomValidity(error);
        status.classList.toggle("location-error", error !== "");

        if (error) {
            status.textContent = error;
        } else if (files.length) {
            status.textContent = files.length + (files.length === 1 ? " photo selected." : " photos selected.");
        } else {
            status.textContent = "";
        }
    });
})();
