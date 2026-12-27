// Service worker: guarda o jogo para abrir sem internet. Arquivos do próprio site: rede primeiro
// (com limite de 3 s) e cópia em cache; bibliotecas de CDN (PeerJS, jsQR): cache primeiro.
const VERSAO = 'dois-farois-7.9.10-20261227204907';
const ARQUIVOS = ['./', 'index.html', 'manifest.webmanifest', 'icones/icone-192.png', 'icones/icone-512.png', 'icones/apple-touch-icon.png', 'modelos/v8/andarilho.dfm', 'modelos/v8/brutamontes.dfm', 'modelos/v8/corredor.dfm', 'modelos/v8/inchado.dfm'];
// bibliotecas da CDN (PeerJS e jsQR) pré-carregadas no install, para o convite por QR funcionar sem internet
const CDN = ['https://cdn.jsdelivr.net/npm/peerjs@1/dist/peerjs.min.js', 'https://cdn.jsdelivr.net/npm/jsqr@1.4.0/dist/jsQR.min.js'];
const guardaCdn = (c) => Promise.all(CDN.map((u) => fetch(u, { mode: 'no-cors' }).then((res) => c.put(u, res)).catch(() => null)));
self.addEventListener('install', (e) => { e.waitUntil(caches.open(VERSAO).then((c) => Promise.all([...ARQUIVOS.map((a) => c.add(a).catch(() => null)), guardaCdn(c)])).then(() => self.skipWaiting())); });
self.addEventListener('activate', (e) => { e.waitUntil(caches.keys().then((ks) => Promise.all(ks.filter((k) => k !== VERSAO).map((k) => caches.delete(k)))).then(() => self.clients.claim())); });
const comLimite = (p, ms) => Promise.race([p, new Promise((_, f) => setTimeout(() => f(new Error('lento')), ms))]);
self.addEventListener('fetch', (e) => {
  const req = e.request; if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (url.hostname === 'cdn.jsdelivr.net') {
    // <script> sem crossorigin devolve resposta opaca: guarda também (clone antes de entregar)
    e.respondWith(caches.match(req).then((r) => r || fetch(req).then((res) => { if (res.ok || res.type === 'opaque') { const cp = res.clone(); caches.open(VERSAO).then((c) => c.put(req, cp)); } return res; })));
    return;
  }
  if (url.origin !== location.origin) return;
  if (url.pathname.endsWith('.dfm')) { // modelos: cópia primeiro, sem limite de tempo e sem trocar por index.html
    e.respondWith(caches.open(VERSAO).then((c) => c.match(req, { ignoreSearch: true }).then((r) => r || fetch(req).then((res) => { if (res.ok) c.put(req, res.clone()); return res; }))));
    return;
  }
  e.respondWith(comLimite(fetch(req), 3000).then((res) => { if (res.ok) { const cp = res.clone(); caches.open(VERSAO).then((c) => c.put(req, cp)); } return res; })
    .catch(() => caches.match(req, { ignoreSearch: true }).then((r) => r || caches.match('index.html'))));
});
