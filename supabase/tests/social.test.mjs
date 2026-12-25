// Rachas, revancha, misiones, salón, personalización, retos, repeticiones,
// gimnasios y guerras, sobre las migraciones de verdad (PGlite).
import { PGlite } from '@electric-sql/pglite';
import { readFileSync } from 'fs';
import assert from 'assert/strict';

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
const U = (n) => `00000000-0000-0000-0000-${String(n).padStart(12, '0')}`;
const como = async (n, sql, args = []) => {
  await db.exec(`set role authenticated; set app.uid='${U(n)}'`);
  try { return (await db.query(sql, args)).rows; } finally { await db.exec('reset role'); }
};
const x = async (n, sql, args = []) => (await como(n, `select ${sql} x`, args))[0].x;
const srv = async (sql, args = []) => (await db.query(sql, args)).rows;
const falla = (p, txt) => assert.rejects(p, (e) => { assert.match(e.message, txt); return true; });
const base = '{60,60,60,60,60,60,60,60}';
const alta = async (n) => {
  await srv('insert into auth.users values ($1)', [U(n)]);
  await como(n, 'select crear_peleador($1,$2,$3)', ['Luchador ' + n, 'completo', base]);
};
const de = async (n) => (await srv('select * from peleadores where usuario=$1', [U(n)]))[0];
for (let n = 1; n <= 33; n++) await alta(n);

// ── Racha, monedas y revancha ──
const uno = (await de(1)).id;
const premio = async (res, rev = false) => {
  const a = await de(1);
  await srv('select aplicar_resultado($1,$2,false,1000,$3)', [uno, res, rev]);
  const d = await de(1);
  return [d.puntos - a.puntos, d.monedas - a.monedas, d.racha];
};
assert.deepEqual(await premio(1), [30, 60, 1]);
assert.deepEqual(await premio(1), [30, 60, 2]);
assert.deepEqual(await premio(1), [35, 60, 3]);      // en racha
assert.deepEqual(await premio(0), [0, 50, 3]);       // el empate no la corta
assert.deepEqual(await premio(-1), [-15, 40, 0]);
assert.deepEqual(await premio(1, true), [40, 60, 1]); // revancha
assert.equal((await de(1)).mejor_racha, 3);

// ── Personalización ──
await como(1, "select personalizar('El Rayo','novato',2,1)");
await falla(como(1, "select personalizar('El Rayo','imparable',2,1)"), /titulo_no_ganado/);
await falla(como(1, "select personalizar('El Rayo','novato',7,1)"), /color_bloqueado/);
await falla(como(1, "select personalizar('puto amo','novato',2,1)"), /nombre_no_valido/);
await srv('update peleadores set mejor_racha=5 where id=$1', [uno]);
await como(1, "select personalizar('El Rayo','imparable',2,1)");
assert.equal((await srv('select ficha($1) x', [uno]))[0].x.apodo, 'El Rayo');

// ── Retar a un amigo y compartir ──
const codigo = await x(1, 'mi_codigo()');
assert.match(codigo, /^[A-Z2-9]{6}$/);
assert.equal(await x(1, 'mi_codigo()'), codigo);
await falla(como(1, 'select retar($1)', [codigo]), /eres_tu/);
await falla(como(2, "select retar('ZZZZZZ')"), /codigo_no_existe/);
const copia = await x(2, 'retar($1)', [codigo]);      // sin esperar: contra la copia
assert.equal((await srv('select b_ausente from peleas where id=$1', [copia]))[0].b_ausente, true);
const antes = await de(2);
await srv("select resolver_pelea($1,'a','KO',1,'{}')", [copia]);
assert.equal((await de(2)).monedas, antes.monedas, 'el reto no da nada');
assert.equal(await x(1, 'esperar_reto()'), null);
const vivo = await x(2, 'retar($1)', [codigo]);
assert.equal(await x(1, 'esperar_reto()'), vivo);     // en vivo
await srv("select resolver_pelea($1,'b','SUB',2,'{\"r\":1}')", [vivo]);
const rep = await x(2, 'compartir($1)', [vivo]);
await falla(como(3, 'select compartir($1)', [vivo]), /no_es_tu_pelea/);
const vista = await x(3, 'repeticion($1)', [rep.toLowerCase()]);
assert.equal(vista.ganador, 'b');
assert.equal(vista.a.atributos, undefined);

