-- BeStar MMA · online: gimnasios de hasta 30 y guerras entre gimnasios.
--
-- Una guerra es de 10, 20 o 30 por lado y dura 24 horas. Cada uno tiene dos
-- ataques contra peleadores distintos del otro gimnasio (pelea su copia
-- guardada). De cada defensor cuenta el mejor ataque: 3 estrellas si le
-- acabas antes del límite, 2 si le ganas a los puntos, 1 si empatas.
-- Los huecos se rellenan con sparrings, y si no hay un gimnasio igual
-- esperando, a los 30 segundos se pelea contra un gimnasio bot.

create table gimnasios (
  id uuid primary key default gen_random_uuid(),
  nombre text not null check (char_length(nombre) between 3 and 20),
  insignia int not null default 0 check (insignia between 0 and 11),
  bot boolean not null default false,
  lider uuid references peleadores(id) on delete set null,
  trofeos int not null default 0 check (trofeos >= 0),
  ganadas int not null default 0,
  perdidas int not null default 0,
  creado timestamptz not null default now()
);
create unique index gimnasio_unico on gimnasios (lower(nombre));

alter table peleadores
  add column gimnasio uuid references gimnasios(id) on delete set null,
  add column en_gimnasio_desde timestamptz;
create index del_gimnasio on peleadores (gimnasio);

create table guerras (
  id uuid primary key default gen_random_uuid(),
  tamano int not null check (tamano in (10, 20, 30)),
  gim_a uuid not null references gimnasios(id) on delete cascade,
  gim_b uuid references gimnasios(id) on delete cascade,
  estado text not null default 'buscando' check (estado in ('buscando','en_curso','acabada')),
  fuerza numeric not null default 0,       -- media de atributos de A, para emparejar
  creada timestamptz not null default now(),
  empieza timestamptz,
  acaba timestamptz,
  estrellas_a int not null default 0,
  estrellas_b int not null default 0,
  ganador text check (ganador in ('a','b','empate'))
);
create index guerras_de_a on guerras (gim_a, creada desc);
create index guerras_de_b on guerras (gim_b, creada desc);

create table guerra_miembros (
  guerra uuid not null references guerras(id) on delete cascade,
  lado text not null check (lado in ('a','b')),
  pos int not null,
  peleador uuid references peleadores(id) on delete set null,  -- null: sparring o bot
  nombre text not null,
  ficha jsonb not null,
  bot boolean not null default false,
  primary key (guerra, lado, pos)
);

create table guerra_ataques (
  id uuid primary key default gen_random_uuid(),
  guerra uuid not null references guerras(id) on delete cascade,
  lado text not null check (lado in ('a','b')),
  atacante int not null,
  defensor int,                  -- el de un bot se decide al atacar
  estrellas int check (estrellas between 0 and 3),
  pelea uuid references peleas(id) on delete set null,
  programado timestamptz,        -- solo bots y sparrings
  creada timestamptz not null default now()
);
create index ataques_de on guerra_ataques (guerra);

do $$ declare t text; begin
  foreach t in array array['gimnasios','guerras','guerra_miembros','guerra_ataques'] loop
    execute format('alter table %I enable row level security', t);
    execute format('revoke all on %I from anon, authenticated', t);
    execute format('grant all on %I to service_role', t);
  end loop;
end $$;

create table campeones_de_gimnasio (
  temporada int not null references temporadas(id),
  puesto int not null,
  nombre text not null,
  insignia int not null,
  trofeos int not null,
  primary key (temporada, puesto)
);
alter table campeones_de_gimnasio enable row level security;
revoke all on campeones_de_gimnasio from anon, authenticated;
grant all on campeones_de_gimnasio to service_role;

-- ── Ser de un gimnasio ─────────────────────────────────────────────
create function crear_gimnasio(p_nombre text, p_insignia int) returns uuid
language plpgsql security definer set search_path = public as $$
declare p peleadores := mi_peleador(); v uuid; n text := btrim(p_nombre);
begin
  if p.gimnasio is not null then raise exception 'ya_tienes_gimnasio'; end if;
  if not texto_limpio(n) or char_length(n) not between 3 and 20 then raise exception 'nombre_no_valido'; end if;
  begin
    insert into gimnasios (nombre, insignia, lider) values (n, p_insignia, p.id) returning id into v;
  exception when unique_violation then raise exception 'nombre_repetido';
  end;
  update peleadores set gimnasio = v, en_gimnasio_desde = now() where id = p.id;
  return v;
