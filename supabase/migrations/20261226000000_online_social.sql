-- BeStar MMA · online: rachas, revancha, misiones, salón de campeones,
-- personalización, retar a un amigo y repeticiones compartidas.

alter table peleas
  -- liga: la de siempre. reto: entre amigos, sin premio. guerra: entre gimnasios.
  add column tipo text not null default 'liga' check (tipo in ('liga','reto','guerra')),
  add column revancha_a boolean not null default false,  -- a perdió la última contra b
  add column revancha_b boolean not null default false,
  add column codigo text unique;                         -- para compartir la repetición

alter table peleadores
  add column racha int not null default 0,
  add column mejor_racha int not null default 0,
  add column apodo text not null default '' check (char_length(apodo) <= 16),
  add column titulo text not null default 'novato',
  add column calzon int not null default 0 check (calzon between 0 and 7),
  add column entrada int not null default 0 check (entrada between 0 and 3),
  add column codigo_amigo text unique,
  add column reto_visto timestamptz;                     -- esperando a un amigo

create table campeones (
  temporada int not null references temporadas(id),
  puesto int not null,
  peleador uuid references peleadores(id) on delete set null,
  nombre text not null, apodo text not null default '',
  division int not null, puntos int not null,
  victorias int not null, derrotas int not null,
  primary key (temporada, puesto)
);

create table misiones_cobradas (
  peleador uuid not null references peleadores(id) on delete cascade,
  semana date not null,
  mision int not null,
  primary key (peleador, semana, mision)
);

do $$ declare t text; begin
  foreach t in array array['campeones','misiones_cobradas'] loop
    execute format('alter table %I enable row level security', t);
    execute format('revoke all on %I from anon, authenticated', t);
    execute format('grant all on %I to service_role', t);
  end loop;
end $$;

-- ── Nombres ────────────────────────────────────────────────────────
-- La misma vara para nombres, apodos y gimnasios.
create function texto_limpio(t text) returns boolean language sql immutable as $$
  select t ~ '^[[:alnum:]áéíóúüñÁÉÍÓÚÜÑçãõâêôÇÃÕÂÊÔ ._-]*$'
     and lower(t) !~ '(put[ao]|mierda|polla|coño|nazi|hitler|fuck|shit|bitch|nigg|caralho|porra|admin|bestar)'
$$;

create function codigo_nuevo() returns text language sql volatile as $$
  select string_agg(substr('ABCDEFGHJKMNPQRSTUVWXYZ23456789', 1 + floor(random() * 31)::int, 1), '')
  from generate_series(1, 6)
$$;

-- ── Personalización ────────────────────────────────────────────────
-- Los títulos se ganan; aquí, cuáles puede lucir cada uno.
create function titulos_de(p_id uuid) returns text[]
language sql stable security definer set search_path = public as $$
  with mias as (
    select f.metodo from peleas f
    where f.estado = 'resuelta' and f.tipo <> 'reto'
      and ((f.a = p_id and f.ganador = 'a') or (f.b = p_id and not f.b_ausente and f.ganador = 'b'))
  )
  select array_remove(array[
    'novato',
    case when (select count(*) from mias where metodo like '%KO%') >= 10 then 'noqueador' end,
    case when (select count(*) from mias where metodo = 'SUB') >= 10 then 'sumisionador' end,
    case when p.mejor_racha >= 5 then 'imparable' end,
    case when p.victorias + p.derrotas + p.empates >= 50 then 'veterano' end,
    case when p.division >= 5 then 'mundialista' end,
    case when p.coronas > 0 or exists (select 1 from campeones c where c.puesto = 1 and c.peleador = p.id)
         then 'campeon' end
  ], null)
  from peleadores p where p.id = p_id
$$;

-- Colores de pantalón: cuatro libres; los demás, al llegar a su división.
create function division_del_calzon(c int) returns int language sql immutable as $$
  select (array[1,1,1,1,3,4,5,7])[c + 1]
$$;