// ── Misiones ──
const lista = await x(1, 'misiones()');
assert.equal(lista.length, 3);
await falla(como(1, 'select cobrar_mision($1)', [lista[0].n]), /mision_sin_acabar/);
// Ocho semanas seguidas salen las ocho.
const todas = new Set();
for (let s = 0; s < 8; s++) {
  const m = (await srv("select misiones_de($1, date '2026-12-21' + $2::int) x", [uno, s * 7]))[0].x;
  m.forEach((i) => todas.add(i.n));
}
assert.equal(todas.size, 8);
// Con peleas de sobra, se cobran una sola vez.
await srv(`insert into peleas (temporada,a,b,b_ausente,semilla,ficha_a,ficha_b,estado,ganador,metodo,asalto,tipo)
  select (select id from temporadas where activa), $1, null, true, 1, '{}', '{}', 'resuelta', 'a',
    (array['KO','SUB','DEC'])[1 + g % 3], 1, case when g > 12 then 'guerra' else 'liga' end
  from generate_series(1,15) g`, [uno]);
for (const m of await x(1, 'misiones()')) {
  assert.equal(m.hecho, m.meta, m.tipo);
  const a = (await de(1)).monedas;
  await como(1, 'select cobrar_mision($1)', [m.n]);
  assert.equal((await de(1)).monedas - a, m.premio);
  await falla(como(1, 'select cobrar_mision($1)', [m.n]), /ya_cobrada/);
}

// ── Gimnasios ──
assert.equal(await x(1, 'mi_gimnasio()'), null);
const gim = await x(1, "crear_gimnasio('Lobos del Sur', 3)");
await falla(como(2, "select crear_gimnasio('lobos del sur', 1)"), /nombre_repetido/);
for (let n = 2; n <= 30; n++) await como(n, 'select unirse_gimnasio($1)', [gim]);
await falla(como(31, 'select unirse_gimnasio($1)', [gim]), /gimnasio_lleno/);
await falla(como(2, 'select declarar_guerra(10)'), /no_eres_el_lider/);
await falla(como(2, 'select expulsar($1)', [uno]), /no_eres_el_lider/);
await como(1, 'select expulsar($1)', [(await de(30)).id]);
assert.equal((await x(1, 'mi_gimnasio()')).miembros.length, 29);

