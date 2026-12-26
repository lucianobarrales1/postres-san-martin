# Postres San Martín 🍮

App para armar el pedido diario de postres del servicio de cocina del Hospital San Martín (La Plata).

- Arma lo que tiene que elaborar el **turno tarde** y el **turno mañana**, en kilos y gramos, a partir de:
  - las raciones de la comanda;
  - el stock por lote;
  - el stock de emergencia;
  - las colaciones, la guardería y las elaboraciones fijas.
- Calcula los envases: vaso 180, postrero de sala y postrero de comedor.
- Arma un PDF de una hoja A4 con los dos turnos, uno en cada mitad, para imprimir o mandar por mail.
- Los datos se guardan en Supabase (proyecto `postres-san-martin`). Los comparten todas las que entran con el **código del equipo**.
- Se instala en el celular desde el navegador: menú → "Agregar a la pantalla de inicio".

## Archivos

- `index.html`: toda la app (la misma que el artefacto de Claude).
- `manifest.json` e `icon-*.png`: para instalarla en el celular.
- `supabase-schema.sql`: tablas y funciones de la base. El código del equipo no está acá.
- `CONTEXTO.md`: todas las reglas y datos acordados, para seguir trabajando con Claude.

## Publicación

GitHub Pages: Settings → Pages → *Deploy from a branch* → `main` / `(root)`.