create function personalizar(p_apodo text, p_titulo text, p_calzon int, p_entrada int) returns void
language plpgsql security definer set search_path = public as $$
declare p peleadores := mi_peleador(); a text := btrim(coalesce(p_apodo, ''));
begin
  if not texto_limpio(a) or char_length(a) > 16 then raise exception 'nombre_no_valido'; end if;
  if not (p_titulo = any(titulos_de(p.id))) then raise exception 'titulo_no_ganado'; end if;
  if p_calzon not between 0 and 7 or p.division < division_del_calzon(p_calzon)
  then raise exception 'color_bloqueado'; end if;
  update peleadores set apodo = a, titulo = p_titulo, calzon = p_calzon, entrada = p_entrada where id = p.id;
end $$;

create or replace function ficha(p_id uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('nombre', p.nombre, 'estilo', p.estilo,
    'apodo', p.apodo, 'titulo', p.titulo, 'calzon', p.calzon, 'entrada', p.entrada,
    'atributos', (select jsonb_agg(p.base[i] + (
       select count(*) from mejoras m
       where m.peleador = p.id and m.atributo = i and m.n <= d.tope - 483 + p.marca) order by i)
     from generate_series(1,8) i))
  from peleadores p join divisiones d on d.id = p.division where p.id = p_id
$$;

-- ── Emparejamiento (con revancha) ──────────────────────────────────
create function perdio_la_ultima(p uuid, r uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((
    select (f.a = p and f.ganador = 'b') or (f.b = p and f.ganador = 'a')
    from peleas f
    where f.tipo = 'liga' and f.estado = 'resuelta'
      and ((f.a = p and f.b = r) or (f.b = p and f.a = r and not f.b_ausente))
    order by f.creada desc limit 1), false)
$$;

create or replace function buscar_pelea() returns uuid
language plpgsql security definer set search_path = public as $$
declare p peleadores; t int; yo cola; rival uuid; ausente boolean := false; v uuid;
begin
  perform pg_advisory_xact_lock(4801);   -- un emparejamiento cada vez
  p := mi_peleador();
  select id into t from temporadas where activa;
  if t is null then raise exception 'sin_temporada'; end if;

  -- ¿Tienes una pelea a medias, o te han emparejado mientras esperabas?
  select f.id into v from peleas f
    where (f.a = p.id or (f.b = p.id and not f.b_ausente))
      and (f.estado = 'pendiente'
        or (f.tipo = 'liga' and f.creada >= (select desde from cola where peleador = p.id)))
    order by f.creada desc limit 1;
  if v is not null then delete from cola where peleador = p.id; return v; end if;

  insert into cola (peleador) values (p.id)
    on conflict (peleador) do update set
      desde = case when cola.visto < now() - interval '10 seconds' then now() else cola.desde end,
      visto = now()
    returning * into yo;

  select r.id into rival from cola c join peleadores r on r.id = c.peleador
    where r.id <> p.id and r.division = p.division
      and c.visto > now() - interval '10 seconds'
      -- Como mucho 3 al día entre los mismos dos: nada de regalarse victorias.
      and (select count(*) from peleas f where f.creada > now() - interval '1 day' and f.tipo = 'liga'
           and ((f.a = p.id and f.b = r.id) or (f.a = r.id and f.b = p.id))) < 3
      and abs(r.rating - p.rating) <= 100 + 10 * extract(epoch from now() - yo.desde)
    order by abs(r.rating - p.rating) limit 1;

  if rival is null and now() - yo.desde >= interval '30 seconds' then
    select r.id into rival from peleadores r
      where r.id <> p.id and r.division = p.division
        and not exists (select 1 from peleas f where f.a = p.id and f.b = r.id and f.tipo = 'liga'
                        and f.creada > now() - interval '1 day')
      order by abs(r.rating - p.rating), random() limit 1;
    ausente := rival is not null;
  end if;
  if rival is null then return null; end if;

  insert into peleas (temporada, a, b, b_ausente, semilla, ficha_a, ficha_b, revancha_a, revancha_b)
  values (t, p.id, rival, ausente, floor(random() * 2147483647)::bigint,
          ficha(p.id), ficha(rival), perdio_la_ultima(p.id, rival), perdio_la_ultima(rival, p.id))
  returning id into v;
  delete from cola where peleador = p.id;   -- la del rival la recoge él
  if not ausente then
    update cola set visto = now() - interval '1 minute' where peleador = rival;
  end if;
  return v;
end $$;

-- ── Resultado (con racha y revancha) ───────────────────────────────
drop function aplicar_resultado(uuid, int, boolean, int);
create function aplicar_resultado(p uuid, res int, extra boolean, rival_rating int, revancha boolean default false)
returns void language plpgsql security definer set search_path = public as $$
declare q peleadores; d divisiones; esperado numeric; premio int; hoy int; antes int; llega int; suma int;
begin
  select * into q from peleadores where id = p for update;
  if q.id is null then return; end if;
  esperado := 1 / (1 + power(10, (rival_rating - q.rating) / 400.0));
  -- Monedas: completas en las 8 primeras peleas de la semana, luego un 25 %.
  select count(*) into hoy from peleas where (a = p or (b = p and not b_ausente))
    and tipo = 'liga' and estado = 'resuelta' and creada >= date_trunc('week', now());
  -- Ganar 60, empatar 50, perder 40 (antes el empate y la derrota iban al revés).
  premio := case res when 1 then 60 when 0 then 50 else 40 end;
  if hoy > 8 then premio := premio / 4; end if;
  q.rating := q.rating + round(32 * ((res + 1) / 2.0 - esperado));
  -- La racha: a la tercera seguida, cada victoria suma algo más.
  if res = 1 then q.racha := q.racha + 1; elsif res = -1 then q.racha := 0; end if;
  q.mejor_racha := greatest(q.mejor_racha, q.racha);
  select * into d from divisiones where id = q.division;
  antes := q.division;
  if q.puntos >= d.meta then
    -- Combate de ascenso: ganar sube (y empiezas con un 10 % de la meta nueva),
    -- perder te deja en el 70 % y el empate lo repite. En Leyenda meta es nula.
    if res = 1 then
      q.division := q.division + 1; q.descensos := 0;
      select coalesce(meta / 10, 50) into q.puntos from divisiones where id = q.division;
    elsif res = -1 then q.puntos := d.meta * 7 / 10; end if;
  else
    suma := 30 + case when extra then 5 else 0 end
               + case when q.racha >= 3 then 5 else 0 end
               + case when revancha then 10 else 0 end;
    q.puntos := q.puntos + case res when 1 then suma when -1 then -d.pierde else 0 end;
    if res = 1 then q.descensos := 0; end if;
    -- En Leyenda no hay techo: los puntos ordenan la tabla.
    if q.puntos >= d.meta then q.puntos := d.meta;
    elsif q.puntos < 0 then
      q.puntos := 0; q.descensos := q.descensos + 1;
      if q.descensos >= 2 and q.division > 1 then
        q.division := q.division - 1; q.descensos := 0;
        select meta * 6 / 10 into q.puntos from divisiones where id = q.division;
      end if;
    end if;
  end if;
  -- Las marcas: cada cuarto de la meta (en Leyenda, cada 300 puntos).
  if q.division > antes then q.marca := 0;
  elsif q.division < antes then q.marca := 3;
  else
    select least(3, case when meta is null then q.puntos / 300 else q.puntos * 4 / meta end)
      into llega from divisiones where id = q.division;
    q.marca := greatest(q.marca, llega);
  end if;
  update peleadores set rating = q.rating, puntos = q.puntos, division = q.division, marca = q.marca,
    descensos = q.descensos, racha = q.racha, mejor_racha = q.mejor_racha, monedas = monedas + premio,
    victorias = victorias + (res = 1)::int, derrotas = derrotas + (res = -1)::int,
    empates = empates + (res = 0)::int
  where id = p;
end $$;

create or replace function resolver_pelea(p_pelea uuid, p_ganador text, p_metodo text, p_asalto int, p_relato jsonb)
returns void language plpgsql security definer set search_path = public as $$
declare f peleas; ra int; rb int; res int; antes boolean;
begin
  update peleas set estado = 'resuelta', ganador = p_ganador, metodo = p_metodo,
    asalto = p_asalto, relato = p_relato
  where id = p_pelea and estado = 'pendiente' returning * into f;
  if f.id is null then return; end if;   -- ya resuelta: no se cobra dos veces
  if f.tipo <> 'liga' then return; end if;  -- el reto no da nada; la guerra, aparte
  select rating into ra from peleadores where id = f.a;
  select rating into rb from peleadores where id = f.b;
  res := case p_ganador when 'a' then 1 when 'b' then -1 else 0 end;
  antes := p_metodo not in ('DEC', 'DRAW');
  perform aplicar_resultado(f.a, res, antes, coalesce(rb, 1000), f.revancha_a);
  if not f.b_ausente then
    perform aplicar_resultado(f.b, -res, antes, coalesce(ra, 1000), f.revancha_b);
  end if;
end $$;

-- ── Misiones de la semana ──────────────────────────────────────────
create function catalogo_de_misiones()
returns table (n int, tipo text, meta int, premio int) language sql immutable as $$
  values (0,'ganar',5,120), (1,'antes',2,100), (2,'pelear',10,100), (3,'sumision',1,80),
         (4,'ko',2,100), (5,'puntos',2,80), (6,'guerra',2,100), (7,'racha',3,120)
$$;

-- Tres cada semana, las mismas para todos.
create function misiones_de(p_id uuid, p_semana date) returns jsonb
language sql stable security definer set search_path = public as $$
  with s as (select (p_semana - date '2024-01-01') / 7 as k),
  mias as (
    select f.tipo, f.metodo, f.creada,
      case when f.ganador = 'empate' then 0
           when (f.ganador = 'a') = coalesce(f.a = p_id, false) then 1 else -1 end as res
    from peleas f
    where f.estado = 'resuelta' and f.tipo <> 'reto'
      and (f.a = p_id or (f.b = p_id and not f.b_ausente))
      and f.creada >= p_semana and f.creada < p_semana + 7
  ),
  -- La racha más larga de la semana: victorias seguidas sin una derrota.
  grupos as (
    select res, sum((res <> 1)::int) over (order by creada) as g from mias where tipo = 'liga'
  )
  select jsonb_agg(jsonb_build_object(
    'n', c.n, 'tipo', c.tipo, 'meta', c.meta, 'premio', c.premio,
    'hecho', least(c.meta, case c.tipo
      when 'ganar' then (select count(*) from mias where res = 1)
      when 'antes' then (select count(*) from mias where res = 1 and metodo not in ('DEC','DRAW'))
      when 'pelear' then (select count(*) from mias where tipo = 'liga')
      when 'sumision' then (select count(*) from mias where res = 1 and metodo = 'SUB')
      when 'ko' then (select count(*) from mias where res = 1 and metodo like '%KO%')
      when 'puntos' then (select count(*) from mias where res = 1 and metodo = 'DEC')
      when 'guerra' then (select count(*) from mias where tipo = 'guerra')
      else (select coalesce(max(n), 0) from
             (select count(*) filter (where res = 1) as n from grupos group by g) r)
    end),
    'cobrada', exists (select 1 from misiones_cobradas m
      where m.peleador = p_id and m.semana = p_semana and m.mision = c.n)
  ) order by c.n)
  from catalogo_de_misiones() c, s
  where c.n in (s.k % 8, (s.k + 3) % 8, (s.k + 5) % 8)
$$;

create function misiones() returns jsonb
language sql stable security definer set search_path = public as $$
  select misiones_de(p.id, date_trunc('week', now())::date) from peleadores p where p.usuario = auth.uid()
$$;

create function cobrar_mision(p_mision int) returns int
language plpgsql security definer set search_path = public as $$
declare p peleadores := mi_peleador(); s date := date_trunc('week', now())::date; m jsonb;
begin
  select x into m from jsonb_array_elements(misiones_de(p.id, s)) x where (x->>'n')::int = p_mision;
  if m is null then raise exception 'mision_no_disponible'; end if;
  if (m->>'hecho')::int < (m->>'meta')::int then raise exception 'mision_sin_acabar'; end if;
  insert into misiones_cobradas values (p.id, s, p_mision) on conflict do nothing;
  if not found then raise exception 'ya_cobrada'; end if;
  update peleadores set monedas = monedas + (m->>'premio')::int where id = p.id;
  return (m->>'premio')::int;
end $$;

-- ── Retar a un amigo ───────────────────────────────────────────────
create function mi_codigo() returns text
language plpgsql security definer set search_path = public as $$
declare p peleadores := mi_peleador(); c text := p.codigo_amigo;
begin
  while c is null loop
    begin
      update peleadores set codigo_amigo = codigo_nuevo() where id = p.id returning codigo_amigo into c;
    exception when unique_violation then c := null;
    end;
  end loop;
  return c;
end $$;

-- Mientras tienes abierta la pantalla del reto: si tu amigo entra, peleáis en vivo.
create function esperar_reto() returns uuid
language plpgsql security definer set search_path = public as $$
declare p peleadores := mi_peleador(); v uuid;
begin
  update peleadores set reto_visto = now() where id = p.id;
  select id into v from peleas where b = p.id and tipo = 'reto' and not b_ausente
    and estado = 'pendiente' order by creada desc limit 1;
  return v;
end $$;

-- Si te está esperando, en vivo; si no, contra su peleador guardado. Sin premio.
create function retar(p_codigo text) returns uuid
language plpgsql security definer set search_path = public as $$
declare p peleadores := mi_peleador(); r peleadores; v uuid; t int; vivo boolean;
begin
  select * into r from peleadores where codigo_amigo = upper(btrim(p_codigo));
  if r.id is null then raise exception 'codigo_no_existe'; end if;
  if r.id = p.id then raise exception 'eres_tu'; end if;
  select id into v from peleas where a = p.id and estado = 'pendiente' limit 1;
  if v is not null then raise exception 'pelea_pendiente'; end if;
  select id into t from temporadas where activa;
  vivo := coalesce(r.reto_visto > now() - interval '10 seconds', false);
  insert into peleas (temporada, a, b, b_ausente, semilla, ficha_a, ficha_b, tipo)
  values (t, p.id, r.id, not vivo, floor(random() * 2147483647)::bigint, ficha(p.id), ficha(r.id), 'reto')
  returning id into v;
  update peleadores set reto_visto = null where id = r.id;
  return v;
end $$;

-- ── Repeticiones ───────────────────────────────────────────────────
create function compartir(p_pelea uuid) returns text
language plpgsql security definer set search_path = public as $$
declare p peleadores := mi_peleador(); f peleas; c text;
begin
  select * into f from peleas where id = p_pelea
    and (a = p.id or (b = p.id and not b_ausente)) for update;
  if f.id is null or f.estado <> 'resuelta' then raise exception 'no_es_tu_pelea'; end if;
  c := f.codigo;
  while c is null loop
    begin
      update peleas set codigo = codigo_nuevo() where id = f.id returning codigo into c;
    exception when unique_violation then c := null;
    end;
  end loop;
  return c;
end $$;

-- Cualquiera con el código la ve: nombres, final y la pelea; ni fichas ni semilla.
create function repeticion(p_codigo text) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'a', (f.ficha_a - 'atributos'), 'b', (f.ficha_b - 'atributos'),
    'ganador', f.ganador, 'metodo', f.metodo, 'asalto', f.asalto, 'relato', f.relato)
  from peleas f where f.codigo = upper(btrim(p_codigo)) and f.estado = 'resuelta'
$$;

-- ── Salón de campeones ─────────────────────────────────────────────
create or replace function cerrar_temporada() returns void
language plpgsql security definer set search_path = public as $$
declare t int;
begin
  select id into t from temporadas where activa;
  -- Los diez mejores quedan en el salón antes de que nada cambie.
  insert into campeones
    select t, row_number() over (order by division desc, puntos desc, rating desc),
      id, nombre, apodo, division, puntos, victorias, derrotas
    from peleadores where victorias + derrotas + empates > 0
    order by division desc, puntos desc, rating desc limit 10;
  update temporadas set activa = false where activa;
  -- La corona: el 10 % mejor de Leyenda (por puntos y, a igualdad, por nivel).
  update peleadores set coronas = coronas + 1 where id in (
    select id from peleadores where division = 7
    order by puntos desc, rating desc
    limit (select ceil(count(*) / 10.0)::int from peleadores where division = 7));
  -- Hasta Continental no se pierde nada; de Mundial hacia arriba se baja una.
  update peleadores set
    puntos = case when division >= 5 then 0 else puntos end,
    descensos = case when division >= 5 then 0 else descensos end,
    division = case when division >= 5 then division - 1 else division end,
    marca = case when division >= 5 then 3 else marca end,
    rating = 1000 + round((rating - 1000) * 0.75);
  delete from cola;
  insert into temporadas default values;
end $$;

create function salon() returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(s order by s.temporada desc), '[]') from (
    select c.temporada, jsonb_agg(jsonb_build_object('puesto', puesto, 'nombre', nombre, 'apodo', apodo,
      'division', division, 'puntos', puntos, 'victorias', victorias, 'derrotas', derrotas)
      order by puesto) as filas
    from campeones c group by c.temporada order by c.temporada desc limit 6) s