// Guerra de 10 contra un bot.
await como(1, 'select declarar_guerra(10)');
await falla(como(1, 'select declarar_guerra(10)'), /ya_hay_guerra/);
let g = (await x(1, 'mi_gimnasio()')).guerra;
assert.equal(g.estado, 'buscando');
await srv("update guerras set creada = now() - interval '31 seconds'");
g = (await x(1, 'mi_gimnasio()')).guerra;
assert.equal(g.estado, 'en_curso');
assert.equal(g.rival.bot, true);
assert.equal(g.rivales.length, 10);
assert.equal(g.mios.length, 10);
const fuerza = (await srv(`select lado, avg(media_de(ficha)) m from guerra_miembros group by lado order by lado`));
assert.ok(Math.abs(fuerza[0].m - fuerza[1].m) < 3, 'bot igualado');
// Un alineado ataca dos veces, a dos distintos.
const alineados = (await srv("select peleador from guerra_miembros where lado='a' order by pos")).map((r) => r.peleador);
const num = async (id) => Number((await srv('select nombre from peleadores where id=$1', [id]))[0].nombre.split(' ')[1]);
const at = await num(alineados[0]);
const p1 = await x(at, 'atacar(1)');
await falla(como(at, 'select atacar(2)'), /pelea_pendiente/);
const m0 = (await srv('select monedas from peleadores where id=$1', [alineados[0]]))[0].monedas;
await srv("select resolver_pelea($1,'a','KO',1,'{}')", [p1]);
await falla(como(at, 'select atacar(1)'), /ya_atacado/);
const p2 = await x(at, 'atacar(2)');
await srv("select resolver_pelea($1,'a','DEC',3,'{}')", [p2]);
await falla(como(at, 'select atacar(3)'), /sin_ataques/);
g = (await x(at, 'mi_gimnasio()')).guerra;
assert.equal(g.estrellas, 5);
assert.equal(g.ataques, 2);
// Quien no está alineado no ataca.
const todos = (await srv('select id from peleadores where gimnasio=$1', [gim])).map((r) => r.id);
const fuera = todos.find((i) => !alineados.includes(i));
await falla(como(await num(fuera), 'select atacar(3)'), /no_estas_alineado/);
// Pasan las 24 h: atacan los bots, se cierra y se cobra una vez.
await srv("update guerra_ataques set programado = now() - interval '1 minute' where programado is not null");
await srv("update guerras set acaba = now()");
g = (await x(1, 'mi_gimnasio()')).guerra;
assert.equal(g.estado, 'acabada');
assert.ok(['V', 'D', 'E'].includes(g.resultado));
assert.equal((await srv('select count(*)::int c from guerra_ataques where programado is not null and estrellas is null'))[0].c, 0);
assert.ok(g.suyas > 0 && g.suyas <= 30);
const m1 = (await srv('select monedas from peleadores where id=$1', [alineados[0]]))[0].monedas;
assert.ok(m1 - m0 >= 40 + 25 + 60, 'cobra por atacar y por la guerra');
await x(1, 'mi_gimnasio()');
assert.equal((await srv('select monedas from peleadores where id=$1', [alineados[0]]))[0].monedas, m1);

// Dos gimnasios de verdad del mismo tamaño se emparejan entre sí.
const otro = await x(31, "crear_gimnasio('Team Norte', 1)");
await como(32, 'select unirse_gimnasio($1)', [otro]);
await como(1, 'select declarar_guerra(20)');
await como(31, 'select declarar_guerra(20)');
g = (await x(31, 'mi_gimnasio()')).guerra;
assert.equal(g.estado, 'en_curso');
assert.equal(g.rival.nombre, 'Lobos del Sur');
assert.equal(g.rivales.length, 20);
assert.equal(g.mios.filter((m) => m.sparring).length, 18);
assert.equal((await x(1, 'mi_gimnasio()')).guerra.rival.nombre, 'Team Norte');
assert.equal((await srv("select count(*)::int c from guerras where estado <> 'acabada'"))[0].c, 1);

// El líder se va: manda el más antiguo. Y sin nadie, se cierra.
await como(31, 'select salir_gimnasio()');
assert.equal((await x(32, 'mi_gimnasio()')).soyLider, true);
await como(32, 'select salir_gimnasio()');
assert.equal((await srv('select count(*)::int c from gimnasios where id=$1', [otro]))[0].c, 0);
assert.equal((await x(33, "buscar_gimnasios('lobos')"))[0].miembros, 29);
assert.equal((await x(33, "buscar_gimnasios('')")).filter((i) => i.nombre !== 'Lobos del Sur').length, 0, 'sin bots');
await falla(como(1, 'update gimnasios set trofeos = 9999'), /permission denied/);
await falla(como(1, 'select avanzar_guerra(gen_random_uuid())'), /permission denied/);

// ── Salón ──
await srv("update gimnasios set trofeos = 45 where id=$1", [gim]);
await srv("update temporadas set acaba = now() where activa");
await srv('select cerrar_si_toca()');
const salon = await x(1, 'salon()');
assert.equal(salon[0].filas[0].puesto, 1);
assert.equal(salon[0].gimnasios[0].nombre, 'Lobos del Sur');

// Borrar la cuenta del líder no deja el gimnasio sin mando.
await como(1, 'select borrar_cuenta()');
assert.equal((await x(2, 'mi_gimnasio()')).miembros.filter((m) => m.lider).length, 1);
await db.exec('set role anon');
assert.ok((await db.query('select latido() x')).rows[0].x);
await db.exec('reset role');
console.log('SOCIAL OK');
