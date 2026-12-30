-- La Ciudad en el Espejo del Tiempo v1.8 — 🎁 Códigos de regalo (espejo_codigos)
-- Servidor Supabase COMPARTIDO ya existente de Héctor Valencia (el mismo de
-- consentidogs / espejo_* / taller_*). No crea servidor nuevo y no toca
-- ninguna tabla de las otras apps. Requiere schema-espejo.sql ya pegado
-- (usa espejo_verificar_dueno para el PIN del dueño 👑).
-- © 2026 Héctor Valencia. Pegar completo en Supabase > SQL Editor > Run.
-- Es idempotente: se puede pegar otra vez sin borrar códigos ya creados.
--
-- 🔒 Seguridad:
-- - El código en claro NUNCA se guarda: la tabla solo guarda su hash
--   SHA-256 (codigo_hash). El código claro se genera en el servidor y se
--   devuelve UNA sola vez al dueño para mandarlo por WhatsApp.
-- - Formato ESPEJO-XXXX-XXXX sin caracteres confusos (sin 0/O, 1/I/L).
-- - Canje atómico: un solo UPDATE descuenta el uso solo si el código está
--   activo, le quedan usos y no venció su fecha límite para canjear.
-- - RLS encendido y SIN acceso anon/authenticated directo a la tabla:
--   todo pasa por las RPC security definer de abajo (solo execute).
-- - Generar/listar/apagar exigen el PIN del dueño verificado en servidor.
-- - vence_en = fecha límite para CANJEAR el código (creación + duración;
--   null si la duración es «sin vencimiento»). El plan regalado empieza a
--   contar el día del canje, por duracion_dias (null = sin vencimiento).
-- Nota: en Supabase pgcrypto vive en el esquema extensions.

create extension if not exists pgcrypto;

create table if not exists public.espejo_codigos (
  id uuid primary key default gen_random_uuid(),
  codigo_hash text not null unique check (char_length(codigo_hash) = 64),
  plan text not null check (plan in ('vecino','familia','negocio')),
  duracion_dias integer check (duracion_dias is null or duracion_dias in (30,180,365)),
  usos_total integer not null check (usos_total between 1 and 100),
  usos_usados integer not null default 0 check (usos_usados >= 0),
  nota text not null default '' check (char_length(nota) <= 80),
  activo boolean not null default true,
  creado timestamptz not null default now(),
  vence_en timestamptz,
  check (usos_usados <= usos_total)
);
create index if not exists espejo_codigos_creado_idx
  on public.espejo_codigos (creado desc);

alter table public.espejo_codigos enable row level security;
revoke all on public.espejo_codigos from anon, authenticated;
-- Sin políticas RLS a propósito: nadie lee la tabla directo, ni los hashes.

-- Hash del código normalizado (mayúsculas, sin guiones ni espacios).
create or replace function public.espejo_codigo_hash(p_codigo text)
returns text language sql immutable security definer
set search_path = public, extensions as $$
  select encode(sha256(convert_to(
    upper(regexp_replace(coalesce(p_codigo,''), '[^A-Za-z0-9]', '', 'g')),
    'UTF8')), 'hex');
$$;

-- 👑 Generar un código (solo dueño con PIN verificado).
-- Devuelve jsonb: {ok:true, id, codigo, plan, duracion_dias, usos_total,
-- vence_en} o {ok:false, error:'pin'|'datos'}. El codigo claro va una vez.
create or replace function public.espejo_generar_codigo(
  p_pin text, p_plan text, p_duracion_dias integer,
  p_usos integer, p_nota text)
returns jsonb language plpgsql security definer
set search_path = public, extensions as $$
declare
  v_alfabeto constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789'; -- sin 0/O/1/I/L
  v_codigo text;
  v_parte text;
  v_byte integer;
  v_id uuid;
  v_vence timestamptz;
  i integer;
  j integer;
begin
  if not public.espejo_verificar_dueno(p_pin) then
    return jsonb_build_object('ok', false, 'error', 'pin');
  end if;
  if p_plan not in ('vecino','familia','negocio')
     or (p_duracion_dias is not null and p_duracion_dias not in (30,180,365))
     or p_usos is null or p_usos < 1 or p_usos > 100 then
    return jsonb_build_object('ok', false, 'error', 'datos');
  end if;
  v_vence := case when p_duracion_dias is null then null
                  else now() + make_interval(days => p_duracion_dias) end;
  for intento in 1..20 loop
    v_codigo := 'ESPEJO';
    for j in 1..2 loop
      v_parte := '';
      while char_length(v_parte) < 4 loop
        v_byte := get_byte(gen_random_bytes(1), 0);
        if v_byte < 248 then -- 31 letras x 8: sin sesgo al repartir
          v_parte := v_parte || substr(v_alfabeto, (v_byte % 31) + 1, 1);
        end if;
      end loop;
      v_codigo := v_codigo || '-' || v_parte;
    end loop;
    insert into public.espejo_codigos
      (codigo_hash, plan, duracion_dias, usos_total, nota, vence_en)
    values
      (public.espejo_codigo_hash(v_codigo), p_plan, p_duracion_dias,
       p_usos, left(coalesce(trim(p_nota), ''), 80), v_vence)
    on conflict (codigo_hash) do nothing
    returning id into v_id;
    if v_id is not null then
      return jsonb_build_object(
        'ok', true, 'id', v_id, 'codigo', v_codigo, 'plan', p_plan,
        'duracion_dias', p_duracion_dias, 'usos_total', p_usos,
        'vence_en', v_vence);
    end if;
  end loop;
  return jsonb_build_object('ok', false, 'error', 'datos');