$$;

create or replace function estado_online() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'id', p.id, 'nombre', p.nombre, 'estilo', p.estilo, 'base', p.base,
    'mejoras', coalesce((select jsonb_agg(atributo order by n) from mejoras where peleador = p.id), '[]'),
    'monedas', p.monedas, 'division', p.division, 'coronas', p.coronas, 'marca', p.marca, 'puntos', p.puntos, 'rating', p.rating,
    'ultimas', ultimas_peleas(p.id),
    'victorias', p.victorias, 'derrotas', p.derrotas, 'empates', p.empates,
    'racha', p.racha, 'apodo', p.apodo, 'titulo', p.titulo, 'calzon', p.calzon, 'entrada', p.entrada,
    'titulos', to_jsonb(titulos_de(p.id)),
    'misiones', misiones_de(p.id, date_trunc('week', now())::date),
    'puedeCambiarEstilo', p.estilo_cambiado_en is distinct from t.id,
    'acabaEnSegundos', greatest(0, extract(epoch from t.acaba - now()))::int)
  from peleadores p, temporadas t where p.usuario = auth.uid() and t.activa
$$;

revoke execute on function texto_limpio(text), codigo_nuevo(), titulos_de(uuid), division_del_calzon(int),
  personalizar(text,text,int,int), perdio_la_ultima(uuid,uuid), aplicar_resultado(uuid,int,boolean,int,boolean),
  catalogo_de_misiones(), misiones_de(uuid,date), misiones(), cobrar_mision(int), mi_codigo(), esperar_reto(),
  retar(text), compartir(uuid), repeticion(text), salon() from public, anon, authenticated;
grant execute on function personalizar(text,text,int,int), misiones(), cobrar_mision(int), mi_codigo(),
  esperar_reto(), retar(text), compartir(uuid), repeticion(text), salon() to authenticated;
grant execute on all functions in schema public to service_role;
-- El nombre del peleador pasa por la misma vara (lo llama el disparador).
grant execute on function texto_limpio(text) to authenticated;

-- Para la llamada diaria que evita que el plan gratis se pause por no usarse.
create or replace function latido() returns timestamptz
language sql stable security definer set search_path = public as $$ select now() $$;
revoke all on function latido() from public;
grant execute on function latido() to anon, authenticated;
