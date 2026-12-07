// 오프라인에서도 복습할 수 있게 앱 파일과 카드 데이터를 캐시에 보관한다.
// - 앱 파일·items.json: 네트워크 우선(새 카드가 바로 보이게), 실패하거나 느리면 캐시
// - CDN 라이브러리·글꼴: 캐시 우선(주소에 버전이 들어 있어 내용이 바뀌지 않음)
const CACHE = 'tdd-study-v1';
const SHELL = ['./', 'items.json', 'manifest.webmanifest', 'icon-192.png', 'icon-512.png', 'apple-touch-icon.png'];
const NETWORK_TIMEOUT_MS = 4000;

self.addEventListener('install', (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(SHELL)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

async function fromNetwork(request, cache) {
  const res = await fetch(request);
  // 정상 응답과, 내용을 볼 수 없는 외부 응답(opaque)만 보관한다
  if (res.ok || res.type === 'opaque') cache.put(request, res.clone());
  return res;
}

async function networkFirst(request) {
  const cache = await caches.open(CACHE);
  const cached = await cache.match(request, { ignoreSearch: request.mode === 'navigate' });
  const network = fromNetwork(request, cache);
  if (!cached) return network;
  network.catch(() => {}); // 캐시로 답한 뒤 늦게 실패해도 무시
  const timeout = new Promise((resolve) => setTimeout(() => resolve(cached), NETWORK_TIMEOUT_MS));
  return Promise.race([network.catch(() => cached), timeout]);
}

async function cacheFirst(request) {
  const cache = await caches.open(CACHE);
  return (await cache.match(request)) || fromNetwork(request, cache);
}

self.addEventListener('fetch', (e) => {
  const { request } = e;
  if (request.method !== 'GET') return;
  const sameOrigin = new URL(request.url).origin === self.location.origin;
  e.respondWith(sameOrigin ? networkFirst(request) : cacheFirst(request));
});
