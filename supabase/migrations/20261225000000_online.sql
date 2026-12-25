-- BeStar MMA · circuito online. Borrador para Supabase (Postgres).
-- El móvil solo LEE sus filas y llama a funciones; nunca escribe tablas.

create table temporadas (
  id serial primary key,
  empieza timestamptz not null default now(),
  acaba timestamptz not null default now() + interval '14 days',
  activa boolean not null default true
);
create unique index una_temporada_activa on temporadas (activa) where activa;

create table divisiones (
  id int primary key, nombre text not null, tope int not null,
  meta int,               -- puntos para pelear por el ascenso (Leyenda no tiene)
  pierde int not null     -- puntos que resta una derrota
);
insert into divisiones values
  (1,'Amateur',484,800,15),(2,'Regional',487,1200,17),(3,'Nacional',490,1600,19),
  (4,'Continental',493,2000,20),(5,'Mundial',496,2500,22),(6,'Élite',500,3000,24),
  (7,'Leyenda',504,null,24);

-- Orden de atributos en los arrays: golpeo, lucha, sumision, def_derribo,
-- pegada, cardio, mandibula, iq
create table peleadores (
  id uuid primary key default gen_random_uuid(),
  usuario uuid not null unique references auth.users(id) on delete cascade,
  nombre text not null check (char_length(nombre) between 3 and 20),
  estilo text not null default 'completo'
    check (estilo in ('completo','striker','kickboxer','wrestler','grappler','bjj')),
  estilo_cambiado_en int,            -- temporada del último cambio
  retrato int not null default 0 check (retrato between 0 and 6),
  base int[] not null,
  monedas int not null default 0 check (monedas >= 0),
  division int not null default 1 references divisiones(id),
  coronas int not null default 0,
  -- Marcas del camino alcanzadas en esta división (0 a 3): cada una desbloquea
  -- una mejora. No se pierden aunque bajen los puntos.
  marca int not null default 0,
  puntos int not null default 0,
  descensos int not null default 0,
  rating int not null default 1000,
  victorias int not null default 0,
  derrotas int not null default 0,
  empates int not null default 0
);

-- Cada punto comprado, en orden. Si bajas de división, cuentan los primeros.
create table mejoras (
  peleador uuid not null references peleadores(id) on delete cascade,
  n int not null check (n between 1 and 24),
  atributo int not null check (atributo between 1 and 8),
  primary key (peleador, n)
);

create unique index nombre_unico on peleadores (lower(nombre));

create table cola (
  peleador uuid primary key references peleadores(id) on delete cascade,
  desde timestamptz not null default now(),
  visto timestamptz not null default now()
);

create table peleas (
  id uuid primary key default gen_random_uuid(),
  temporada int not null references temporadas(id),
  a uuid references peleadores(id) on delete set null,
  b uuid references peleadores(id) on delete set null,
  b_ausente boolean not null default false,  -- peleó su copia guardada
  semilla bigint not null,
  ficha_a jsonb not null,
  ficha_b jsonb not null,
  asalto_actual int not null default 1 check (asalto_actual between 1 and 3),
  plazo timestamptz not null default now() + interval '15 seconds',
  estado text not null default 'pendiente' check (estado in ('pendiente','resuelta')),
  ganador text check (ganador in ('a','b','empate')),
  metodo text,
  asalto int,
  relato jsonb,
  creada timestamptz not null default now()
);

-- Lo que elige cada uno para cada asalto. Sin fila: sigue con lo del anterior.
-- Al rival ausente lo decide la máquina.
create table decisiones (
  pelea uuid not null references peleas(id) on delete cascade,
  asalto int not null check (asalto between 1 and 3),
  lado text not null check (lado in ('a','b')),
  tactica text not null check (tactica in ('equilibrado','ko','derribo','distancia')),
  consejo text not null check (consejo in ('respira','presion','cuidado','ajuste')),
  primary key (pelea, asalto, lado)
);

-- Una fila por compra ya verificada con Google o Apple (nunca dos veces).
create table compras (
  transaccion text primary key,
  usuario uuid not null references auth.users(id) on delete cascade,
  monedas int not null check (monedas > 0),
  creada timestamptz not null default now()
);

-- ── Ayudas internas ────────────────────────────────────────────────
create function mi_peleador() returns peleadores
language plpgsql security definer set search_path = public as $$
declare p peleadores;
begin
  select * into p from peleadores where usuario = auth.uid() for update;
  if p.id is null then raise exception 'sin_peleador'; end if;
  return p;
end $$;