end $$;

create function unirse_gimnasio(p_gimnasio uuid) returns void
language plpgsql security definer set search_path = public as $$
declare p peleadores;
begin
  perform pg_advisory_xact_lock(4804);   -- nunca 31
  p := mi_peleador();
  if p.gimnasio is not null then raise exception 'ya_tienes_gimnasio'; end if;
  if not exists (select 1 from gimnasios where id = p_gimnasio and not bot) then raise exception 'gimnasio_no_existe'; end if;
  if (select count(*) from peleadores where gimnasio = p_gimnasio) >= 30 then raise exception 'gimnasio_lleno'; end if;
  update peleadores set gimnasio = p_gimnasio, en_gimnasio_desde = now() where id = p.id;
end $$;

-- Si falta el líder, el más antiguo; si no queda nadie, el gimnasio se cierra.
create function ordenar_gimnasio(p_gimnasio uuid) returns void
language plpgsql security definer set search_path = public as $$
declare v uuid;
begin
  if p_gimnasio is null then return; end if;
  select id into v from peleadores where gimnasio = p_gimnasio order by en_gimnasio_desde, id limit 1;
  if v is null then
    delete from gimnasios where id = p_gimnasio and not bot;
  else
    update gimnasios set lider = v where id = p_gimnasio
      and (lider is null or lider not in (select id from peleadores where gimnasio = p_gimnasio));
  end if;
end $$;

create function salir_gimnasio() returns void
language plpgsql security definer set search_path = public as $$
declare p peleadores := mi_peleador();
begin
  update peleadores set gimnasio = null, en_gimnasio_desde = null where id = p.id;
  perform ordenar_gimnasio(p.gimnasio);
end $$;

create function expulsar(p_peleador uuid) returns void
language plpgsql security definer set search_path = public as $$
declare p peleadores := mi_peleador();
begin
  if p_peleador = p.id or not exists (select 1 from gimnasios where id = p.gimnasio and lider = p.id)
  then raise exception 'no_eres_el_lider'; end if;
  update peleadores set gimnasio = null, en_gimnasio_desde = null where id = p_peleador and gimnasio = p.gimnasio;
end $$;

create function buscar_gimnasios(p_texto text default '') returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(x order by x.trofeos desc, x.miembros desc), '[]') from (
    select g.id, g.nombre, g.insignia, g.trofeos,
      (select count(*) from peleadores p where p.gimnasio = g.id) as miembros
    from gimnasios g
    where not g.bot and position(lower(btrim(p_texto)) in lower(g.nombre)) > 0
    order by g.trofeos desc limit 30) x
$$;

-- ── La guerra ──────────────────────────────────────────────────────
create function media_de(f jsonb) returns numeric language sql immutable as $$
  select avg(v::numeric) * 8 from jsonb_array_elements_text(f->'atributos') v
$$;

-- Nombres y fichas inventados para sparrings y bots, alrededor de un total.
create function ficha_bot(p_total numeric, p_nombre text) returns jsonb
language plpgsql volatile as $$
declare a int[] := array_fill(floor(p_total / 8)::int, array[8]); i int; j int; k int;
begin
  for k in 1 .. greatest(0, round(p_total)::int - 8 * floor(p_total / 8)::int) loop
    a[1 + (k % 8)] := a[1 + (k % 8)] + 1;
  end loop;
  -- Se mueve el reparto sin cambiar el total: nadie es plano.
  for k in 1 .. 30 loop
    i := 1 + floor(random() * 8)::int; j := 1 + floor(random() * 8)::int;
    if i <> j and a[i] < 85 and a[j] > 48 then a[i] := a[i] + 1; a[j] := a[j] - 1; end if;
  end loop;
  return jsonb_build_object('nombre', p_nombre,
    'estilo', (array['completo','striker','kickboxer','wrestler','grappler','bjj'])[1 + floor(random() * 6)::int],
    'atributos', to_jsonb(a));
end $$;

