// La pelea entera como en el servidor: el motor compilado, la lógica de la
// función y las dos migraciones en un Postgres de verdad (PGlite).
import { PGlite } from '@electric-sql/pglite';
import { readFileSync } from 'fs';
import assert from 'assert/strict';
import '../functions/pelea/motor.js';
import { avanzar, AUSENTE_MS } from '../functions/pelea/logica.js';

const db = new PGlite();
await db.exec(`create role anon; create role authenticated; create role service_role bypassrls;
 create schema auth; create table auth.users(id uuid primary key);
 create function auth.uid() returns uuid language sql stable as
   $$ select nullif(current_setting('app.uid', true),'')::uuid $$;
 grant usage on schema auth, public to anon, authenticated, service_role;
 grant execute on function auth.uid() to public;`);
for (const f of ['20261225000000_online.sql', '20261225010000_online_pelea.sql',
  '20261226000000_online_social.sql', '20261226010000_online_gimnasios.sql']) {
  await db.exec(readFileSync(new URL(`../migrations/${f}`, import.meta.url), 'utf8'));
}
const U = (n) => `00000000-0000-0000-0000-00000000000${n}`;
for (const n of [1, 2]) await db.query('insert into auth.users values ($1)', [U(n)]);
const como = async (n, sql, args = []) => {
  await db.exec(`set role authenticated; set app.uid='${U(n)}'`);
  try { return (await db.query(sql, args)).rows; } finally { await db.exec('reset role'); }
};
const srv = async (sql, args = []) => (await db.query(sql, args)).rows;

assert.equal((await como(1, 'select estado_online() x'))[0].x, null);
await assert.rejects(como(1, "select crear_peleador('mierda seca','striker','{60,60,60,60,60,60,60,60}')"), /nombre_no_valido/);
await como(1, "select crear_peleador('Ana Ruiz','striker','{60,60,60,60,60,60,60,60}')");
await como(2, "select crear_peleador('Begoña Gil','bjj','{60,60,60,60,60,60,60,60}')");
await como(1, 'select buscar_pelea()');
const id = (await como(2, 'select buscar_pelea() x'))[0].x;

const motor = globalThis.beStarPelea;
const leer = async () => ({
  pelea: JSON.parse(JSON.stringify((await srv('select * from peleas where id=$1', [id]))[0])),
  decisiones: await srv('select * from decisiones where pelea=$1', [id]),
});
const ver = () => srv('update peleas set visto_a=now(), visto_b=now() where id=$1', [id]);
let vueltas = 0;
for (;;) {
  await ver();
  let s = await leer();
  if (s.pelea.estado !== 'pendiente') break;
  assert.equal(avanzar({ ...s, ahora: Date.now(), motor }), null, 'espera a que elijan');
  await como(1, "select elegir($1,'ko','presion')", [id]);
  await como(2, "select elegir($1,'derribo','ajuste')", [id]);
  s = await leer();
  const paso = avanzar({ ...s, ahora: Date.now(), motor });
  assert.ok(paso);
  if (paso.fin) {
    await srv('update peleas set usadas=$2 where id=$1', [id, paso.usadas]);
    await srv('select resolver_pelea($1,$2,$3,$4,$5)', [id, paso.fin.ganador, paso.fin.metodo, paso.fin.asalto, paso.relato]);
  } else {
    // Lo ya visto no cambia al calcular el asalto siguiente.
    if (s.pelea.relato) {
      const antes = s.pelea.relato.resultado.fotogramas;
      assert.deepEqual(paso.relato.resultado.fotogramas.slice(0, antes.length), antes);
    }
    await srv('select guardar_asalto($1,$2,$3,$4)', [id, paso.asalto, paso.relato, paso.usadas]);
  }
  assert.ok(++vueltas <= 3);
}
const fin = (await leer()).pelea;
assert.ok(['a', 'b', 'empate'].includes(fin.ganador), fin.ganador);
const ana = (await como(1, 'select estado_online() x'))[0].x;
assert.equal(ana.victorias + ana.derrotas + ana.empates, 1);
assert.ok(ana.monedas > 0);
assert.equal((await como(1, 'select clasificacion() x'))[0].x.length, 2);
const u = (await srv('select ultimas_peleas($1) x', [ana.id]))[0].x;
assert.equal(u.length, 1);
assert.equal(u[0].tacticas[0], 'ko');

// Quien no da señales: la máquina sigue por él.
const vieja = { ...fin, estado: 'pendiente', asalto_actual: 1, usadas: { a: [], b: [] }, visto_a: null,
  visto_b: null, maquina_a: null, maquina_b: null, creada: new Date(Date.now() - AUSENTE_MS - 1000).toISOString(),
  plazo: new Date(Date.now() - 1000).toISOString() };
const sola = avanzar({ pelea: vieja, decisiones: [], ahora: Date.now(), motor });
assert.equal(sola.maquina_a, 1);
assert.equal(sola.maquina_b, 1);

await assert.rejects(como(1, 'select ultimas_peleas($1)', [ana.id]), /permission denied/);
await como(2, 'select borrar_cuenta()');
assert.equal((await srv('select count(*)::int c from peleadores'))[0].c, 1);
await srv("update temporadas set acaba = now() where activa");
await srv('select cerrar_si_toca()');
assert.equal((await srv('select count(*)::int c from temporadas'))[0].c, 2);
console.log('TODO OK', vueltas, 'asaltos', fin.metodo, JSON.stringify(fin.relato).length, 'bytes');
