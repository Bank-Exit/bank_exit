// Bump the version when the offline page changes: browsers only install the
// worker again, and refresh the cached page, when this file changes.
const CACHE_NAME = "offline-v2";
const OFFLINE_URL = "/offline";

// Cache the offline fallback page on install, bypassing the HTTP cache:
self.addEventListener("install", (event) => {
  event.waitUntil(
    caches
      .open(CACHE_NAME)
      .then((cache) => cache.add(new Request(OFFLINE_URL, { cache: "reload" }))),
  );
  self.skipWaiting();
});

// Delete the caches of the previous versions:
self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches
      .keys()
      .then((names) =>
        Promise.all(
          names
            .filter((name) => name !== CACHE_NAME)
            .map((name) => caches.delete(name)),
        ),
      ),
  );
});

// Serve the offline fallback page when a navigation request fails:
self.addEventListener("fetch", (event) => {
  if (event.request.mode === "navigate") {
    event.respondWith(
      fetch(event.request).catch(
        // The browser may have evicted the cache
        async () => (await caches.match(OFFLINE_URL)) || Response.error(),
      ),
    );
  }
});