create function nombre_bot(n int) returns text language sql immutable as $$
  select (array['Toro','Iván','Nico','Bruno','Rafa','Dani','Leo','Marco','Saúl','Pablo','Hugo','Teo','Gael','Adri',
                'Izan','Mario','Lucas','Álex','Javi','Óscar','Kike','Raúl','Unai','Aitor','Diego','Joel','Erik','Samu',
                'Ciro','Enzo','Noel','Rubén'])[1 + n % 32]
    || ' ' ||
         (array['Vega','Roca','Salas','Faria','Lince','Coloso','Bastos','Trueno','Yunque','Ceniza','Marea','Barros',
                'Fierro','Roble','Lobo','Cuervo','Brasa','Peña','Sierra','Galán','Duarte','Ferro','Molina','Sol',
                'Navaja','Puma','Arena','Volcán','Norte','Halcón','Piedra'])[1 + (n * 7 + 3) % 31]
$$;

-- El plantel de un lado: los mejores del gimnasio y sparrings hasta llenar.
create function alinear(p_guerra uuid, p_lado text, p_gimnasio uuid, p_tamano int) returns void
language plpgsql security definer set search_path = public as $$
declare hay int; media numeric; i int; s int := floor(random() * 1000)::int;
begin
  insert into guerra_miembros (guerra, lado, pos, peleador, nombre, ficha)
  select p_guerra, p_lado, row_number() over (order by rating desc, id), id, nombre, ficha(id)
  from peleadores where gimnasio = p_gimnasio order by rating desc, id limit p_tamano;
  get diagnostics hay = row_count;
  select coalesce(avg(media_de(ficha)), 480) into media from guerra_miembros where guerra = p_guerra and lado = p_lado;
  for i in hay + 1 .. p_tamano loop
    insert into guerra_miembros (guerra, lado, pos, nombre, ficha, bot)
    values (p_guerra, p_lado, i, nombre_bot(s + i), ficha_bot(media - 1, nombre_bot(s + i)), true);
  end loop;
end $$;

