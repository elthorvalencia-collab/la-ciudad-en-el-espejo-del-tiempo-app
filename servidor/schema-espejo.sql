-- La Ciudad en el Espejo del Tiempo v1.5 — tablas espejo_* en el servidor
-- Supabase COMPARTIDO ya existente de Héctor Valencia (el mismo de
-- consentidogs / taller_* / mundo_* / robots_*). No crea servidor nuevo
-- y no toca ninguna tabla de las otras apps.
-- © 2026 Héctor Valencia. Pegar completo en Supabase > SQL Editor > Run.
--
-- 👑 Panel de dueño: el PIN vive cifrado (bcrypt vía pgcrypto) en
-- espejo_dueno, SIN acceso anon/authenticated directo. El reclamo es
-- atómico y de una sola vez: al crear el PIN el registro se cierra.
-- PIN de 6 a 8 dígitos. Sin datos bancarios completos en ninguna tabla.
-- 📚 Historias: entran como 'pendiente' y solo el dueño las aprueba;
-- el público solo lee las 'aprobada'. 🏙️ Ranking: opt-in, solo nombre
-- de juego, barrio y puntos; el dueño puede borrar entradas.
-- Nota: en Supabase pgcrypto vive en el esquema extensions.

create extension if not exists pgcrypto;

create table if not exists public.espejo_dueno (
  id integer primary key check (id = 1),
  pin_hash text not null,
  creado timestamptz not null default now()
);
create table if not exists public.espejo_configuracion (
  clave text primary key check (char_length(clave) between 1 and 60),
  valor jsonb not null default '{}'::jsonb,
  actualizado timestamptz not null default now()
);
create table if not exists public.espejo_historias (
  id uuid primary key default gen_random_uuid(),
  titulo text not null check (char_length(titulo) between 1 and 80),
  zona text check (zona is null or char_length(zona) <= 60),
  autor text check (autor is null or char_length(autor) <= 40),
  texto text not null check (char_length(texto) between 20 and 1200),
  estado text not null default 'pendiente' check (estado in ('pendiente','aprobada','rechazada')),
  creado timestamptz not null default now()
);
create table if not exists public.espejo_ranking (
  id text primary key check (char_length(id) between 8 and 64),
  nombre text not null check (char_length(nombre) between 1 and 40),
  barrio text not null check (char_length(barrio) between 1 and 60),
  puntos integer not null default 0 check (puntos between 0 and 1000000),
  actualizado timestamptz not null default now()
);

alter table public.espejo_dueno enable row level security;
alter table public.espejo_configuracion enable row level security;
alter table public.espejo_historias enable row level security;
alter table public.espejo_ranking enable row level security;

revoke all on public.espejo_dueno from anon, authenticated;
revoke all on public.espejo_historias from anon, authenticated;
revoke all on public.espejo_ranking from anon, authenticated;
grant select on public.espejo_configuracion to anon, authenticated;
-- Ranking legible por todos (solo nombre de juego, barrio y puntos)
grant select on public.espejo_ranking to anon, authenticated;
-- Historias: el público solo lee aprobadas (política RLS)
drop policy if exists espejo_historias_publicas on public.espejo_historias;
create policy espejo_historias_publicas on public.espejo_historias
  for select to anon, authenticated using (estado = 'aprobada');
grant select on public.espejo_historias to anon, authenticated;

create or replace function public.espejo_estado_dueno()
returns boolean language sql security definer
set search_path = public, extensions as $$
  select exists (select 1 from public.espejo_dueno where id = 1);
$$;
create or replace function public.espejo_reclamar_dueno(p_pin text)
returns boolean language plpgsql security definer
set search_path = public, extensions as $$
declare v_insertadas integer;
begin
  if p_pin is null or p_pin !~ '^[0-9]{6,8}$' then return false; end if;
  insert into public.espejo_dueno (id, pin_hash)
  values (1, crypt(p_pin, gen_salt('bf')))
  on conflict (id) do nothing;
  get diagnostics v_insertadas = row_count;
  return v_insertadas = 1;
end;
$$;
create or replace function public.espejo_verificar_dueno(p_pin text)
returns boolean language sql security definer
set search_path = public, extensions as $$
  select exists (select 1 from public.espejo_dueno
                 where id = 1 and pin_hash = crypt(p_pin, pin_hash));
$$;
create or replace function public.espejo_guardar_config(p_pin text, p_clave text, p_valor jsonb)
returns boolean language plpgsql security definer
set search_path = public, extensions as $$
begin
  if not public.espejo_verificar_dueno(p_pin) then return false; end if;
  if p_clave not in ('planes','anuncio','negocios','pagos','ajustes') then return false; end if;
  insert into public.espejo_configuracion (clave, valor, actualizado)
  values (p_clave, coalesce(p_valor,'{}'::jsonb), now())
  on conflict (clave) do update set valor = excluded.valor, actualizado = now();
  return true;
