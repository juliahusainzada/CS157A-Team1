(function () {
    const container = document.getElementById("home-map");
    const status = document.getElementById("map-status");
    if (!container) return;

    if (!window.mapboxgl || !window.studySpotterMapboxToken ||
            window.studySpotterMapboxToken === "YOUR_MAPBOX_PUBLIC_TOKEN") {
        status.textContent = "The map is unavailable right now. You can still browse the spots listed here.";
        return;
    }

    try {
        mapboxgl.accessToken = window.studySpotterMapboxToken;
        // Satellite tiles are images; reduce request bursts during pan/zoom.
        mapboxgl.maxParallelImageRequests = 4;
        const center = [Number(container.dataset.longitude), Number(container.dataset.latitude)];
        const map = new mapboxgl.Map({
            container: container,
            style: "mapbox://styles/mapbox/satellite-v9",
            center: center,
            zoom: 14,
            // Retain recently viewed tiles when moving back to an area.
            minTileCacheSize: 64,
            maxTileCacheSize: 128,
            attributionControl: true
        });
        map.addControl(new mapboxgl.NavigationControl({ showCompass: false }), "top-right");
        map.on("load", function () { status.textContent = ""; });
        map.on("error", function (event) {
            const code = event.error && event.error.status;
            if (code === 429) {
                status.textContent = "Mapbox is limiting map requests right now. Please wait a little before reloading.";
            } else if (code === 401 || code === 403) {
                status.textContent = "Mapbox could not authorize this map. Check the public token and its allowed URLs in your Mapbox account.";
            } else {
                status.textContent = "Some map imagery could not load. Check your connection or browser content blockers, then reload.";
            }
        });

        const bounds = new mapboxgl.LngLatBounds();
        const spots = [];
        document.querySelectorAll(".spot-card").forEach(function (card) {
            const coordinates = [Number(card.dataset.longitude), Number(card.dataset.latitude)];
            if (!coordinates.every(Number.isFinite) || Math.abs(coordinates[0]) > 180 || Math.abs(coordinates[1]) > 90) return;

            const marker = document.createElement("button");
            marker.type = "button";
            marker.className = "spot-map-marker";
            marker.setAttribute("aria-label", "Show " + card.querySelector("h3").textContent.trim());
            marker.setAttribute("aria-pressed", "false");
            new mapboxgl.Marker({ element: marker }).setLngLat(coordinates).addTo(map);
            bounds.extend(coordinates);
            spots.push({ card: card, marker: marker });

            function selectSpot() {
                spots.forEach(function (spot) {
                    const selected = spot.card === card;
                    spot.card.classList.toggle("is-selected", selected);
                    spot.marker.classList.toggle("is-selected", selected);
                    spot.marker.setAttribute("aria-pressed", String(selected));
                });
            }
            marker.addEventListener("click", function () {
                selectSpot();
                card.scrollIntoView({ block: "nearest", behavior: "instant" });
            });
            card.addEventListener("mouseenter", function () { marker.classList.add("is-hovered"); });
            card.addEventListener("mouseleave", function () { marker.classList.remove("is-hovered"); });
            card.addEventListener("focusin", function () { marker.classList.add("is-hovered"); });
            card.addEventListener("focusout", function (event) {
                if (!card.contains(event.relatedTarget)) marker.classList.remove("is-hovered");
            });
            card.addEventListener("click", function (event) {
                if (!event.target.closest(".spot-actions")) selectSpot();
            });
        });

        if (spots.length) {
            map.fitBounds(bounds, { padding: 64, maxZoom: 15, duration: 0 });
        }
        // Keep the canvas fitted when the responsive layout changes size.
        const observer = new ResizeObserver(function () { map.resize(); });
        observer.observe(container);
        window.addEventListener("pagehide", function (event) {
            if (event.persisted) return;
            observer.disconnect();
            map.remove();
        });
    } catch (error) {
        status.textContent = "The map is unavailable in this browser. You can still browse the spots listed here.";
    }
})();