-- Arranca el reloj y programa los ataques de quienes pelean solos.
create function empezar_guerra(p_guerra uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  update guerras set estado = 'en_curso', empieza = now(), acaba = now() + interval '24 hours'
    where id = p_guerra;
  insert into guerra_ataques (guerra, lado, atacante, programado)
  select p_guerra, m.lado, m.pos, now() + random() * interval '22 hours' + interval '2 minutes'
  from guerra_miembros m, generate_series(1, 2) where m.guerra = p_guerra and m.bot;
end $$;

-- Un gimnasio bot que no esté peleando, o uno nuevo.
create function gimnasio_bot() returns uuid
language plpgsql security definer set search_path = public as $$
declare v uuid; base text;
begin
  select id into v from gimnasios g where bot and not exists (
    select 1 from guerras w where w.estado <> 'acabada' and (w.gim_a = g.id or w.gim_b = g.id))
    order by random() limit 1;
  if v is not null and random() < 0.7 then return v; end if;
  base := (array['Dojo Cobra','Team Yunque','Lobos MMA','Fight Lab Sur','La Forja','Jaula Norte','Team Volcán',
    'Barrio Fight','Los Halcones','Puño de Hierro','Octagon House','Tatami Rojo','Garra Negra','Team Tsunami',
    'La Caseta','Escuela Brava'])[1 + floor(random() * 16)::int];
  if exists (select 1 from gimnasios where lower(nombre) = lower(base)) then
    base := base || ' ' || (2 + floor(random() * 997)::int);
  end if;
  insert into gimnasios (nombre, insignia, bot, trofeos)
    values (base, floor(random() * 12)::int, true, floor(random() * 300)::int)
    on conflict (lower(nombre)) do nothing returning id into v;
  return coalesce(v, (select id from gimnasios where lower(nombre) = lower(base)));
end $$;

create function declarar_guerra(p_tamano int) returns uuid
language plpgsql security definer set search_path = public as $$
declare p peleadores; g gimnasios; media numeric; w guerras; v uuid;
begin
  perform pg_advisory_xact_lock(4803);
  p := mi_peleador();
  select * into g from gimnasios where id = p.gimnasio;
  if g.id is null or g.lider is distinct from p.id then raise exception 'no_eres_el_lider'; end if;
  if p_tamano not in (10, 20, 30) then raise exception 'tamano_no_valido'; end if;
  if exists (select 1 from guerras where estado <> 'acabada' and (gim_a = g.id or gim_b = g.id))
  then raise exception 'ya_hay_guerra'; end if;
  -- Primero se forma el plantel; su media decide con quién se empareja.
  insert into guerras (tamano, gim_a) values (p_tamano, g.id) returning id into v;
  perform alinear(v, 'a', g.id, p_tamano);
  select avg(media_de(ficha)) into media from guerra_miembros where guerra = v;
  update guerras set fuerza = media where id = v;
  -- ¿Hay uno igual esperando? Entonces mi plantel pasa a ser su lado B.
  select * into w from guerras where estado = 'buscando' and id <> v and tamano = p_tamano
    and abs(fuerza - media) <= 6 order by abs(fuerza - media), creada limit 1;
  if w.id is not null then
    insert into guerra_miembros (guerra, lado, pos, peleador, nombre, ficha, bot)
      select w.id, 'b', pos, peleador, nombre, ficha, bot from guerra_miembros where guerra = v;
    delete from guerras where id = v;
    update guerras set gim_b = g.id where id = w.id;
    perform empezar_guerra(w.id);
    return w.id;
  end if;
  return v;
end $$;

create function cancelar_guerra() returns void
language plpgsql security definer set search_path = public as $$
declare p peleadores := mi_peleador();
begin
  perform pg_advisory_xact_lock(4803);
  delete from guerras where estado = 'buscando' and gim_a = p.gimnasio
    and exists (select 1 from gimnasios where id = p.gimnasio and lider = p.id);
end $$;

-- A los 30 s sin nadie igual: un gimnasio bot con la misma fuerza.
create function emparejar_con_bot(p_guerra uuid) returns void
language plpgsql security definer set search_path = public as $$
declare w guerras; b uuid; i int; s int := floor(random() * 1000)::int;
begin
  select * into w from guerras where id = p_guerra and estado = 'buscando' for update;
  if w.id is null or w.creada > now() - interval '30 seconds' then return; end if;
  b := gimnasio_bot();
  for i in 1 .. w.tamano loop
    insert into guerra_miembros (guerra, lado, pos, nombre, ficha, bot)
    select w.id, 'b', i, nombre_bot(s + i * 3), ficha_bot(media_de(a.ficha), nombre_bot(s + i * 3)), true
    from guerra_miembros a where a.guerra = w.id and a.lado = 'a' and a.pos = i;
  end loop;
  update guerras set gim_b = b where id = w.id;
  perform empezar_guerra(w.id);
end $$;

-- Las estrellas de un lado: por cada defensor, su mejor ataque recibido.
create function contar_estrellas(p_guerra uuid) returns void
language sql security definer set search_path = public as $$
  update guerras g set
    estrellas_a = coalesce((select sum(m) from (select max(estrellas) m from guerra_ataques
      where guerra = g.id and lado = 'a' and estrellas is not null group by defensor) x), 0),
    estrellas_b = coalesce((select sum(m) from (select max(estrellas) m from guerra_ataques
      where guerra = g.id and lado = 'b' and estrellas is not null group by defensor) x), 0)
  where g.id = p_guerra
$$;

-- Resuelve los ataques programados que ya han llegado y cierra si toca.
create function avanzar_guerra(p_guerra uuid) returns void
language plpgsql security definer set search_path = public as $$
declare w guerras; a guerra_ataques; yo numeric; d int; suya numeric; prob numeric; r numeric; fin boolean;
  res_a int;
begin
  perform pg_advisory_xact_lock(4803);
  select * into w from guerras where id = p_guerra for update;
  if w.id is null or w.estado <> 'en_curso' then return; end if;
  for a in select * from guerra_ataques where guerra = w.id and estrellas is null and programado is not null
           and programado <= least(now(), w.acaba) order by programado loop
    select media_de(ficha) into yo from guerra_miembros where guerra = w.id and lado = a.lado and pos = a.atacante;
    -- A quién: al que menos estrellas se le han sacado y más se me parece,
    -- sin repetir.
    select m.pos, media_de(m.ficha) into d, suya from guerra_miembros m
      where m.guerra = w.id and m.lado <> a.lado and m.pos not in (
        select defensor from guerra_ataques where guerra = w.id and lado = a.lado and atacante = a.atacante
          and defensor is not null)
      order by coalesce((select max(estrellas) from guerra_ataques x
        where x.guerra = w.id and x.lado = a.lado and x.defensor = m.pos), 0),
        abs(media_de(m.ficha) - yo), random() limit 1;
    -- Calibrado con el motor: 24 puntos de ventaja ganan el 65 % de las veces.
    prob := 1 / (1 + exp(-(yo - suya) * 0.026));
    r := random();
    update guerra_ataques set defensor = d,
      estrellas = case when r < prob * 0.45 then 3 when r < prob then 2 when r < prob + 0.03 then 1 else 0 end
      where id = a.id;
  end loop;
  perform contar_estrellas(w.id);

  -- Acaba al cumplirse las 24 h, o antes si todos han gastado sus ataques.
  fin := now() >= w.acaba or (
    (select count(*) from guerra_ataques where guerra = w.id and estrellas is not null) >= w.tamano * 4);
  if not fin then return; end if;
  select * into w from guerras where id = p_guerra;
  res_a := sign(w.estrellas_a - w.estrellas_b);
  update guerras set estado = 'acabada',
    ganador = case res_a when 1 then 'a' when -1 then 'b' else 'empate' end where id = w.id;
  -- Trofeos: completos contra personas, la mitad contra bots.
  update gimnasios g set
    trofeos = greatest(0, trofeos + (case l.res when 1 then 30 when -1 then -15 else 5 end)
      / (case when exists (select 1 from gimnasios o where o.id = l.otro and o.bot) then 2 else 1 end)),
    ganadas = ganadas + (l.res = 1)::int, perdidas = perdidas + (l.res = -1)::int
  from (values (w.gim_a, w.gim_b, res_a), (w.gim_b, w.gim_a, -res_a)) as l(gim, otro, res)
  where g.id = l.gim;
  -- Puntos de entrenamiento para quien ha peleado.
  update peleadores p set monedas = monedas + case when x.res = 1 then 150 when x.res = 0 then 100 else 60 end
  from (select m.peleador, case when m.lado = 'a' then res_a else -res_a end as res from guerra_miembros m
        where m.guerra = w.id and m.peleador is not null and exists (
          select 1 from guerra_ataques t where t.guerra = w.id and t.lado = m.lado and t.atacante = m.pos
            and t.estrellas is not null)) x
  where p.id = x.peleador;
end $$;

-- Un ataque: peleas tú contra la copia guardada de su peleador [p_pos].
create function atacar(p_pos int) returns uuid
language plpgsql security definer set search_path = public as $$
declare p peleadores; w guerras; yo guerra_miembros; l text; d guerra_miembros; v uuid; t int;
begin
  perform pg_advisory_xact_lock(4803);
  p := mi_peleador();
  select * into w from guerras where estado = 'en_curso' and (gim_a = p.gimnasio or gim_b = p.gimnasio) limit 1;
  if w.id is null or now() >= w.acaba then raise exception 'sin_guerra'; end if;
  l := case when w.gim_a = p.gimnasio then 'a' else 'b' end;
  select * into yo from guerra_miembros where guerra = w.id and lado = l and peleador = p.id;
  if yo.pos is null then raise exception 'no_estas_alineado'; end if;
  if exists (select 1 from peleas where a = p.id and estado = 'pendiente') then raise exception 'pelea_pendiente'; end if;
  if (select count(*) from guerra_ataques where guerra = w.id and lado = l and atacante = yo.pos) >= 2
  then raise exception 'sin_ataques'; end if;
  if exists (select 1 from guerra_ataques where guerra = w.id and lado = l and atacante = yo.pos and defensor = p_pos)
  then raise exception 'ya_atacado'; end if;
  select * into d from guerra_miembros where guerra = w.id and lado <> l and pos = p_pos;
  if d.pos is null then raise exception 'no_existe'; end if;
  select id into t from temporadas where activa;
  insert into peleas (temporada, a, b, b_ausente, semilla, ficha_a, ficha_b, tipo)
  values (t, p.id, null, true, floor(random() * 2147483647)::bigint, ficha(p.id), d.ficha, 'guerra')
  returning id into v;
  insert into guerra_ataques (guerra, lado, atacante, defensor, pelea) values (w.id, l, yo.pos, p_pos, v);
  return v;
end $$;

create or replace function resolver_pelea(p_pelea uuid, p_ganador text, p_metodo text, p_asalto int, p_relato jsonb)
returns void language plpgsql security definer set search_path = public as $$
declare f peleas; ra int; rb int; res int; antes boolean; g uuid;
begin
  update peleas set estado = 'resuelta', ganador = p_ganador, metodo = p_metodo,
    asalto = p_asalto, relato = p_relato
  where id = p_pelea and estado = 'pendiente' returning * into f;
  if f.id is null then return; end if;   -- ya resuelta: no se cobra dos veces
  res := case p_ganador when 'a' then 1 when 'b' then -1 else 0 end;
  antes := p_metodo not in ('DEC', 'DRAW');
  if f.tipo = 'guerra' then
    update guerra_ataques set estrellas =
      case when res = 1 and antes then 3 when res = 1 then 2 when res = 0 then 1 else 0 end
      where pelea = f.id returning guerra into g;
    update peleadores set monedas = monedas + case res when 1 then 40 else 25 end where id = f.a;
    perform contar_estrellas(g);
    perform avanzar_guerra(g);
    return;
  end if;
  if f.tipo <> 'liga' then return; end if;  -- el reto no da nada
  select rating into ra from peleadores where id = f.a;
  select rating into rb from peleadores where id = f.b;
  perform aplicar_resultado(f.a, res, antes, coalesce(rb, 1000), f.revancha_a);
  if not f.b_ausente then
    perform aplicar_resultado(f.b, -res, antes, coalesce(ra, 1000), f.revancha_b);
  end if;
end $$;

-- Todo lo de la pantalla del gimnasio en una llamada. También hace avanzar la
-- guerra: no hace falta ningún reloj en el servidor.
create function mi_gimnasio() returns jsonb
language plpgsql security definer set search_path = public as $$
declare p peleadores; g gimnasios; w guerras; l text; j jsonb;
begin
  p := mi_peleador();
  if p.gimnasio is null then return null; end if;
  perform ordenar_gimnasio(p.gimnasio);
  select * into w from guerras where (gim_a = p.gimnasio or gim_b = p.gimnasio) order by creada desc limit 1;
  if w.estado = 'buscando' then perform emparejar_con_bot(w.id); end if;
  if w.id is not null then
    perform avanzar_guerra(w.id);
    select * into w from guerras where id = w.id;
  end if;
  select * into g from gimnasios where id = p.gimnasio;
  select * into p from peleadores where id = p.id;
  j := jsonb_build_object('id', g.id, 'nombre', g.nombre, 'insignia', g.insignia, 'trofeos', g.trofeos,
    'ganadas', g.ganadas, 'perdidas', g.perdidas, 'soyLider', g.lider = p.id,
    'miembros', (select jsonb_agg(jsonb_build_object('id', m.id, 'nombre', m.nombre, 'apodo', m.apodo,
        'division', m.division, 'victorias', m.victorias, 'derrotas', m.derrotas,
        'lider', m.id = g.lider, 'yo', m.id = p.id) order by m.rating desc, m.id)
      from peleadores m where m.gimnasio = g.id),
    'guerra', null);
  if w.id is null then return j; end if;
  l := case when w.gim_a = g.id then 'a' else 'b' end;
  return j || jsonb_build_object('guerra', jsonb_build_object(
    'id', w.id, 'estado', w.estado, 'tamano', w.tamano,
    'quedanSegundos', greatest(0, extract(epoch from w.acaba - now()))::int,
    'rival', (select jsonb_build_object('nombre', o.nombre, 'insignia', o.insignia, 'bot', o.bot)
      from gimnasios o where o.id = case when l = 'a' then w.gim_b else w.gim_a end),
    'estrellas', case when l = 'a' then w.estrellas_a else w.estrellas_b end,
    'suyas', case when l = 'a' then w.estrellas_b else w.estrellas_a end,
    'resultado', case when w.ganador is null then null when w.ganador = 'empate' then 'E'
      when w.ganador = l then 'V' else 'D' end,
    'ataques', (select count(*) from guerra_ataques t join guerra_miembros m
        on m.guerra = t.guerra and m.lado = t.lado and m.pos = t.atacante
      where t.guerra = w.id and m.peleador = p.id),
    'alineado', exists (select 1 from guerra_miembros where guerra = w.id and lado = l and peleador = p.id),
    'rivales', (select coalesce(jsonb_agg(jsonb_build_object('pos', m.pos, 'nombre', m.nombre,
        'media', round(media_de(m.ficha) / 8), 'estilo', m.ficha->>'estilo',
        'estrellas', coalesce((select max(estrellas) from guerra_ataques t
          where t.guerra = w.id and t.lado = l and t.defensor = m.pos), 0),
        'atacado', exists (select 1 from guerra_ataques t join guerra_miembros yo
          on yo.guerra = t.guerra and yo.lado = t.lado and yo.pos = t.atacante
          where t.guerra = w.id and t.lado = l and t.defensor = m.pos and yo.peleador = p.id))
        order by m.pos), '[]') from guerra_miembros m where m.guerra = w.id and m.lado <> l),
    'mios', (select coalesce(jsonb_agg(jsonb_build_object('nombre', m.nombre, 'sparring', m.bot,
        'hechos', (select count(*) from guerra_ataques t where t.guerra = w.id and t.lado = l
          and t.atacante = m.pos and t.estrellas is not null),
        'estrellas', coalesce((select sum(estrellas) from guerra_ataques t where t.guerra = w.id and t.lado = l
          and t.atacante = m.pos), 0)) order by m.pos), '[]')
      from guerra_miembros m where m.guerra = w.id and m.lado = l)));
end $$;

create function tabla_de_gimnasios() returns jsonb
language sql stable security definer set search_path = public as $$
  select buscar_gimnasios('')
$$;

-- La temporada también guarda los tres mejores gimnasios.
create function guardar_gimnasios_campeones() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into campeones_de_gimnasio
    select old.id, row_number() over (order by trofeos desc, ganadas desc), nombre, insignia, trofeos
    from gimnasios where not bot and trofeos > 0 order by trofeos desc, ganadas desc limit 3
    on conflict do nothing;
  return new;
end $$;
create trigger salon_de_gimnasios after update of activa on temporadas
  for each row when (old.activa and not new.activa) execute function guardar_gimnasios_campeones();

create or replace function salon() returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(s order by s.temporada desc), '[]') from (
    select c.temporada, jsonb_agg(jsonb_build_object('puesto', puesto, 'nombre', nombre, 'apodo', apodo,
      'division', division, 'puntos', puntos, 'victorias', victorias, 'derrotas', derrotas)
      order by puesto) as filas,
      coalesce((select jsonb_agg(jsonb_build_object('nombre', g.nombre, 'insignia', g.insignia, 'trofeos', g.trofeos)
        order by g.puesto) from campeones_de_gimnasio g where g.temporada = c.temporada), '[]') as gimnasios
    from campeones c group by c.temporada order by c.temporada desc limit 6) s
$$;

revoke execute on function crear_gimnasio(text,int), unirse_gimnasio(uuid), ordenar_gimnasio(uuid),
  salir_gimnasio(), expulsar(uuid), buscar_gimnasios(text), media_de(jsonb), ficha_bot(numeric,text),
  nombre_bot(int), alinear(uuid,text,uuid,int), empezar_guerra(uuid), gimnasio_bot(), declarar_guerra(int),
  cancelar_guerra(), emparejar_con_bot(uuid), contar_estrellas(uuid), avanzar_guerra(uuid), atacar(int),
  mi_gimnasio(), tabla_de_gimnasios(), guardar_gimnasios_campeones() from public, anon, authenticated;
grant execute on function crear_gimnasio(text,int), unirse_gimnasio(uuid), salir_gimnasio(), expulsar(uuid),
  buscar_gimnasios(text), declarar_guerra(int), cancelar_guerra(), atacar(int), mi_gimnasio() to authenticated;
grant execute on all functions in schema public to service_role;
