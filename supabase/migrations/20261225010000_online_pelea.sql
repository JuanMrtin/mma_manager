-- BeStar MMA · online: el avance de las peleas y lo que leen las pantallas.

alter table peleas
  add column visto_a timestamptz,
  add column visto_b timestamptz,
  add column maquina_a int,   -- desde qué asalto decide la máquina (se fue)
  add column maquina_b int,
  -- Lo que se usó en cada asalto ya calculado. Las siguientes cuentas parten de
  -- aquí, así que rectificar tarde no cambia un asalto que ya se ha visto.
  add column usadas jsonb not null default '{"a":[],"b":[]}';

create function guardar_asalto(p_pelea uuid, p_asalto int, p_relato jsonb, p_usadas jsonb)
returns void language sql security definer set search_path = public as $$
  update peleas set relato = p_relato, usadas = p_usadas,
    asalto_actual = p_asalto + 1, plazo = now() + interval '75 seconds'
  where id = p_pelea and estado = 'pendiente' and asalto_actual = p_asalto and p_asalto < 3
$$;
drop function siguiente_asalto(uuid, int);

-- Cierra la temporada cuando ha vencido. Lo llama el servidor de vez en cuando.
create function cerrar_si_toca() returns void
language plpgsql security definer set search_path = public as $$
begin
  perform pg_advisory_xact_lock(4802);
  if exists (select 1 from temporadas where activa and acaba <= now()) then
    perform cerrar_temporada();
  end if;
end $$;

-- Nombres: letras, números y poco más, y sin lo evidente.
create function revisar_nombre() returns trigger language plpgsql as $$
begin
  if new.nombre !~ '^[[:alnum:]áéíóúüñÁÉÍÓÚÜÑçãõâêôÇÃÕÂÊÔ ._-]+$'
     or lower(new.nombre) ~ '(put[ao]|mierda|polla|coño|nazi|hitler|fuck|shit|bitch|nigg|caralho|porra|admin|bestar)'
  then raise exception 'nombre_no_valido'; end if;
  return new;
end $$;
create trigger nombre_limpio before insert or update of nombre on peleadores
  for each row execute function revisar_nombre();

-- Borrar la cuenta desde el juego (lo exige Google Play).
create function borrar_cuenta() returns void
language sql security definer set search_path = public as $$
  delete from auth.users where id = auth.uid()
$$;

-- Todo lo de tus pantallas en una sola llamada. null: aún no tienes peleador.

create function clasificacion() returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(f order by f.puntos desc, f.rating desc), '[]') from (
    select r.nombre, r.puntos, r.rating, r.victorias, r.derrotas, r.usuario = auth.uid() as yo
    from peleadores r
    where r.division = (select division from peleadores where usuario = auth.uid())
    order by r.puntos desc, r.rating desc limit 30) f
$$;

-- Las tres últimas peleas de alguien, con la táctica que usó en cada asalto.
-- Las que peleó su copia guardada no cuentan.
create function ultimas_peleas(p uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(u.fila order by u.creada desc), '[]') from (
    select f.creada, jsonb_build_object(
      'contra', case when f.a = p then f.ficha_b->>'nombre' else f.ficha_a->>'nombre' end,
      'resultado', case when f.ganador = 'empate' then 'E'
        when (f.ganador = 'a') = coalesce(f.a = p, false) then 'V' else 'D' end,
      'metodo', f.metodo, 'asalto', f.asalto,
      'tacticas', coalesce((select jsonb_agg(e->>'tactica') from jsonb_array_elements(
         f.usadas -> case when f.a = p then 'a' else 'b' end) e), '[]')) as fila
    from peleas f
    where f.estado = 'resuelta' and (f.a = p or (f.b = p and not f.b_ausente))
    order by f.creada desc limit 5) u
$$;

create function estado_online() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'id', p.id, 'nombre', p.nombre, 'estilo', p.estilo, 'base', p.base,
    'mejoras', coalesce((select jsonb_agg(atributo order by n) from mejoras where peleador = p.id), '[]'),
    'monedas', p.monedas, 'division', p.division, 'coronas', p.coronas, 'marca', p.marca, 'puntos', p.puntos, 'rating', p.rating,
    'ultimas', ultimas_peleas(p.id),
    'victorias', p.victorias, 'derrotas', p.derrotas, 'empates', p.empates,
    'puedeCambiarEstilo', p.estilo_cambiado_en is distinct from t.id,
    'acabaEnSegundos', greatest(0, extract(epoch from t.acaba - now()))::int)
  from peleadores p, temporadas t where p.usuario = auth.uid() and t.activa
$$;

revoke execute on function guardar_asalto(uuid,int,jsonb,jsonb), cerrar_si_toca(),
  revisar_nombre(), borrar_cuenta(), estado_online(), clasificacion(), ultimas_peleas(uuid)
  from public, anon, authenticated;
grant execute on function borrar_cuenta(), estado_online(), clasificacion() to authenticated;
grant execute on function guardar_asalto(uuid,int,jsonb,jsonb), cerrar_si_toca(),
  ultimas_peleas(uuid), ficha(uuid) to service_role;
