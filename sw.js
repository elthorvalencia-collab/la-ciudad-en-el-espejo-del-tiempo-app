/* La Ciudad en el Espejo del Tiempo · service worker v1.6 · © 2026 Héctor Valencia */
const CACHE = "espejo-del-tiempo-v1.6";
const ASSETS = ["./", "index.html", "hv-intro.js", "descarga.html", "privacidad.html", "terminos.html",
  "eliminacion-datos.html", "manifest.webmanifest", "icon-192.png", "icon-512.png",
  "arte/portada.webp", "arte/mini/portada.webp"];
self.addEventListener("install", e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(ASSETS)).then(() => self.skipWaiting()));
});
self.addEventListener("activate", e => {
  e.waitUntil(caches.keys().then(keys =>
    Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k)))
  ).then(() => self.clients.claim()));
});
self.addEventListener("fetch", e => {
  const url = new URL(e.request.url);
  if (e.request.method !== "GET") return;
  /* Satélite/mapa de terceros (INEGI, Sentinel-2 EOX, Landsat NASA, OpenStreetMap) y Google van directo a internet, sin caché: no se copian ni se guardan. */
  if (url.origin !== self.location.origin) return;
  /* Arte fotorrealista (arte/*.webp): caché al primer uso, carga perezosa por zona. */
  e.respondWith(
    caches.match(e.request, { ignoreSearch: true }).then(hit =>
      hit || fetch(e.request).then(res => {
        if (res.ok) {
          const copy = res.clone();
          caches.open(CACHE).then(c => c.put(e.request, copy));
        }
        return res;
      }).catch(() => caches.match("index.html"))
    )
  );
});
