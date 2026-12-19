-- Nuestra historia · Supabase setup
-- Ejecutar una sola vez en: Supabase Dashboard > SQL Editor > New query.
-- La política permite leer/escribir el estado a cualquier usuario autenticado
-- del proyecto. Mantené el registro público desactivado y creá/invitá solo las
-- cuentas de las personas que van a compartir este espacio.

create table if not exists public.nh_app_state (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id) on delete set null
);

alter table public.nh_app_state enable row level security;

grant select, insert, update, delete on public.nh_app_state to authenticated;

drop policy if exists "nh members can read shared state" on public.nh_app_state;
create policy "nh members can read shared state"
  on public.nh_app_state for select to authenticated using (true);

drop policy if exists "nh members can insert shared state" on public.nh_app_state;
create policy "nh members can insert shared state"
  on public.nh_app_state for insert to authenticated with check (true);

drop policy if exists "nh members can update shared state" on public.nh_app_state;
create policy "nh members can update shared state"
  on public.nh_app_state for update to authenticated using (true) with check (true);

drop policy if exists "nh members can delete shared state" on public.nh_app_state;
create policy "nh members can delete shared state"
  on public.nh_app_state for delete to authenticated using (true);

-- Bucket privado para archivos de audio. Las políticas se aplican también
-- a Storage; el acceso queda reservado a usuarios autenticados del proyecto.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'nh-audio',
  'nh-audio',
  false,
  52428800,
  array['audio/mpeg','audio/mp3','audio/mp4','audio/aac','audio/wav','audio/x-wav','audio/ogg','audio/webm','audio/flac','application/octet-stream']
)
on conflict (id) do update set
  public = false,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "nh members can read audio" on storage.objects;
create policy "nh members can read audio"
  on storage.objects for select to authenticated
  using (bucket_id = 'nh-audio');

drop policy if exists "nh members can upload audio" on storage.objects;
create policy "nh members can upload audio"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'nh-audio');

drop policy if exists "nh members can update audio" on storage.objects;
create policy "nh members can update audio"
  on storage.objects for update to authenticated
  using (bucket_id = 'nh-audio') with check (bucket_id = 'nh-audio');

drop policy if exists "nh members can delete audio" on storage.objects;
create policy "nh members can delete audio"
  on storage.objects for delete to authenticated
  using (bucket_id = 'nh-audio');

-- Habilitar actualizaciones en tiempo real para sincronizar otros dispositivos.
do $$
begin
  alter publication supabase_realtime add table public.nh_app_state;
exception
  when duplicate_object then null;
end $$;