end;
$$;

-- 🎁 Canjear un código (público, atómico: descuenta el uso en un UPDATE).
-- Devuelve {ok:true, plan, duracion_dias, usos_usados, usos_total} o
-- {ok:false, error:'invalido'|'apagado'|'agotado'|'vencido'}.
create or replace function public.espejo_canjear_codigo(p_codigo text)
returns jsonb language plpgsql security definer
set search_path = public, extensions as $$
declare
  v_norm text := upper(regexp_replace(coalesce(p_codigo,''), '[^A-Za-z0-9]', '', 'g'));
  v_row public.espejo_codigos;
begin
  if v_norm !~ '^ESPEJO[A-Z2-9]{8}$' then
    return jsonb_build_object('ok', false, 'error', 'invalido');
  end if;
  update public.espejo_codigos
     set usos_usados = usos_usados + 1
   where codigo_hash = public.espejo_codigo_hash(p_codigo)
     and activo
     and usos_usados < usos_total
     and (vence_en is null or vence_en > now())
  returning * into v_row;
  if found then
    return jsonb_build_object(
      'ok', true, 'plan', v_row.plan, 'duracion_dias', v_row.duracion_dias,
      'usos_usados', v_row.usos_usados, 'usos_total', v_row.usos_total);
  end if;
  -- No se pudo canjear: decir derecho por qué, sin descontar ningún uso.
  select * into v_row from public.espejo_codigos
   where codigo_hash = public.espejo_codigo_hash(p_codigo);
  if not found then
    return jsonb_build_object('ok', false, 'error', 'invalido');
  elsif not v_row.activo then
    return jsonb_build_object('ok', false, 'error', 'apagado');
  elsif v_row.vence_en is not null and v_row.vence_en <= now() then
    return jsonb_build_object('ok', false, 'error', 'vencido');
  else
    return jsonb_build_object('ok', false, 'error', 'agotado');
  end if;
end;
$$;

-- 👑 Listar códigos (solo dueño; nunca devuelve el código ni su hash).
-- Devuelve {ok:true, codigos:[...]} o {ok:false, error:'pin'}.
create or replace function public.espejo_listar_codigos(p_pin text)
returns jsonb language plpgsql security definer
set search_path = public, extensions as $$
begin
  if not public.espejo_verificar_dueno(p_pin) then
    return jsonb_build_object('ok', false, 'error', 'pin');
  end if;
  return jsonb_build_object('ok', true, 'codigos', coalesce((
    select jsonb_agg(jsonb_build_object(
      'id', id, 'plan', plan, 'duracion_dias', duracion_dias,
      'usos_total', usos_total, 'usos_usados', usos_usados,
      'nota', nota, 'activo', activo, 'creado', creado,
      'vence_en', vence_en) order by creado desc)
    from (select * from public.espejo_codigos
           order by creado desc limit 200) c
  ), '[]'::jsonb));
end;
$$;

-- 👑 Apagar o reactivar un código (solo dueño).
-- Devuelve {ok:true, activo} o {ok:false, error:'pin'|'no-existe'}.
create or replace function public.espejo_apagar_codigo(
  p_pin text, p_id uuid, p_activo boolean)
returns jsonb language plpgsql security definer
set search_path = public, extensions as $$
begin
  if not public.espejo_verificar_dueno(p_pin) then
    return jsonb_build_object('ok', false, 'error', 'pin');
  end if;
  update public.espejo_codigos set activo = coalesce(p_activo, false)
   where id = p_id;
  if not found then
    return jsonb_build_object('ok', false, 'error', 'no-existe');
  end if;
  return jsonb_build_object('ok', true, 'activo', coalesce(p_activo, false));
end;
$$;

revoke all on function public.espejo_codigo_hash(text) from public, anon, authenticated;
revoke all on function public.espejo_generar_codigo(text,text,integer,integer,text) from public;
revoke all on function public.espejo_canjear_codigo(text) from public;
revoke all on function public.espejo_listar_codigos(text) from public;
revoke all on function public.espejo_apagar_codigo(text,uuid,boolean) from public;
grant execute on function public.espejo_generar_codigo(text,text,integer,integer,text) to anon, authenticated;
grant execute on function public.espejo_canjear_codigo(text) to anon, authenticated;
grant execute on function public.espejo_listar_codigos(text) to anon, authenticated;
grant execute on function public.espejo_apagar_codigo(text,uuid,boolean) to anon, authenticated;
