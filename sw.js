// Offline support. The page itself comes from the network first, so a published update shows on the next open;
// the cached copy is used when offline or the network is slow. Icons and the manifest come from the cache.
const C='liftlog-v38',F=['./','index.html','manifest.json','fonts/Barlow-400.woff2','fonts/Barlow-500.woff2','fonts/Barlow-600.woff2','fonts/BarlowCondensed-800i.woff2','icon-180.png?v=2','icon-192.png?v=2','icon-512.png?v=2'];
// cache:'reload' skips the browser's HTTP cache, so a new version never stores the old page.
self.addEventListener('install',e=>{e.waitUntil(caches.open(C).then(c=>c.addAll(F.map(u=>new Request(u,{cache:'reload'})))));self.skipWaiting()});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==C).map(x=>caches.delete(x)))));self.clients.claim()});
const put=(req,r)=>{if(r&&r.ok){const cp=r.clone();caches.open(C).then(c=>c.put(req,cp))}return r};
self.addEventListener('fetch',e=>{const q=e.request;if(q.method!=='GET')return;
  if(q.mode==='navigate'){
    const net=fetch(new Request(q.url,{cache:'no-cache',credentials:'same-origin'})).then(r=>put(q,r));
    const old=caches.match(q).then(h=>h||caches.match('index.html'));
    // Wait up to 3 s for the network, then fall back to the cached page.
    e.respondWith(new Promise(res=>{let done=false;const fin=r=>{if(!done&&r){done=true;res(r)}};
      net.then(fin,()=>old.then(h=>fin(h||Response.error())));
      setTimeout(()=>old.then(fin),3000)}));return}
  e.respondWith(caches.match(q).then(hit=>{const net=fetch(q,{cache:'no-cache'}).then(r=>put(q,r)).catch(()=>hit);return hit||net}))});
