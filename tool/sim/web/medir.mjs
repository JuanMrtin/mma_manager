// Mide el juego compilado para la web en un Chrome propio (perfil aparte), con la
// CPU frenada para parecerse a un móvil.
//
//   flutter build web --profile --no-pub [--wasm] -t tool/sim/fluidez.dart -o <carpeta>
//   node tool/sim/web/medir.mjs <carpeta> [freno=4] [aislado=1] [perfil=salida.txt] [segundos=100] [foto=salida.png]
//
// «aislado» sirve con las cabeceras de web/_headers (Netlify): con ellas, el
// pintado va en su propio hilo. «perfil» apunta qué funciones gastan.
import { createServer } from 'node:http';
import { readFile, writeFile, mkdtemp, rm } from 'node:fs/promises';
import { spawn } from 'node:child_process';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { gzipSync } from 'node:zlib';

const [, , carpeta, ...resto] = process.argv;
const op = Object.fromEntries(resto.map((x) => x.split('=')));
const freno = +(op.freno ?? 4), segundos = +(op.segundos ?? 100);
const raiz = path.resolve(import.meta.dirname, '../../..');
const TIPOS = { html: 'text/html', js: 'text/javascript', mjs: 'text/javascript', wasm: 'application/wasm', json: 'application/json', webp: 'image/webp', png: 'image/png', ttf: 'font/ttf', otf: 'font/otf', wav: 'audio/wav' };
const servidor = createServer(async (q, r) => {
  const u = decodeURIComponent(new URL(q.url, 'http://x').pathname);
  const f = u.startsWith('/partidas/') ? path.join(raiz, 'test/partidas/v8', u.slice(10)) : path.join(carpeta, u === '/' ? 'index.html' : u);
  try {
    const d = await readFile(f), ext = f.split('.').pop();
    const c = { 'content-type': TIPOS[ext] ?? 'application/octet-stream' };
    if (op.aislado) Object.assign(c, { 'cross-origin-opener-policy': 'same-origin', 'cross-origin-embedder-policy': 'credentialless' });
    r.writeHead(200, c).end(d);
  } catch { r.writeHead(404).end(); }
}).listen(0);
await new Promise((s) => servidor.on('listening', s));
const url = `http://localhost:${servidor.address().port}/`;
const perfilDir = await mkdtemp(path.join(tmpdir(), 'mma-chrome-'));
const chrome = spawn('C:/Program Files/Google/Chrome/Application/chrome.exe', [
  '--headless=new', '--remote-debugging-port=0', `--user-data-dir=${perfilDir}`, '--window-size=411,860', '--no-first-run', '--mute-audio',
  '--enable-gpu', '--use-angle=d3d11', '--ignore-gpu-blocklist', '--autoplay-policy=no-user-gesture-required', 'about:blank']);
const ws = await new Promise((s) => { let b = ''; chrome.stderr.on('data', (d) => { b += d; const m = b.match(/ws:\/\/\S+/); if (m) s(m[0]); }); });
const w = new WebSocket(ws); await new Promise((s) => (w.onopen = s));
let id = 0; const espera = new Map(); let sesion, acaba; const fin = new Promise((s) => (acaba = s));
const manda = (method, params = {}, sessionId = sesion) => new Promise((s) => { espera.set(++id, s); w.send(JSON.stringify({ id, method, params, sessionId })); });
let errores = 0;
w.onmessage = (e) => {
  const m = JSON.parse(e.data);
  if (m.id) { if (m.error) console.log('ERROR CDP', JSON.stringify(m.error)); espera.get(m.id)?.(m.result); return; }
  if (m.method === 'Runtime.consoleAPICalled') {
    const t = m.params.args.map((a) => a.value ?? a.description ?? '').join(' ');
    if (t.startsWith('MEDIDA-FIN')) acaba(); else if (t.startsWith('MEDIDA ')) console.log(t.slice(7)); else if (errores++ < 12) console.log('·', t.slice(0, 400));
  }
  if (m.method === 'Runtime.exceptionThrown' && errores++ < 12) console.log('EXCEPCIÓN', JSON.stringify(m.params.exceptionDetails).slice(0, 600));
};
const { targetId } = await manda('Target.createTarget', { url: 'about:blank' });
sesion = (await manda('Target.attachToTarget', { targetId, flatten: true })).sessionId;
await manda('Runtime.enable'); await manda('Page.enable');
await manda('Emulation.setDeviceMetricsOverride', { width: 411, height: 860, deviceScaleFactor: +(op.densidad ?? 2.6), mobile: true });
await manda('Emulation.setCPUThrottlingRate', { rate: freno });
const t0 = Date.now();
await manda('Page.navigate', { url: url + (op.solo ? `?solo=${op.solo}` : '') });
if (op.perfil) { await manda('Profiler.enable'); await manda('Profiler.setSamplingInterval', { interval: 500 }); await new Promise((s) => setTimeout(s, +(op.desde ?? 0) * 1000)); await manda('Profiler.start'); }
const tope = setTimeout(() => { console.log('SE ACABÓ EL TIEMPO'); acaba(); }, segundos * 1000);
await fin; clearTimeout(tope);
const info = await manda('Runtime.evaluate', { returnByValue: true, expression: `JSON.stringify({aislado: self.crossOriginIsolated, memoria: Math.round((performance.memory?.usedJSHeapSize??0)/1048576), wasm: !!document.querySelector('script[src*=wasm]') || performance.getEntriesByType('resource').filter(x=>/wasm|main.dart/.test(x.name)).map(x=>x.name.split('/').pop()).join(' ')})` });
console.log(info?.result?.value, 'segundos', Math.round((Date.now() - t0) / 1000));
if (op.foto) { const f = await manda('Page.captureScreenshot', { format: 'png' }); await writeFile(op.foto, Buffer.from(f.data, 'base64')); }
if (op.perfil) {
  const { profile: p } = await manda('Profiler.stop');
  const n = new Map(p.nodes.map((x) => [x.id, x])), propio = new Map(), total = new Map(), padre = new Map();
  for (const x of p.nodes) for (const h of x.children ?? []) padre.set(h, x.id);
  const nombre = (x) => x.callFrame.functionName || '(anónima)';
  p.samples.forEach((s, i) => {
    const dt = p.timeDeltas[i] / 1000; let x = n.get(s); propio.set(nombre(x), (propio.get(nombre(x)) ?? 0) + dt);
    const vistos = new Set(); for (let k = s; k; k = padre.get(k)) { const q = nombre(n.get(k)); if (!vistos.has(q)) { vistos.add(q); total.set(q, (total.get(q) ?? 0) + dt); } }
  });
  const tabla = (m, c) => [...m].sort((a, b) => b[1] - a[1]).slice(0, c).map(([k, v]) => `${v.toFixed(0).padStart(7)} ms  ${k.slice(0, 150)}`).join('\n');
  await writeFile(op.perfil, `PROPIO\n${tabla(propio, 60)}\n\nTOTAL\n${tabla(total, 220)}\n`);
}
await manda('Browser.close', {}, undefined); servidor.close(); servidor.closeAllConnections();
setTimeout(async () => { await rm(perfilDir, { recursive: true, force: true }).catch(() => {}); process.exit(0); }, 800);