end;
$$;
create or replace function public.espejo_cambiar_pin_dueno(p_pin text, p_nuevo text)
returns boolean language plpgsql security definer
set search_path = public, extensions as $$
begin
  if p_nuevo is null or p_nuevo !~ '^[0-9]{6,8}$' then return false; end if;
  if not public.espejo_verificar_dueno(p_pin) then return false; end if;
  update public.espejo_dueno set pin_hash = crypt(p_nuevo, gen_salt('bf')) where id = 1;
  return true;
end;
$$;
create or replace function public.espejo_metricas(p_pin text)
returns jsonb language plpgsql security definer
set search_path = public, extensions as $$
begin
  if not public.espejo_verificar_dueno(p_pin) then return null; end if;
  return jsonb_build_object(
    'dueno_desde', (select creado from public.espejo_dueno where id = 1),
    'historias_pendientes', (select count(*) from public.espejo_historias where estado='pendiente'),
    'historias_aprobadas', (select count(*) from public.espejo_historias where estado='aprobada'),
    'ranking_entradas', (select count(*) from public.espejo_ranking));
end;
$$;
create or replace function public.espejo_enviar_historia(p_titulo text, p_zona text, p_autor text, p_texto text)
returns boolean language plpgsql security definer
set search_path = public, extensions as $$
begin
  if p_titulo is null or char_length(trim(p_titulo)) < 1 then return false; end if;
  if p_texto is null or char_length(trim(p_texto)) < 20 then return false; end if;
  insert into public.espejo_historias (titulo, zona, autor, texto, estado)
  values (left(trim(p_titulo),80), left(coalesce(p_zona,''),60),
          left(coalesce(nullif(trim(p_autor),''),'vecino'),40),
          left(trim(p_texto),1200), 'pendiente');
  return true;
end;
$$;
create or replace function public.espejo_historias_pendientes(p_pin text)
returns setof public.espejo_historias language plpgsql security definer
set search_path = public, extensions as $$
begin
  if not public.espejo_verificar_dueno(p_pin) then return; end if;
  return query select * from public.espejo_historias
               where estado='pendiente' order by creado asc limit 50;
end;
$$;
create or replace function public.espejo_moderar_historia(p_pin text, p_id uuid, p_estado text)
returns boolean language plpgsql security definer
set search_path = public, extensions as $$
begin
  if not public.espejo_verificar_dueno(p_pin) then return false; end if;
  if p_estado not in ('aprobada','rechazada') then return false; end if;
  update public.espejo_historias set estado = p_estado where id = p_id;
  return found;
end;
$$;
create or replace function public.espejo_publicar_ranking(p_id text, p_nombre text, p_barrio text, p_puntos integer)
returns boolean language plpgsql security definer
set search_path = public, extensions as $$
begin
  if p_id is null or char_length(p_id) < 8 then return false; end if;
  insert into public.espejo_ranking (id, nombre, barrio, puntos, actualizado)
  values (left(p_id,64), left(coalesce(nullif(trim(p_nombre),''),'Vecino'),40),
          left(coalesce(nullif(trim(p_barrio),''),'Mi colonia'),60),
          greatest(0, least(coalesce(p_puntos,0), 1000000)), now())
  on conflict (id) do update set nombre=excluded.nombre, barrio=excluded.barrio,
    puntos=excluded.puntos, actualizado=now();
  return true;
end;
$$;
create or replace function public.espejo_borrar_ranking(p_pin text, p_id text)
returns boolean language plpgsql security definer
set search_path = public, extensions as $$
begin
  if not public.espejo_verificar_dueno(p_pin) then return false; end if;
  delete from public.espejo_ranking where id = p_id;
  return found;
end;
$$;

grant execute on function public.espejo_estado_dueno() to anon;
grant execute on function public.espejo_reclamar_dueno(text) to anon;
grant execute on function public.espejo_verificar_dueno(text) to anon;
grant execute on function public.espejo_guardar_config(text,text,jsonb) to anon;
grant execute on function public.espejo_cambiar_pin_dueno(text,text) to anon;
grant execute on function public.espejo_metricas(text) to anon;
grant execute on function public.espejo_enviar_historia(text,text,text,text) to anon;
grant execute on function public.espejo_historias_pendientes(text) to anon;
grant execute on function public.espejo_moderar_historia(text,uuid,text) to anon;
grant execute on function public.espejo_publicar_ranking(text,text,text,integer) to anon;
grant execute on function public.espejo_borrar_ranking(text,text) to anon;
