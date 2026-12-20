-- Nuestra historia · permitir fotos y GIF en la cápsula del tiempo.
-- Ejecutar UNA SOLA VEZ en Supabase Dashboard > SQL Editor > New query.
-- Conserva el bucket nh-audio como privado y mantiene los formatos de audio existentes.
-- No modifica las políticas RLS ni hace públicos los archivos.

update storage.buckets
set allowed_mime_types = array[
  'audio/mpeg', 'audio/mp3', 'audio/mp4', 'audio/aac', 'audio/wav',
  'audio/x-wav', 'audio/ogg', 'audio/webm', 'audio/flac', 'application/octet-stream',
  'image/jpeg', 'image/png', 'image/gif', 'image/webp'
]
where id = 'nh-audio';

-- Verificación: debe devolver una fila y mostrar los tipos image/* incluidos.
select id, public, file_size_limit, allowed_mime_types
from storage.buckets
where id = 'nh-audio';