create function ficha(p_id uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('nombre', p.nombre, 'estilo', p.estilo, 'retrato', p.retrato, 'atributos',
    (select jsonb_agg(p.base[i] + (
       select count(*) from mejoras m
       where m.peleador = p.id and m.atributo = i and m.n <= d.tope - 483 + p.marca) order by i)
     from generate_series(1,8) i))
  from peleadores p join divisiones d on d.id = p.division where p.id = p_id
$$;

-- ── Lo que llama el móvil ──────────────────────────────────────────
create function crear_peleador(p_nombre text, p_estilo text, p_base int[], p_retrato int default 0)
returns uuid
language plpgsql security definer set search_path = public as $$
declare v uuid;
begin
  if auth.uid() is null then raise exception 'sin_sesion'; end if;
  if cardinality(p_base) is distinct from 8 or array_position(p_base, null) is not null
     or (select sum(x) from unnest(p_base) x) <> 480
     or exists (select 1 from unnest(p_base) x where x < 48 or x > 80)
  then raise exception 'reparto_invalido'; end if;
  insert into peleadores (usuario, nombre, estilo, base, retrato)
    values (auth.uid(), btrim(p_nombre), p_estilo, p_base, p_retrato) returning id into v;
  return v;
end $$;

-- Una vez por temporada.
create function cambiar_estilo(p_estilo text) returns void
language plpgsql security definer set search_path = public as $$
declare p peleadores := mi_peleador(); t int;
begin
  select id into t from temporadas where activa;
  if p.estilo_cambiado_en = t then raise exception 'ya_cambiado'; end if;
  update peleadores set estilo = p_estilo, estilo_cambiado_en = t where id = p.id;
end $$;

-- Táctica y consejo para el asalto en curso. Se puede rectificar hasta el plazo.
create function elegir(p_pelea uuid, p_tactica text, p_consejo text) returns void
language plpgsql security definer set search_path = public as $$
declare p peleadores := mi_peleador(); f peleas; l text;
begin
  select * into f from peleas where id = p_pelea for update;
  if f.a = p.id then l := 'a';
  elsif f.b = p.id and not f.b_ausente then l := 'b';
  else raise exception 'no_es_tu_pelea'; end if;
  if f.estado <> 'pendiente' then raise exception 'pelea_acabada'; end if;
  if now() > f.plazo then raise exception 'fuera_de_plazo'; end if;
  insert into decisiones values (f.id, f.asalto_actual, l, p_tactica, p_consejo)
    on conflict (pelea, asalto, lado)
    do update set tactica = excluded.tactica, consejo = excluded.consejo;
end $$;

-- Sube un atributo pagando monedas, nunca por encima del tope de tu división.
create function mejorar(p_atributo int) returns int
language plpgsql security definer set search_path = public as $$
declare p peleadores := mi_peleador(); hechos int; libre int; coste int;
begin
  select count(*) into hechos from mejoras where peleador = p.id;
  select tope - 483 + p.marca into libre from divisiones where id = p.division;
  if hechos >= libre then raise exception 'tope_de_division'; end if;
  if p.base[p_atributo] + (select count(*) from mejoras
       where peleador = p.id and atributo = p_atributo) >= 88
  then raise exception 'tope_de_atributo'; end if;
  coste := 400 + 120 * hechos;
  if p.monedas < coste then raise exception 'sin_monedas'; end if;
  update peleadores set monedas = monedas - coste where id = p.id;
  insert into mejoras values (p.id, hechos + 1, p_atributo);
  return coste;
end $$;

-- Se llama cada 3 s mientras buscas. Devuelve el id de la pelea, o null.
-- Primero empareja con alguien que también busca; a los 30 s, con la copia
-- guardada de un peleador ausente.
create function buscar_pelea() returns uuid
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
        or f.creada >= (select desde from cola where peleador = p.id))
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
      and (select count(*) from peleas f where f.creada > now() - interval '1 day'
           and ((f.a = p.id and f.b = r.id) or (f.a = r.id and f.b = p.id))) < 3
      and abs(r.rating - p.rating) <= 100 + 10 * extract(epoch from now() - yo.desde)
    order by abs(r.rating - p.rating) limit 1;

  if rival is null and now() - yo.desde >= interval '30 seconds' then
    select r.id into rival from peleadores r
      where r.id <> p.id and r.division = p.division
        and not exists (select 1 from peleas f where f.a = p.id and f.b = r.id
                        and f.creada > now() - interval '1 day')
      order by abs(r.rating - p.rating), random() limit 1;
    ausente := rival is not null;
  end if;
  if rival is null then return null; end if;

  insert into peleas (temporada, a, b, b_ausente, semilla, ficha_a, ficha_b)
  values (t, p.id, rival, ausente, floor(random() * 2147483647)::bigint,
          ficha(p.id), ficha(rival))
  returning id into v;
  delete from cola where peleador = p.id;   -- la del rival la recoge él
  if not ausente then
    update cola set visto = now() - interval '1 minute', desde = desde where peleador = rival;
  end if;
  return v;
end $$;

