-- Postres San Martín: esquema de Supabase
-- El acceso es por "código del equipo": solo se guarda su hash SHA-256 en public.acceso.
create extension if not exists pgcrypto with schema extensions;

create table public.docs (
  path text primary key check (char_length(path) between 3 and 200),
  data jsonb not null,
  updated_at timestamptz not null default now()
);
create table public.acceso (
  id int primary key default 1 check (id = 1),
  codigo_hash text not null
);
alter table public.docs enable row level security;
alter table public.acceso enable row level security;
revoke all on public.docs, public.acceso from anon, authenticated;

create or replace function public._postres_ok(p_code text) returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select exists(select 1 from acceso where codigo_hash = encode(extensions.digest(coalesce(p_code,''), 'sha256'), 'hex'));
$$;

create or replace function public.postres_get(p_code text, p_paths text[])
returns table(path text, data jsonb, updated_at timestamptz)
language plpgsql stable security definer set search_path = public as $$
begin
  if not _postres_ok(p_code) then raise exception 'codigo_invalido' using errcode = '28000'; end if;
  return query select d.path, d.data, d.updated_at from docs d where d.path = any(p_paths);
end $$;

create or replace function public.postres_changed(p_code text, p_since timestamptz)
returns table(path text, data jsonb, updated_at timestamptz)
language plpgsql stable security definer set search_path = public as $$
begin
  if not _postres_ok(p_code) then raise exception 'codigo_invalido' using errcode = '28000'; end if;
  return query select d.path, d.data, d.updated_at from docs d where d.updated_at > p_since order by d.updated_at limit 200;
end $$;

create or replace function public.postres_set(p_code text, p_path text, p_data jsonb)
returns timestamptz
language plpgsql volatile security definer set search_path = public as $$
declare t timestamptz := clock_timestamp();
begin
  if not _postres_ok(p_code) then raise exception 'codigo_invalido' using errcode = '28000'; end if;
  if p_path !~ '^(postres/(ajustes|stock)|pedidos/\d{4}-\d{2}-\d{2})$' then raise exception 'ruta_invalida'; end if;
  if pg_column_size(p_data) > 262144 then raise exception 'muy_grande'; end if;
  insert into docs(path, data, updated_at) values (p_path, p_data, t)
  on conflict (path) do update set data = excluded.data, updated_at = excluded.updated_at;
  return t;
end $$;

revoke all on function public._postres_ok(text) from public, anon, authenticated;
revoke all on function public.postres_get(text, text[]) from public;
revoke all on function public.postres_changed(text, timestamptz) from public;
revoke all on function public.postres_set(text, text, jsonb) from public;
grant execute on function public.postres_get(text, text[]) to anon, authenticated;
grant execute on function public.postres_changed(text, timestamptz) to anon, authenticated;
grant execute on function public.postres_set(text, text, jsonb) to anon, authenticated;
