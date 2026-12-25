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
await db.exec(readFileSync(new URL('../migrations/20261225000000_online.sql', import.meta.url),'utf8'));
const U = n => `00000000-0000-0000-0000-00000000000${n}`;
for (const n of [1,2,3]) await db.query('insert into auth.users values ($1)',[U(n)]);
const como = async (n, sql, args=[]) => { await db.exec(`set role authenticated; set app.uid='${U(n)}'`);
  try { return (await db.query(sql,args)).rows; } finally { await db.exec('reset role'); } };
const srv = async (sql,args=[]) => (await db.query(sql,args)).rows;
const falla = async (p, txt) => assert.rejects(p, e => { assert.match(e.message, txt); return true; });
const base = '{60,60,60,60,60,60,60,60}';
for (const n of [1,2,3]) await como(n,'select crear_peleador($1,$2,$3)',['Luchador'+n, 'completo', base]);
await falla(como(1,'update peleadores set monedas=999999'), /permission denied/);
await falla(como(1,"select abonar_compra('x',$1,999)",[U(1)]), /permission denied/);
await falla(como(1,"select resolver_pelea(gen_random_uuid(),'a','KO',1,'[]')"), /permission denied/);
await falla(como(1,'select mejorar(1)'), /sin_monedas/);
// dos que buscan a la vez
assert.equal((await como(1,'select buscar_pelea() x'))[0].x, null);
const p2 = (await como(2,'select buscar_pelea() x'))[0].x; assert.ok(p2);
assert.equal((await como(1,'select buscar_pelea() x'))[0].x, p2);
await falla(como(1,'select semilla from peleas'), /permission denied/);
await falla(como(1,'select ficha_b from peleas'), /permission denied/);
// cada uno elige y no ve lo del otro
await como(1,"select elegir($1,'ko','presion')",[p2]);
await como(2,"select elegir($1,'distancia','respira')",[p2]);
await como(2,"select elegir($1,'derribo','ajuste')",[p2]);   // rectifica
assert.equal((await como(1,'select * from decisiones')).length, 1);
await falla(como(3,"select elegir($1,'ko','presion')",[p2]), /no_es_tu_pelea/);
await srv('select siguiente_asalto($1,1)',[p2]); await srv('select siguiente_asalto($1,1)',[p2]);
assert.equal((await como(1,'select asalto_actual x from peleas'))[0].x, 2);
await srv("update peleas set plazo = now() - interval '1 second'");
await falla(como(1,"select elegir($1,'ko','presion')",[p2]), /fuera_de_plazo/);
// con una pelea a medias, buscar te devuelve a ella
assert.equal((await como(1,'select buscar_pelea() x'))[0].x, p2);
await srv("select resolver_pelea($1,'a','KO',1,'[]')",[p2]);
await srv("select resolver_pelea($1,'a','KO',1,'[]')",[p2]);
let r = await srv('select nombre, victorias, derrotas, puntos, monedas, rating from peleadores order by nombre');
console.log(r);
assert.equal(r[1].victorias + r[0].victorias, 1);
// compra: una sola vez, y el tope de división manda
await srv("select abonar_compra('t1',$1,100000)",[U(1)]); await srv("select abonar_compra('t1',$1,100000)",[U(1)]);
// al entrar en Amateur hay una mejora abierta; el resto, con las marcas
await como(1,'select mejorar(1)');
await falla(como(1,'select mejorar(1)'), /tope_de_division/);
await srv('update peleadores set marca=3 where usuario=$1',[U(1)]);
for (let i=0;i<3;i++) await como(1,'select mejorar(1)');
await falla(como(1,'select mejorar(1)'), /tope_de_division/);
// nadie buscando: a los 30 s, rival ausente
assert.equal((await como(3,'select buscar_pelea() x'))[0].x, null);
await srv("update cola set desde = now() - interval '31 seconds', visto = now()");
const p3 = (await como(3,'select buscar_pelea() x'))[0].x; assert.ok(p3);
const f3 = (await srv('select b, b_ausente from peleas where id=$1',[p3]))[0];
assert.equal(f3.b_ausente, true);
// al ausente no le cuenta nada: ni puntos, ni monedas, ni la ve
const n = Number((await srv('select nombre from peleadores where id=$1',[f3.b]))[0].nombre.slice(-1));
const antes = (await srv('select * from peleadores where id=$1',[f3.b]))[0];
assert.equal((await como(n,'select id from peleas where id=$1',[p3])).length, 0);
await srv("select resolver_pelea($1,'a','DEC',3,'[]')",[p3]);
assert.deepEqual((await srv('select * from peleadores where id=$1',[f3.b]))[0], antes);
// estilo: una vez por temporada
await como(3,"select cambiar_estilo('bjj')");
await falla(como(3,"select cambiar_estilo('striker')"), /ya_cambiado/);
// combate de ascenso: al llegar a la meta se pelea por subir
const q = (await srv('select id from peleadores limit 1'))[0].id;
const ver = async () => (await srv('select division, puntos, coronas from peleadores where id=$1',[q]))[0];
const pon = (d, p) => srv('update peleadores set division=$2, puntos=$3, descensos=0 where id=$1',[q,d,p]);
const tras = async res => { await srv('select aplicar_resultado($1,$2,false,1000)',[q,res]); const v = await ver(); return [v.division, v.puntos]; };
const marca = async () => (await srv('select marca from peleadores where id=$1',[q]))[0].marca;
await srv('update peleadores set marca=0 where id=$1',[q]);
await pon(1, 190); await tras(1); assert.equal(await marca(), 1);   // 220: primera marca
await tras(-1); await tras(-1); assert.equal(await marca(), 1);      // no se pierde
await pon(1, 790); assert.deepEqual(await tras(1), [1, 800]);   // llegar no sube
assert.deepEqual(await tras(0), [1, 800]);                      // el empate lo repite
assert.deepEqual(await tras(-1), [1, 560]);
await pon(1, 800); assert.deepEqual(await tras(1), [2, 120]);
assert.equal(await marca(), 0);
await pon(7, 900); assert.deepEqual(await tras(1), [7, 930]);   // en Leyenda no hay techo
await srv('select cerrar_temporada()');
assert.deepEqual(await ver(), { division: 6, puntos: 0, coronas: 1 });
await pon(4, 200); await srv('select cerrar_temporada()');      // abajo no se pierde nada
assert.deepEqual(await ver(), { division: 4, puntos: 200, coronas: 1 });
console.log('TODO OK');
