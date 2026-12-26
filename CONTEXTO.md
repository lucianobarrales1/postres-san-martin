# Contexto: App "Postres San Martín"

Documento para retomar el trabajo en una conversación nueva. Lo armó Claude el 24/12/2026 con todo lo acordado con Luciano. **Leelo completo antes de tocar nada.**

---

## 1. Quién y para qué

- **Luciano Barrales**, Lic. en Nutrición. Es supervisor del servicio de cocina del **Hospital San Martín (La Plata)**, vía la empresa Belclau.
- Es el **encargado directo de la elaboración de postres de todos los turnos**. Trabaja de lunes a viernes de 13 a 22 h, en el turno tarde.
- La app arma el **pedido diario de postres**: qué tiene que elaborar el turno tarde y qué el turno mañana, a partir de las raciones de la comanda, el stock por lote y el stock de emergencia.
- La van a usar **él y sus compañeras**, desde el celular.

### Cómo le gusta trabajar

- Responder en español rioplatense (voseo), con **emojis y apoyo visual**, y de forma concisa.
- En las apps del equipo de cocina:
  - Interfaz **simple**, pocos botones, poco "lío visual".
  - Opciones generales arriba.
  - Listas largas **plegables**, con un resumen a la vista.
- Identidad visual propia: **no** quiere el diseño azul genérico ni que parezca hecha con IA. Desde el 26/12/2026 la app usa el diseño **"A1 Tinta"**, que eligió él entre varias propuestas:
  - fondo blanco y todo en **negro puro**, aunque el teléfono esté en modo oscuro;
  - el único color es el **caramelo (#f2a93b)**: lo que vence, la pestaña abierta y los números cambiados a mano;
  - tipografías **Barlow** y **Barlow Condensed**; líneas finas, esquinas casi rectas, sin sombras;
  - **sin emojis** en la app, sin tarjetas redondeadas ni etiquetas tipo pastilla;
  - menú abajo en el celular (Pedido, Stock, Ajustes) y arriba en la computadora;
  - el **ícono** del celular queda como estaba, con el diseño anterior (lo decidió Luciano el 26/12/2026);
  - las propuestas están en https://claude.ai/artifact/CXE7iaE3kW5ku5WZk3MAZV.
- **No usar nunca la palabra "tandas"**. Las cantidades van en **kilos o gramos** (ver sección 6).
- Para preguntarle datos, conviene hacerlo **como encuesta, de a una pregunta**.

---

## 2. Dónde vive todo

| Qué | Dónde |
|---|---|
| App para el equipo (GitHub Pages) | https://lucianobarrales1.github.io/postres-san-martin/ |
| Repositorio | `lucianobarrales1/postres-san-martin` (público, rama `main`, Pages desde la raíz) |
| Artefacto de Claude (copia de respaldo y pruebas) | https://claude.ai/artifact/QZnTCzhvGw2V31ugstGx8L (slug `bed60021-9379-4940-9343-7917f40af1ed`) |
| Base de datos | Supabase, proyecto **postres-san-martin**: id `dtmwmvdeagzsguvephvy`, región sa-east-1, URL https://dtmwmvdeagzsguvephvy.supabase.co |
| Otro proyecto Supabase (no tocar) | `lavado-manos` (`ennobfzmwkdksbxmiivn`) |

**Archivos del repositorio:**

- `index.html`: toda la app.
- `manifest.json`, `icon-192.png`, `icon-512.png`: para instalarla en el celular.
- `README.md`.
- `supabase-schema.sql`: la estructura de la base.
- `CONTEXTO.md`: este documento.

### Regla de oro

**El mismo `index.html` va al repositorio y al artefacto.** Cada cambio se hace en los dos.

- El artefacto se actualiza con `publish_files`, archivo `index.html`, slug de arriba. Ya declara las capacidades `db` y `downloads`.
- El repositorio se actualiza con un commit a `main`. GitHub Pages se actualiza solo en 1 o 2 minutos.

### Cómo sabe la app dónde guardar

- Si existe `window.claude` (artefacto), guarda en la base del artefacto: documentos `postres/ajustes`, `postres/stock` y `pedidos/AAAA-MM-DD`.
- Si no existe (GitHub Pages), pide el **código del equipo** y guarda en Supabase con funciones RPC.
- Los datos de las dos versiones **no se mezclan**. **El equipo usa la versión de GitHub.**

### Supabase: cómo está armado

- **Tablas:**
  - `public.docs`: columnas `path` (clave primaria), `data` (jsonb) y `updated_at`.
  - `public.acceso`: una sola fila con el `codigo_hash`, que es el SHA-256 del código.
  - Las dos tienen RLS activado sin políticas: nadie entra directo.
- **Funciones** (security definer, ejecutables por `anon`):
  - `postres_get(p_code, p_paths[])`
  - `postres_changed(p_code, p_since)`: la app la consulta cada 20 segundos.
  - `postres_set(p_code, p_path, p_data)`: solo acepta las rutas `postres/ajustes`, `postres/stock` y `pedidos/AAAA-MM-DD`.
- **Clave publicable** (va en `index.html`): `sb_publishable_L5mpJuJFlsfReuQzSNfTMw_IW2MPGl6`.
- **El código del equipo lo tiene Luciano.** No se escribe en este archivo porque el repositorio es público. Para cambiarlo, se actualiza `public.acceso.codigo_hash` con el SHA-256 en hexadecimal del código nuevo.
- Supabase avisa que hay funciones "security definer" ejecutables por anon. Es **a propósito**: el acceso está controlado por el código.

---

## 3. Lógica del día (lo más importante)

El usuario elige el **día en que elabora** (por defecto, hoy), que es el del turno tarde. El **día de servicio D** es el siguiente, y se aclara debajo ("Para servir el lunes 11, lista 1 derecho"). El título es siempre el día de elaboración; al tocarlo se abre el calendario. Por dentro, la app y la base guardan todo por D. **No poner un título grande con la fecha D: confunde.** El pedido sale en **dos mitades**:

| Mitad | Se elabora | Para qué |
|---|---|---|
| **Turno tarde** | el día anterior a D | almuerzo de D, colación TM de D y guardería de D |
| **Turno mañana** | el mismo día D | cena de D y colación TT de D |

### Calendario de listas

- Ciclo de **16 días**: L1 a L8 al derecho, después L1 a L8 invertida.
- **L1 derecho = lunes 11/01/2027.** Se puede cambiar en Ajustes.
- En lista invertida, el **almuerzo toma el postre de la cena** de esa lista y al revés.
- Las **colaciones van siempre al derecho**.

### Guardería

- 10 listas, solo de **lunes a viernes**.
- **Se elabora el día anterior**, en el turno tarde.
- Si cae feriado, esa lista se saltea y las siguientes no se corren.
- **Dos tramos del ciclo:**
  - hasta el 10/01/2027, el ciclo actual (jueves 17/12/2026 = L9; lunes de L1 = 21/12/2026);
  - **desde el 11/01/2027 arranca de nuevo en L1.**
- Qué se elabora: L1 y L7 **compota de peras, 30 unidades**; L6 y L10 **arroz con leche**, 350 g de arroz; L9 **ensalada de frutas**, 1 receta. Las demás listas (naranja y banana) no se elaboran.

### Feriados

24/12/2026 (asueto), 25/12/2026, 01/01, 08/02, 09/02, 24/03, 25/03, 26/03, 02/04, 01/05, 25/05, 20/06, 21/06, 09/07, 16/08, 11/10, 20/11, 08/12 y 25/12/2027.

En el hospital, los días no laborables cuentan como feriado. Los días no laborables turísticos de 2027 todavía no estaban publicados.

### Raciones: dos modos

1. **Promedio de comanda**: sale de las comandas del 11 al 26/01/2027, por lista, orientación y servicio. Se puede editar para un día puntual.
2. **Comanda del día**: se cargan los números reales. Lo que queda vacío usa el promedio.

**Cómo se ven las raciones** (Luciano, 26/12/2026), en Raciones del día y en Ajustes:

- Orden: Autorizados, General, Hiper, FD, DBT, PO1, PO2, Astringente, Líquido, IDDSI 4, IDDSI 5, IDDSI 6. (Hiper después de General, confirmado.)
- Autorizados y General tienen un número para el almuerzo y otro para la cena. **El resto tiene una sola celda, "Almuerzo y cena"**: el mismo promedio vale para los dos (FD 20 = 20 + 20) y al cambiarla cambian los dos.
- En "Comanda real" siguen las dos columnas, porque ahí se copian los números de cada comanda.

**Valores base de las comandas:**

| Dieta | Almuerzo | Cena |
|---|---|---|
| General | 140 | 110 |
| FD | 17 | 17 |
| DBT | 15 | 15 |
| Astringente | 10 | 10 |
| IDDSI 4, 5 y 6 | 23 en total (8, 8 y 7) | 23 en total (8, 8 y 7) |
| PO1 | 10 | 10 |
| PO2 | 15 | 15 |
| Líquido | 7 | 7 |

- **FD 17 y PO2 15 en almuerzo y cena, en todas las listas** (los bajó Luciano el 26/12/2026, FD primero a 20 y después a 17; la comanda decía FD 30 y 25, y PO2 20).
- **Líquido: 7 en el almuerzo y 7 en la cena, en todas las listas** (Luciano, 26/12/2026: entre 10 y 15 por día). Lleva un caldo y una **gelatina común**; a postres le toca solo la gelatina. Se cuenta aparte de las demás dietas y va en vaso 180, sin ocupar postreros.
- **Astringente de la cena bajado de 15 a 10 por Luciano el 26/12/2026.** El hiper lo revisó ese día y queda en 17,5.
- **IDDSI: 8, 8 y 7 (23 en total)**, en almuerzo y cena (Luciano, 26/12/2026; el IDDSI 6 bajó de 9 a 7; antes 10 cada una). Las colaciones siguen con 4.
- **General 140 y 110, PO1 10 y DBT 15, en todas las listas** (Luciano, 26/12/2026; la comanda decía 160 y 180, 15 y 25).
- **Los pacientes son los mismos de lunes a domingo**: en fin de semana y feriado solo cambian los autorizados.
- **Hiper**: promedio **17,5**, **siempre aparte**: no está contado en General, FD ni DBT, y no se resta de ninguno (Luciano, 26/12/2026).
- **Sin TACC no se cuenta**: Luciano lo agrega a mano cuando hace falta.
- **Nefro**: es lo único que se descuenta del General, y solo en el **almuerzo** (Luciano, 26/12/2026): **27** los lunes, miércoles y viernes; **24** los martes, jueves y sábados; **24** también el domingo, porque están contados en los 140 pero ese día no hay nefro. **En la cena no.** Se cambia en Ajustes.
- **Autorizados**: solo cuentan **los que se sientan en el comedor**: **en el almuerzo, de lunes a viernes depende del menú (100 o 120), el sábado son 60 y el domingo o feriado 30; en la cena son siempre 30** (Luciano, 26/12/2026). Llevan el postre de General, en postrero de comedor, cuando ese postre es gelatina o flan. Los que retiran para llevar a la sala llevan fruta.
  - Almuerzo por menú (Luciano, 26/12/2026), solo donde hay gelatina o flan. Se cambia en Ajustes:

    | Lista del día | Menú de autorizados | Se sientan |
    |---|---|---|
    | L1 derecho | Medallón de pollo con puré de papa | 120 |
    | L2 derecho | Ravioles con salsa fileto | 100 |
    | L5 derecho | Fideos con salsa con pollo | 100 |
    | L3 invertida | Medallón con jardinera | 120 |
    | L5 invertida | Pan de pollo con puré mixto | 100 |
    | L7 invertida | Pollo al verdeo con arroz y zanahoria | 120 |
    | L8 invertida | Pollo con arroz amarillo | 120 |

    Los platos salen de las listas de 2026: con las 8 listas nuevas hay que volver a preguntarlos.

### No se elaboran

Fruta, naranja, banana, manzana sola, durazno, queso y dulce, alfajor, sándwiches, yogures, magdalenas, galletitas, pan de salvado y gelatina con fruta diet.

### Stock por lote

- Cada lote tiene postre, envase, cantidad y fecha de elaboración.
- **Dura 2 días**: elaborado el 13, sirve el 13, el 14 y el 15, y se descarta el 16.
- Se usa siempre **el más viejo primero**.
- **La pantalla de Stock copia la planilla de papel** de Luciano (mismos renglones y orden):
  - un renglón por postre y envase, con **3 casilleros** (elaborado anteayer, ayer y hoy, porque dura 2 días) y el **Total**, que se suma solo;
  - arriba, dos conteos separados: **Post almuerzo** y **Post cena**;
  - se guarda solo mientras se escribe; en gris se ve el conteo anterior, de guía, y no suma;
  - renglones agregados a los del papel: comedor separado en gela y flan. El resto va en "Agregar otro postre".
- **Post almuerzo:** se carga el conteo **tal cual**; la app descuenta sola la cena y la colación TT de esa noche, siempre del lote más viejo.
- **Post cena:** no se descuenta nada.
- El pedido usa **el último conteo cargado**. Uno vacío no pisa al anterior.
- En `postres/stock`: `alm` y `cena` guardan cada conteo (`dia`, `lotes`, `prev`); `lotes`, `dia` y `mom` son la copia del que usa el pedido.
- El descuento usa las raciones de ese día (o la comanda real, si se cargó). Las cantidades fijas de la colación TT se descuentan enteras.
- "Sale esta noche" muestra qué se descuenta y si alcanza el conteo.
- **Hasta el 10/01/2027 no descuenta**: esas cenas son de las listas viejas. Ahí se carga solo lo libre, y la app avisa.
- Si el conteo no es del día en que se elabora, el pedido lo avisa y dice si el stock no se descontó por estar vencido para ese día. El aviso tiene el botón **"Probar igual con ese stock"**: hace la cuenta como si el conteo fuera de ese día, para practicar con fechas futuras. No guarda nada y se apaga con "Dejar de probar" (26/12/2026).
- Lo que sobra del turno tarde se descuenta de lo que necesita el turno mañana.

### 7ma y UAC

Los sobrantes que vencen en D, después de cubrir el menú, se mandan a **7ma y UAC**:

- Hasta **26 pacientes de General** por servicio, en almuerzo y cena.
- Reemplazan el postre de General. Las dietas especiales de esas salas mantienen su postre.
- **Lo que vence hoy se usa primero en la cena de hoy, en todos los menús que lleven ese postre. A 7ma y UAC va solo lo que sobra después de eso.** (Regla de Luciano, 24/12/2026.)
  - Desde el 11/01/2027 la app hace esa cuenta sola. Antes no conoce la cena (hasta el 10/01 rigen las 5 listas de la obra), así que solo lo recuerda en el aviso.
- **Esto no sale en la hoja impresa**: Luciano lo anota a mano.

### Stock de emergencia

- **En vasos:** gelatina común 20, flan común 20, flan diet 15, gelatina diet 15, fruta asada 15 (la bajó Luciano el 26/12/2026), compota común 15 y compota diet 15 (Luciano, 26/12/2026; antes 20). Los demás postres no tienen.
- **En postrero de sala:** solo gelatina, 13. El flan en postrero lo sacó Luciano el 26/12/2026: alcanza con los 20 en vaso.
- **Es fijo: después de servir el menú, eso tiene que quedar en la heladera** (Luciano, 26/12/2026, última palabra). Sirve para cubrir un paciente de más o un postre mal estimado.
- **Cuenta: se elabora = lo que pide el menú + emergencia − lo que se contó.** O sea, baja el pedido solo lo que hay por encima de la emergencia. Con 45 compotas de menú y emergencia 15: si hay 15 → 45; si hay 20 → 40; si hay 30 → 30; si hay 0 → 60. **Confirmado por Luciano con el ejemplo de 45 y 20 → 40.** (Ese mismo día probamos descontar también la emergencia y aclaró que se había expresado mal.)
- Si lo que hay vence ese día, se usa para el menú y la emergencia se repone con elaboración nueva.
- **Sin el conteo del día, se toma como que está completa** y se elabora solo lo del menú.
- Lo poco (menos de 10 compotas o frutas asadas) sale de la emergencia y se repone después.
- Excepción: los 13 postreros de gelatina se usan para PO1 en los menús que dicen "del stock", y ese día se reponen (confirmado por Luciano, 26/12/2026).

### Elaboraciones fijas

**Fécula con cacao reforzada: obligatoria cada 2 días**, en el turno mañana, 90 g de fécula, contando desde el 11/01/2027.

### Budín de pan

- **Una bandeja por día** cuando toca, y nada más: no hace falta calcular porciones (Luciano, 26/12/2026). Toca en la colación TM de L4 y L8 y en el hiper de la cena de L4 y L8, y esa misma bandeja alcanza para todo.
- La hace el **turno tarde**.
- El día anterior, el turno mañana recibe en su pedido "**pan en remojo**, 1 kg".

### Cuándo está lista cada cosa (regla de Luciano, 26/12/2026)

- **La gelatina (toda: común, diet, con leche, sin TACC) nunca está lista en el mismo turno**, siempre para el siguiente: la de la mañana, para la cena; la de la tarde, para el almuerzo del día siguiente.
- **Los postres de leche** conviene planificarlos igual, pero ante un imprevisto **llegan en el mismo turno**: a la mañana para ese almuerzo, a la tarde para esa cena.
- **Flan, compota y fruta asada: lo ideal es como la gelatina**, un turno antes. En el mismo turno solo como último recurso, porque no llegan a enfriarse bien (la compota y la fruta asada menos que el flan). Guardar porciones en el freezer o la heladera para enfriarlas no es una opción.
- La app avisa si se pasa a la mañana una gelatina, un flan, una compota o una fruta asada para el almuerzo. En Stock, "Sale esta noche" marca lo que falta: gelatina "NO LLEGA", postre de leche "HACER HOY", flan, compota y fruta asada "SIN FRÍO". Las féculas no llevan marca: falta confirmarlo.

### Un solo turno cuando es poco (regla de Luciano, 26/12/2026)

- Si un postre toca en los dos turnos y **una de las dos partes es poca (hasta 40 porciones)**, se hace **todo junto en el primer turno**, que es el turno tarde. Ejemplos: flan 0,5 + 0,5 = 1 kg; fruta asada 73 + 15 = 88.
- La cantidad junta **nunca supera la suma** de los dos turnos. A veces baja por el redondeo.
- Si las dos partes son grandes, quedan separadas. Al pasar una al otro turno, se suman en un solo renglón.
- El botón **Separar** (al tocar el postre) lo vuelve a partir. En la base, el renglón junto usa la clave `J:receta`.
- El límite es la constante `JUNTA` en `index.html`.

### Sobrante de gelatina con leche

- Lo que sobra de gelatina con leche (común o diet) cubre a **IDDSI solo si a IDDSI le toca gelatina con leche**, porque es el mismo postre: hoy, el almuerzo del menú de L5. La diet también sirve, porque esos pacientes no son diabéticos.
- **Si a IDDSI le toca otro postre, no se usa para cubrirlo**, ni en las colaciones ni en el almuerzo ni en la cena. (Corregido por Luciano el 26/12/2026: ya no es un comodín general.)
- Cuando llega la fecha de vencimiento, lo que sobra puede ir a **7ma y UAC**.

---

## 4. Colaciones (siempre al derecho)

| Lista | Colación TM | Colación TT |
|---|---|---|
| L1 | Flan diet 7 (DBT) · Flan 4 (IDDSI) | Postre de dulce de leche 20 (General) · **Fécula diet blanca, fija** (DBT) · Postre de chocolate 4 (IDDSI) |
| L2 | Postre de vainilla 20 (General) · Compota 4 (IDDSI) | **Gelatina con leche, fija** (General) · Postre de vainilla 4 (IDDSI 4 y 5) |
| L3 | Flan 20 (General) · Fécula 4 (IDDSI 4 y 5) | Flan diet 7 (DBT) · Compota 4 (IDDSI) |
| L4 | Flan diet 7 · Postre de dulce de leche 4 (IDDSI) · **Budín, 1 bandeja** | Postre de chocolate 20 · **Gelatina con leche diet, fija** (DBT) · **Gelatina con leche, fija** (IDDSI) |
| L5 | Postre de vainilla 25 (General y FD) · Flan 4 (IDDSI) | Compota 4 (IDDSI) |
| L6 | **Gelatina con leche, fija** (General y FD) · **Gelatina con leche diet, fija** (DBT) · Postre de chocolate 4 (IDDSI) | Postre de dulce de leche 20 · Flan diet 7 · Fécula 4 (IDDSI) |
| L7 | Flan 25 (General y FD) · Postre de dulce de leche 4 (IDDSI) | Compota diet 7 (DBT) · Postre de vainilla 4 (IDDSI 4 y 5) |
| L8 | Flan 4 (IDDSI) · **Budín, 1 bandeja** | Postre de chocolate 20 (General) · Compota 4 (IDDSI) |

- **"Fija"** quiere decir una cantidad fija, sin promedio: 500 g de gelatina con leche, 100 g de gelatina con leche diet, 90 g de fécula diet blanca.
- **IDDSI:** se calcula con 4 postres. Si el sobrante del mismo postre alcanza para cubrirlos, no se elabora.

---

## 5. Postres por lista (mosaico 2027) y postreros de sala

### Almuerzo, L1 a L8

| Dieta | L1 | L2 | L3 | L4 | L5 | L6 | L7 | L8 |
|---|---|---|---|---|---|---|---|---|
| General | Gelatina | Flan | Fruta | Fruta | Gelatina | Fruta | Fruta | Fruta |
| Hiper | Fruta asada | Flan | Fruta | Queso y dulce | Flan | Postre de chocolate | Flan | Alfajor |
| DBT | Fruta | Fruta asada | Naranja | Compota diet | Fruta asada | Flan diet | Compota diet | Naranja |
| FD | Fruta asada | Compota | Gelatina | Flan | Fruta asada | Fruta asada | Compota | Gelatina |
| Astringente | Fruta asada | Compota | Gelatina | Compota | Fruta asada | Fruta asada | Compota | Gelatina |
| PO1 | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina |
| Líquido | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina |
| PO2 | Fruta asada | Compota | Gelatina | Compota | Fruta asada | Fruta asada | Compota | Gelatina |
| IDDSI 4 | Puré de compota | Postre de vainilla | Flan | Puré de compota | Gelatina con leche | Postre de chocolate | Puré de compota | Fécula |
| IDDSI 5 | Compota triturada | Postre de vainilla | Flan | Compota triturada | Gelatina con leche | Postre de chocolate | Compota triturada | Fécula |
| IDDSI 6 | Fruta asada | Postre de vainilla | Flan | Compota | Gelatina con leche | Postre de chocolate | Compota | Fécula |

### Cena, L1 a L8

| Dieta | L1 | L2 | L3 | L4 | L5 | L6 | L7 | L8 |
|---|---|---|---|---|---|---|---|---|
| General | Fruta | Fruta | Gelatina | Fruta | Flan | Fruta | Gelatina | Flan |
| Hiper | Postre de chocolate | Gelatina | Postre de dulce de leche | Budín de pan | Durazno | Fruta | Postre de vainilla | Budín de pan |
| DBT | Gelatina diet | Flan diet | Gelatina diet | Fruta | Gelatina diet | Fruta | Fruta | Fruta asada |
| FD | Gelatina | Flan | Fruta asada | Gelatina | Gelatina | Gelatina | Gelatina | Fruta asada |
| Astringente | Gelatina | Gelatina | Fruta asada | Gelatina | Gelatina | Gelatina | Gelatina | Fruta asada |
| PO1 | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina |
| Líquido | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina | Gelatina |
| PO2 | Gelatina | Gelatina | Fruta asada | Gelatina | Gelatina | Gelatina | Gelatina | Fruta asada |
| IDDSI 4 y 5 | Postre de chocolate | Flan | Postre de dulce de leche | Flan | Fécula | Flan | Postre de vainilla | Flan |
| IDDSI 6 | Postre de chocolate | Gelatina | Postre de dulce de leche | Flan | Fécula | Gelatina | Postre de vainilla | Flan |

- En la dieta DBT, la gelatina, el flan, la compota y la gelatina con leche son siempre la **versión diet**, y se marcan con una **"D"** en el envase.
- **La fruta asada es una sola** (Luciano, 26/12/2026): se llama "Fruta asada", sin nada más, y es la misma para todos los menús, también para DBT. No lleva azúcar: en el horno pierde agua y los azúcares se concentran, así que ya sale dulce. **No volver a separarla en común y diet.**

### Postreros de sala

Son para los pacientes **con vajilla física**. Van **siempre de a 13**: solo General son 52; General, FD, PO1 y PO2 son 65. Cuando faltan postreros, **el vaso 180 hace de comodín**. El número va **por menú**: en lista invertida, se va con el menú a la otra comida.

| Lista | Menú del almuerzo | Menú de la cena |
|---|---|---|
| L1 | Gelatina 52 | Gelatina 26 |
| L2 | Flan 52 · gelatina de PO1 del stock (13) | Gelatina 39 |
| L3 | Gelatina 26 | Gelatina 52 |
| L4 | Gelatina del stock (13) | Gelatina 26 |
| L5 | Gelatina 52 | Gelatina 26 · Flan 52 |
| L6 | Gelatina del stock (13) | Gelatina 26 |
| L7 | Gelatina del stock (13) | Gelatina 65 |
| L8 | Gelatina 26 | Flan 52 · gelatina del stock (13) |

**Reglas de envase:**

- El postre de IDDSI va **siempre en descartable**.
- El flan solo para FD o solo para hiper va en **vaso 180**.
- La gelatina solo para PO1 sale de los 13 postreros del stock de emergencia.
- La cena usa los mismos números que el almuerzo para el mismo grupo de dietas, porque la sala es la misma. Solo cambian los autorizados.

---

## 6. Recetas, rendimientos y envases

### Cómo se expresa cada cantidad

**Nunca "tandas"**:

- Gelatina: **kg** de polvo.
- Flan: **kg** de polvo, de a 500 g.
- Postres de leche: **kg**, de a 600 g.
- Gelatina con leche: **kg** de polvo, de a 500 g.
- Gelatina con leche diet: **g** de polvo, de a 100 g.
- Flan diet: **g** de polvo, de a 50 g.
- Féculas: **g** de fécula, de a 90 g.
  - **Fécula común de postre para IDDSI 4, 5 y 6** (menús del almuerzo de L8 y de la cena de L5): **siempre el doble, 180 g** (400 g leche, 3 L agua, 180 g fécula, 250 g azúcar), porque son unas 20 y una sola rinde 12 o 13 (Luciano, 26/12/2026). En las colaciones (4) va una sola, de 90 g.
- Budín de pan: **bandeja**.
- Compota y fruta asada: **porciones** (en la hoja impresa dice "unidades").
  - **Siempre de 5 en 5, al más cercano** (Luciano, 26/12/2026): 22 → 20; 22,5 o más → 25. Vale para compota común, compota diet y fruta asada. Si redondea para abajo, lo que falta lo cubre la emergencia. Lo que se escribe a mano queda tal cual. Es la constante `DE5`.
  - **Mínimos para elaborar** (Luciano, 26/12/2026): **compota (común o diet) 25; fruta asada 20**. Si hace falta menos, se hace igual el mínimo, porque hilar más fino es tedioso para los cocineros, y siempre las piden, también para dietas especiales. Es la constante `MINIMO`.
  - **Si hacen falta menos de 10** (compota común, compota diet o fruta asada), **no se elabora: salen del stock de emergencia** (Luciano, 26/12/2026). Ejemplo: las 4 compotas de IDDSI. En el pedido se ve "De la emergencia: 4 de compota común". Se repone cuando el conteo muestra que faltan 10 o más, o con lo que sobra de la próxima. Es la constante `POQUITO`.
  - **Una compota es de hasta 40.** Que el menú pida más (listas 2, 4 y 7: 45, 50 y 65) no es problema: siempre hay stock que lo baja (Luciano, 26/12/2026). La app no lo parte ni lo corta. La fruta asada no tiene ese límite.
  - La **compota de guardería** es una compota aparte y siempre se envasa aparte.
- Gelatina diet: **cajitas** (en la hoja impresa dice "cajas").
- **Redondeo:** a la cantidad base completa. Se puede pasar a media en Ajustes.
  - **Si se pasa por hasta "un 3" de decimal (0,35 de la cantidad base), redondea para abajo** (gelatina 7,3 kg → 7 kg) y lo que falta lo cubre el stock de emergencia (regla de Luciano, 26/12/2026).
  - **Solo en la gelatina común y la diet.** El **flan no** (ni común ni diet): va de a 0,5 kg y siempre sale, así que va para arriba, como los demás. Nunca baja a cero.
  - Al tocar el postre dice "faltan N, los cubre la emergencia". Son las constantes `POCO` y `PARABAJO`.

### Recetas

| Receta (cantidad base) | Ingredientes | Vaso 180 | Postrero sala | Postrero comedor |
|---|---|---|---|---|
| Gelatina común (1 kg) | 1 kg polvo, 5 L agua | 40 | 40 | 27 |
| Flan común (500 g) | 500 g leche, 4 L agua, 500 g polvo flan | 30 | 27,5 | 21 |
| Flan de chocolate (500 g) | igual, con polvo de flan de chocolate | 30 | 27,5 | 21 |
| Flan diet (50 g) | 400 g leche, 3 L agua, 50 g polvo flan diet | 20 | — | 14 |
| Flan diet sin TACC sin lactosa (1 envase) | 130 g leche sin lactosa, 1 envase de flan sin TACC | 9 | — | 9 |
| Gelatina diet | 1 cajita | 7 por cajita | — | — |
| Gelatina con leche (500 g) | 400 g leche, 3 L agua, 500 g polvo | 26 | — | 18 |
| Gelatina con leche diet (100 g) | 600 g leche, 4 L agua, 100 g polvo diet | 30 | — | 21 |
| Postre de chocolate, vainilla, dulce de leche o frutilla (600 g) | 600 g postre, **3 L agua**, 400 g leche | 25 | — | 17 |
| Fécula común (90 g) | 200 g leche, 1,5 L agua, 90 g fécula, 125 g azúcar | 12 | — | 8 |
| Fécula diet blanca (90 g) | 200 g leche, 1,5 L agua, 90 g fécula, medio degustador de edulcorante (sin cáscara de naranja) | 12 | — | 8 |
| Fécula con cacao reforzada (90 g) | 300 g leche, 1,5 L agua, 90 g fécula, 240 g cacao | 12 | — | 8 |
| Budín de pan, bandeja chica | 1 kg pan en remojo, 2 L leche, 125 g flan, 250 g azúcar, 8 huevos, 1 kg azúcar para caramelo | 1 bandeja, sin calcular porciones | — | — |
| Arroz con leche (350 g de arroz) | 350 g arroz, 560 g leche, 3,5 L agua, esencia de vainilla | guardería | — | — |
| Ensalada de frutas (1 receta) | 1,5 kg manzana, 1,5 kg naranja, 1 lata durazno | guardería | — | — |

- **Envases:** vaso 180, postrero de sala (vajilla) y postrero de comedor (autorizados sentados).
- **Postres de comedor:** salvo el flan y la gelatina, que salen del recetario, los rendimientos en postrero de comedor están estimados con la misma proporción.

---

## 7. Salidas de la app

### Hoja impresa

Tiene que verse **exactamente igual** que la hoja **IMPRIMIR** del Excel "PEDIDO DE POSTRES":

- **Página:** A4 horizontal, partida en dos mitades: turno tarde a la izquierda, turno mañana a la derecha, con una línea punteada y ✂ en el medio.
- **Encabezado de cada mitad:**
  - "POSTRES A ELABORAR", en 20 pt y negrita;
  - el turno a la derecha, en 15 pt;
  - el día en 17 pt y negrita, con el formato "miércoles 13/01";
  - una línea gruesa debajo.
- **Cada postre:**
  - el nombre en negrita, en un recuadro;
  - los ingredientes multiplicados debajo, con sangría de 3 espacios;
  - un renglón libre entre postres.
- **Columnas:** dos de 25 renglones por mitad. Un bloque que no entra pasa entero a la columna siguiente.
- **Orden:** primero lo de guardería.
- **Letra:** Calibri, 16 pt.
- **No lleva** las líneas de envases ni "marcar D", ni lo de 7ma y UAC.

**Es un PDF** (Luciano, 26/12/2026), no una página web: así sale igual en cualquier PC y **siempre en una sola hoja**. Antes salía una segunda página en blanco.

- Lo arma la app (`hojaPDF` y `pdfDe` en `index.html`), sin ningún servicio de afuera, con las medidas de la hoja IMPRIMIR: A4 horizontal, márgenes 0,35 y 0,25 pulgadas, escala 91,5 %.
- La letra va adentro del archivo: **Carlito**, que tiene las mismas medidas que Calibri (constante `LETRA`).
- El PDF pide imprimirse a **tamaño real**, para que no salga ni más chico ni más grande.
- Si un día no entran los 25 renglones por columna, los achica para que siga siendo una hoja.
- **Botón Imprimir:** en el iPhone abre el menú de compartir (ahí está Imprimir); en la computadora abre el PDF.

### Mail

El botón **Mail** manda **el PDF adjunto, no el texto del pedido** (Luciano, 26/12/2026):

- **En el celular:** abre el menú de compartir con el PDF; se elige Mail. La dirección (**hospitalsanmartin@belclau.com.ar**, se cambia en Ajustes) queda copiada para pegarla en "Para", porque el celular no deja que una página la complete.
- **En la computadora:** descarga el PDF y abre el correo con la dirección, el asunto y una línea. El PDF se adjunta a mano: una página no puede adjuntar sola.
- **En el artefacto:** los dos botones guardan el PDF, porque ahí los enlaces de mail están bloqueados.
- El texto del pedido sigue en el botón **Copiar**.

### Pantalla del pedido (minimalista)

- Luciano pidió **pocas palabras**: cada renglón muestra **solo el postre y la cantidad**.
- Al tocarlo se abre (de a uno) y muestra los ingredientes ya multiplicados, los envases, las notas y las acciones: "Cambiar cantidad", "Pasar a la mañana" (o a la tarde) y "Quitar".
- Al abrir un postre se ve una tabla con **los envases de cada comida por separado** (almuerzo, cena, colaciones): vaso 180, postrero de sala y postrero de comedor. **No sumar en un mismo número los vasos del almuerzo y los de la cena: confunde** (Luciano, 26/12/2026). El mail va igual.
- **Postreros y vasos 180 se reparten entre los mismos pacientes de sala**: si hay 116 de General y 52 van en postrero, los otros 64 van en vaso. No se suman aparte.
- Una cantidad resaltada en caramelo indica que se cambió, se movió de turno o se agregó a mano.
- "Agregar postre" está plegado. **No volver a poner textos explicativos a la vista.**

### Edición a mano

En el pedido se puede:

- cambiar la cantidad;
- pasar un postre al otro turno;
- quitarlo;
- agregar postres de la lista o en texto libre;
- volver al cálculo.

Todo queda guardado por día.

---

## 8. Pendientes y avisos

- **Las 8 listas cambian por 8 listas nuevas a fines de enero de 2027.** Cuando Luciano pase las listas nuevas o las comandas nuevas, hay que actualizar:
  - el mosaico de postres;
  - las raciones promedio;
  - las colaciones;
  - los postreros de sala;
  - la fecha de L1;
  - si hace falta, el ciclo de guardería.

  Hay que preguntarle por las colaciones y los postreros **como encuesta, de a una pregunta**.
- **Datos por confirmar:** ninguno de las raciones. Luciano las repasó todas el 26/12/2026. Solo falta saber si las féculas llegan a enfriarse en el mismo turno.
- **No tocar el Excel "PEDIDO DE POSTRES.xlsx"** salvo que Luciano lo pida. Ahí los postres de leche siguen con 4 L de agua: el cambio a 3 L se hizo solo en la app.
- **Skills de Luciano** con datos del hospital: `recetario-postres-san-martin`, `listas-tipificadas-san-martin`, `dietas-hospital-san-martin` y `comandas-pedidos-san-martin`. Para los postres de 2027, **esta app y este documento mandan** sobre el recetario viejo.
- **Antes de publicar, probar** varias fechas, por ejemplo del 11 al 22/01/2027 incluyendo listas invertidas, y revisar que la hoja impresa salga en una sola A4.
- **Confirmado por Luciano (24/12/2026):**
  - **7ma y UAC van en el almuerzo y en la cena.**
  - **Guardería L6 = arroz con leche.**
- **Conteo de stock** (Luciano tiene una planilla de Word en papel, con cantidad y fecha de elaboración por postre y envase: gelatina en postrero, gelatina en vaso 180, gelatina diet, flan en postrero, etc.):
  - **Después del almuerzo:** es el conteo que se usa para **armar el pedido**.
  - **Después de la cena:** es solo un control, para ver si falta algo y mandarlo a hacer esa tarde como emergencia para la mañana siguiente. Con los postres automáticos no debería faltar.
  - **Hecho el 24/12/2026:** la app descuenta sola la cena y la colación TT de esa noche (ver "Stock por lote").
- **Datos de cada versión:** la versión del equipo (GitHub) guarda en Supabase y **arranca sin stock cargado**. Lo que se haya cargado en el artefacto de Claude queda guardado aparte y no pasa solo a GitHub. El primer día hay que cargar el stock en la versión de GitHub.
- **Al 26/12/2026 la app todavía no está en uso:** lo que cargue Luciano hasta el 10/01/2027 son simulacros. Ese día se vaciaron el stock y los pedidos de prueba; los ajustes no se tocaron.
- **Código del equipo:** lo guarda Luciano. Nunca va escrito en el repositorio.
