// La función "pelea" de Supabase. La llama el móvil cada pocos segundos
// mientras hay una pelea: apunta que sigue ahí, calcula el asalto si toca y
// devuelve lo que puede ver.
import { createClient } from 'npm:@supabase/supabase-js@2';
import './motor.js';
import { avanzar } from './logica.js';

const db = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
  { auth: { persistSession: false } },
);
const motor = (globalThis as unknown as { beStarPelea: (s: string) => string }).beStarPelea;

const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, apikey, content-type',
};
const json = (cuerpo: unknown, status = 200) =>
  new Response(JSON.stringify(cuerpo), {
    status,
    headers: { ...cors, 'Content-Type': 'application/json' },
  });

/// Lo que se puede saber de alguien por su ficha: nunca sus números.
function cartel(f: Record<string, unknown>) {
  const { atributos: _, ...resto } = f;
  return resto;
}

async function mover(id: string) {
  const { data: pelea } = await db.from('peleas').select('*').eq('id', id).maybeSingle();
  if (!pelea || pelea.estado !== 'pendiente') return;
  const { data: decisiones } = await db.from('decisiones').select('*').eq('pelea', id);
  const paso = avanzar({ pelea, decisiones: decisiones ?? [], ahora: Date.now(), motor });
  if (!paso) return;
  await db.from('peleas')
    .update({ maquina_a: paso.maquina_a, maquina_b: paso.maquina_b })
    .eq('id', id).eq('estado', 'pendiente');
  if (paso.fin) {
    // Primero las tácticas usadas: son lo que verá el próximo rival.
    await db.from('peleas').update({ usadas: paso.usadas }).eq('id', id).eq('estado', 'pendiente');
    await db.rpc('resolver_pelea', {
      p_pelea: id,
      p_ganador: paso.fin.ganador,
      p_metodo: paso.fin.metodo,
      p_asalto: paso.fin.asalto,
      p_relato: paso.relato,
    });
  } else {
    await db.rpc('guardar_asalto', {
      p_pelea: id,
      p_asalto: paso.asalto,
      p_relato: paso.relato,
      p_usadas: paso.usadas,
    });
  }
}

/// Remata peleas que han dejado colgadas los dos, y cierra la temporada.
async function limpiar() {
  await db.rpc('cerrar_si_toca');
  const hace = new Date(Date.now() - 120_000).toISOString();
  const { data } = await db.from('peleas').select('id')
    .eq('estado', 'pendiente').lt('plazo', hace).limit(3);
  for (const f of data ?? []) await mover(f.id);
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  const token = req.headers.get('Authorization')?.replace('Bearer ', '') ?? '';
  const { data: { user } } = await db.auth.getUser(token);
  if (!user) return json({ error: 'sin_sesion' }, 401);
  const { pelea: id } = await req.json().catch(() => ({}));
  const { data: yo } = await db.from('peleadores').select('id').eq('usuario', user.id).maybeSingle();
  if (!yo || typeof id !== 'string') return json({ error: 'sin_peleador' }, 400);

  const { data: fila } = await db.from('peleas').select('a,b,b_ausente').eq('id', id).maybeSingle();
  const lado = fila?.a === yo.id ? 'a' : fila?.b === yo.id && !fila.b_ausente ? 'b' : null;
  if (!lado) return json({ error: 'no_es_tu_pelea' }, 403);

  await db.from('peleas').update({ [`visto_${lado}`]: new Date().toISOString() }).eq('id', id);
  await mover(id);
  await limpiar();

  const { data: p } = await db.from('peleas').select('*').eq('id', id).single();
  const rival = lado === 'a' ? p.b : p.a;
  const suya = lado === 'a' ? p.ficha_b : p.ficha_a;
  const mia = lado === 'a' ? p.ficha_a : p.ficha_b;
  const { data: ultimas } = rival
    ? await db.rpc('ultimas_peleas', { p: rival })
    : { data: [] };
  const { data: elegido } = await db.from('decisiones').select('asalto')
    .eq('pelea', id).eq('lado', lado).eq('asalto', p.asalto_actual);
  // De las fichas solo salen el nombre y el estilo: los números del rival, no.
  return json({
    lado,
    estado: p.estado,
    asaltoActual: p.asalto_actual,
    quedanMs: Math.max(0, Date.parse(p.plazo) - Date.now()),
    elegido: (elegido?.length ?? 0) > 0,
    tipo: p.tipo,
    revancha: lado === 'a' ? p.revancha_a : p.revancha_b,
    yo: cartel(mia),
    rival: { ...cartel(suya), ultimas: (ultimas ?? []).slice(0, 3) },
    relato: p.relato,
    ganador: p.ganador,
    metodo: p.metodo,
    asalto: p.asalto,
  });
});
