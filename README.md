# Postres San Martín

App para armar el pedido diario de postres del servicio de cocina del Hospital San Martín (La Plata).

- Calcula las tandas del **turno tarde** y del **turno mañana** a partir de las raciones de la comanda, el stock por lote, el stock de emergencia y las elaboraciones fijas.
- Los datos se guardan en Supabase (proyecto `postres-san-martin`) y se comparten entre todas las que entran con el **código del equipo**.
- Se instala en el celular desde el navegador: menú → "Agregar a la pantalla de inicio".

## Publicar con GitHub Pages
Settings → Pages → Source: *Deploy from a branch* → Branch: `main` / `(root)` → Save.

## Archivos
- `index.html`: toda la app (la misma que el artefacto de Claude).
- `manifest.json`, `icon-*.png`: para instalarla en el celular.
- `supabase/schema.sql`: tablas y funciones de la base (el código del equipo no está acá).
