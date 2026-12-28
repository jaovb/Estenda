// Service worker: guarda o jogo para abrir sem internet. Arquivos do próprio site: rede primeiro
// (com limite de 3 s) e cópia em cache; bibliotecas de CDN (PeerJS, jsQR): cache primeiro.
const VERSAO = 'dois-farois-8.0.1-20261228142002';
const ARQUIVOS = ['./', 'index.html', 'manifest.webmanifest', 'icones/icone-192.png', 'icones/icone-512.png', 'icones/apple-touch-icon.png'];
// modelos 3D: guardados à parte, pelo nome com a marca do conteúdo; uma versão nova do jogo não apaga os que não mudaram
const MODELOS = ["modelos/v8/acougueiro.81b8933d.dfm", "modelos/v8/andarilho.b7ef5077.dfm", "modelos/v8/andarilho_nevoa.06d65cf4.dfm", "modelos/v8/armas.7a9cf3d7.dfm", "modelos/v8/bombeiro.0503c663.dfm", "modelos/v8/brutamontes.bce7f318.dfm", "modelos/v8/carga_viva.7a668ec3.dfm", "modelos/v8/casca_miuda.f59b196e.dfm", "modelos/v8/cen_base.b273f472.dfm", "modelos/v8/cen_baus.c9c82a9e.dfm", "modelos/v8/cen_frota.53afb5c2.dfm", "modelos/v8/cen_grandes.eebc66ff.dfm", "modelos/v8/cen_itens.fb23d3d1.dfm", "modelos/v8/cen_miudos.4e51fe6b.dfm", "modelos/v8/cen_moveis.2ae6ae5f.dfm", "modelos/v8/cen_natureza.3836f6f6.dfm", "modelos/v8/cen_rua.ad5ae1e5.dfm", "modelos/v8/cen_veiculos.829bccd3.dfm", "modelos/v8/chao.e6cf7cd6.dfm", "modelos/v8/cientista.8a4af5b2.dfm", "modelos/v8/corredor.12619646.dfm", "modelos/v8/couraceiro.72c5976b.dfm", "modelos/v8/cuspidor.ab22d851.dfm", "modelos/v8/equipamentos.60a5ab16.dfm", "modelos/v8/gente.7f94ca9b.dfm", "modelos/v8/inchado.7a62574f.dfm", "modelos/v8/jogadores.ce91646f.dfm", "modelos/v8/matriarca.f4a7f28b.dfm", "modelos/v8/miudo.d3e38bfb.dfm", "modelos/v8/palhaco.19aa66be.dfm", "modelos/v8/paraquedista.9ae09d37.dfm", "modelos/v8/piloto_chamas.b28363e3.dfm", "modelos/v8/rastejante.e7d57484.dfm", "modelos/v8/seguranca.82bb4a80.dfm", "modelos/v8/sentinela.25fb507f.dfm", "modelos/v8/sentinela_colete.5da33bb8.dfm", "modelos/v8/socorrista.3208ae34.dfm", "modelos/v8/soldado.3c753f69.dfm", "modelos/v8/texturas.15f5ddce.dfm", "modelos/v8/uivador.21027197.dfm"];
const CM = 'dois-farois-modelos', nomeDe = (u) => new URL(u, self.registration.scope).pathname;
// depois de um tempo de jogo a página pede: baixa um por vez o que faltar, para abrir inteiro sem internet
let baixando = false;
self.addEventListener('message', (e) => { if (!e.data || e.data.t !== 'modelos' || baixando) return; baixando = true;
  e.waitUntil(caches.open(CM).then(async (c) => { for (const m of MODELOS) { try { if (!(await c.match(m))) { const r = await fetch(m); if (r.ok) await c.put(m, r); } } catch (x) { /* fica para a próxima */ } } baixando = false; })); });
// bibliotecas da CDN (PeerJS e jsQR) pré-carregadas no install, para o convite por QR funcionar sem internet
const CDN = ['https://cdn.jsdelivr.net/npm/peerjs@1/dist/peerjs.min.js', 'https://cdn.jsdelivr.net/npm/jsqr@1.4.0/dist/jsQR.min.js'];
const guardaCdn = (c) => Promise.all(CDN.map((u) => fetch(u, { mode: 'no-cors' }).then((res) => c.put(u, res)).catch(() => null)));
self.addEventListener('install', (e) => { e.waitUntil(caches.open(VERSAO).then((c) => Promise.all([...ARQUIVOS.map((a) => c.add(a).catch(() => null)), guardaCdn(c)])).then(() => self.skipWaiting())); });
self.addEventListener('activate', (e) => { e.waitUntil(caches.keys().then((ks) => Promise.all(ks.filter((k) => k !== VERSAO && k !== CM).map((k) => caches.delete(k))).then(() => caches.open(CM)).then((c) => c.keys().then((rs) => { const ok = new Set(MODELOS.map(nomeDe)); return Promise.all(rs.filter((r) => !ok.has(new URL(r.url).pathname)).map((r) => c.delete(r))); }))).then(() => self.clients.claim())); });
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
    e.respondWith(caches.open(CM).then((c) => c.match(req, { ignoreSearch: true }).then((r) => r || fetch(req).then((res) => { if (res.ok) c.put(req, res.clone()); return res; }))));
    return;
  }
  e.respondWith(comLimite(fetch(req), 3000).then((res) => { if (res.ok) { const cp = res.clone(); caches.open(VERSAO).then((c) => c.put(req, cp)); } return res; })
    .catch(() => caches.match(req, { ignoreSearch: true }).then((r) => r || caches.match('index.html'))));
});
