// Qué le toca a una pelea ahora mismo. Sin base de datos ni red: entra la fila,
// las decisiones y la hora, y sale lo que hay que guardar (o null: a esperar).

// Sin dar señales tanto tiempo, la máquina sigue por él (y la pelea le cuenta).
export const AUSENTE_MS = 90_000;

export function avanzar({ pelea, decisiones, ahora, motor }) {
  if (pelea.estado !== 'pendiente') return null;
  const n = pelea.asalto_actual;
  const plazo = Date.parse(pelea.plazo);
  const maquina = { a: pelea.maquina_a ?? null, b: pelea.maquina_b ?? null };
  if (pelea.b_ausente) maquina.b = 1;
  for (const lado of ['a', 'b']) {
    const visto = Date.parse(pelea[`visto_${lado}`] ?? pelea.creada);
    if (maquina[lado] === null && ahora - visto > AUSENTE_MS) maquina[lado] = n;
  }
  const de = (lado) => decisiones.find((d) => d.asalto === n && d.lado === lado);
  const listo = ['a', 'b'].every((l) => maquina[l] !== null || de(l));
  // Con la máquina en los dos lados no hay a quién esperar.
  if (!listo && ahora < plazo) return null;

  const usadas = {};
  for (const lado of ['a', 'b']) {
    const previas = pelea.usadas?.[lado] ?? [];
    const suya = de(lado);
    const nueva = suya ? { tactica: suya.tactica, consejo: suya.consejo } : (previas[n - 2] ?? null);
    usadas[lado] = [...Array.from({ length: n - 1 }, (_, i) => previas[i] ?? null), nueva];
  }
  const relato = JSON.parse(motor(JSON.stringify({
    a: pelea.ficha_a,
    b: pelea.ficha_b,
    semilla: Number(pelea.semilla),
    ladoA: { elecciones: usadas.a, maquinaDesde: maquina.a },
    ladoB: { elecciones: usadas.b, maquinaDesde: maquina.b },
    hasta: n,
  })));
  const r = relato.resultado;
  return {
    asalto: n,
    relato,
    usadas,
    maquina_a: maquina.a,
    maquina_b: pelea.b_ausente ? null : maquina.b,
    fin: r.terminada || n === 3
      ? { ganador: r.ganador, metodo: r.metodo, asalto: r.asalto }
      : null,
  };
}
