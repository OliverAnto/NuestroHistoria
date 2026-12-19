# Nuestra historia V22 · Conexión a Supabase

## Qué sincroniza
- Álbum de recuerdos y línea de tiempo.
- Cápsula del tiempo.
- Mapa compartido de destinos.
- Playlists y música de cada rincón.
- Planes, checklist, ruletas y sus opciones por rincón.
- Archivos de audio en un bucket privado de Supabase Storage.

Los colores elegidos, el volumen y la canción de fondo seleccionada en cada navegador quedan como preferencias locales.

## Configuración
1. Creá un proyecto en Supabase.
2. Abrí `supabase_setup_nuestra_historia.sql` en SQL Editor y ejecutalo.
3. En Authentication > Users, creá o invitá únicamente las cuentas que van a tener acceso. Recomendación: desactivá el registro público; la política SQL permite que cualquier usuario autenticado de ESE proyecto comparta el mismo estado.
4. En Project Settings / API, copiá Project URL y la clave pública `anon` o `publishable`. No uses `service_role` ni claves secretas.
5. Abrí `index.html`, pulsá el botón de nube y completá URL, clave pública, correo y contraseña.
6. En el otro dispositivo, abrí la misma página y conectá la segunda cuenta del mismo proyecto.

## Migración inicial
Al iniciar sesión por primera vez, la página lee el estado remoto. Si una clave ya existe en la nube, la nube prevalece; las claves que solo están en el navegador se suben sin eliminar la copia local. Los audios que ya existan en IndexedDB se transfieren al bucket privado.

## Seguridad / alcance
La clave pública se puede usar en el navegador porque el acceso a tablas y archivos se limita con RLS y requiere sesión autenticada. No pongás una clave `service_role` en el HTML. La política propuesta comparte los datos entre todos los usuarios autenticados del proyecto, por eso es importante invitar únicamente a las personas autorizadas y no habilitar el registro público.

## Limitación actual
Cada colección se guarda como una fila JSONB (una clave por módulo); los conflictos simultáneos se resuelven con la última escritura recibida. Para un uso compartido inicial funciona bien, pero no es un sistema de edición colaborativa carácter por carácter. Los cambios recibidos desde otro dispositivo se aplican recargando la página.