-- ── Solo el servidor (service_role) ────────────────────────────────
create function aplicar_resultado(p uuid, res int, extra boolean, rival_rating int)
returns void language plpgsql security definer set search_path = public as $$
declare q peleadores; d divisiones; esperado numeric; premio int; hoy int; antes int; llega int;
begin
  select * into q from peleadores where id = p for update;
  if q.id is null then return; end if;
  esperado := 1 / (1 + power(10, (rival_rating - q.rating) / 400.0));
  -- Monedas: completas en las 8 primeras peleas de la semana, luego un 25 %.
  select count(*) into hoy from peleas where (a = p or (b = p and not b_ausente))
    and estado = 'resuelta' and creada >= date_trunc('week', now());
  premio := case res when 1 then 60 when 0 then 40 else 50 end;
  if hoy > 8 then premio := premio / 4; end if;
  q.rating := q.rating + round(32 * ((res + 1) / 2.0 - esperado));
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
    q.puntos := q.puntos + case res when 1 then 30 + case when extra then 5 else 0 end
                                    when -1 then -d.pierde else 0 end;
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
    descensos = q.descensos, monedas = monedas + premio,
    victorias = victorias + (res = 1)::int, derrotas = derrotas + (res = -1)::int,
    empates = empates + (res = 0)::int
  where id = p;
end $$;

-- El servidor pasa al asalto siguiente: 60 s para verlo y 15 para elegir.
create function siguiente_asalto(p_pelea uuid, p_asalto int) returns void
language sql security definer set search_path = public as $$
  update peleas set asalto_actual = p_asalto + 1, plazo = now() + interval '75 seconds'
  where id = p_pelea and estado = 'pendiente' and asalto_actual = p_asalto and p_asalto < 3
$$;

create function resolver_pelea(p_pelea uuid, p_ganador text, p_metodo text, p_asalto int, p_relato jsonb)
returns void language plpgsql security definer set search_path = public as $$
declare f peleas; ra int; rb int; res int;
begin
  update peleas set estado = 'resuelta', ganador = p_ganador, metodo = p_metodo,
    asalto = p_asalto, relato = p_relato
  where id = p_pelea and estado = 'pendiente' returning * into f;
  if f.id is null then return; end if;   -- ya resuelta: no se cobra dos veces
  select rating into ra from peleadores where id = f.a;
  select rating into rb from peleadores where id = f.b;
  res := case p_ganador when 'a' then 1 when 'b' then -1 else 0 end;
  perform aplicar_resultado(f.a, res, p_metodo <> 'DEC', coalesce(rb, 1000));
  if not f.b_ausente then
    perform aplicar_resultado(f.b, -res, p_metodo <> 'DEC', coalesce(ra, 1000));
  end if;
end $$;

create function abonar_compra(p_transaccion text, p_usuario uuid, p_monedas int)
returns void language plpgsql security definer set search_path = public as $$
begin
  insert into compras (transaccion, usuario, monedas)
    values (p_transaccion, p_usuario, p_monedas) on conflict do nothing;
  if found then update peleadores set monedas = monedas + p_monedas where usuario = p_usuario; end if;
end $$;

create function cerrar_temporada() returns void
language plpgsql security definer set search_path = public as $$
begin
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

insert into temporadas default values;

-- ── Permisos ───────────────────────────────────────────────────────
do $$ declare t text; begin
  foreach t in array array['temporadas','divisiones','peleadores','mejoras','cola','peleas','decisiones','compras']
  loop
    execute format('alter table %I enable row level security', t);
    execute format('revoke all on %I from anon, authenticated', t);
    execute format('grant all on %I to service_role', t);
  end loop;
end $$;
grant select on temporadas, divisiones, peleadores, mejoras, decisiones to authenticated;
-- La semilla y la ficha del rival no salen: con ellas se podría adivinar la pelea.
grant select (id, temporada, a, b, b_ausente, asalto_actual, plazo, estado,
  ganador, metodo, asalto, relato, creada) on peleas to authenticated;

create function es_mio(p_id uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from peleadores where id = p_id and usuario = auth.uid())
$$;

create policy ver on temporadas for select to authenticated using (true);
create policy ver on divisiones for select to authenticated using (true);
create policy mio on peleadores for select to authenticated using (usuario = auth.uid());
create policy mio on mejoras for select to authenticated using (es_mio(peleador));
-- Al ausente no le cuenta nada: ni la ve.
create policy mias on peleas for select to authenticated
  using (es_mio(a) or (es_mio(b) and not b_ausente));
-- Solo tu elección: la del rival no se ve.
create policy mias on decisiones for select to authenticated using (
  exists (select 1 from peleas f where f.id = pelea
    and ((lado = 'a' and es_mio(f.a)) or (lado = 'b' and es_mio(f.b)))));

revoke execute on all functions in schema public from public, anon, authenticated;
grant execute on function crear_peleador(text,text,int[],int), cambiar_estilo(text),
  elegir(uuid,text,text), mejorar(int), buscar_pelea(), es_mio(uuid) to authenticated;
grant execute on all functions in schema public to service_role;
