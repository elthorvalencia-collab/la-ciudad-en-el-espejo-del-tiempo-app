# La Ciudad en el Espejo del Tiempo · v1.1

Invento original de **Héctor Valencia** · © 2026 Héctor Valencia · Todos los derechos reservados.

App para mirar Tampico, Ciudad Madero y Altamira en el espejo del tiempo:
palanca 1950 ← 1980 ← HOY (2026) → 2050 → 2100, con 10 lugares ilustrados
originales que cambian por época.

## Qué trae la v1.1

- Entrada con perfiles separados de verdad, todo local en el celular:
  invitado (nombre + avatar emoji/color), personal con PIN (hash SHA-256,
  nunca en claro) y WhatsApp (número solo en el celular, se ven últimos 4).
  Google/Facebook honestos: «en registro», sin simular login.
- Álbum, sellos/puntos, cápsula, colonia editable, favoritos y voces por perfil.
  Los datos de la v1 migran solos al perfil invitado, sin perderse.
- 10 lugares: Centro/Catedral, Laguna del Carpintero, Playa Miramar/Escolleras,
  Puente Tampico, Mi colonia (editable), Mercado, Aduana, Malecón del Pánuco,
  Faro/Escolleras y Puerto de Altamira.
- Voces de los abuelos: grabar (MediaRecorder), título + lugar, guardar local
  por perfil (IndexedDB; respaldo localStorage con límite honesto), reproducir, borrar.
- Cápsula con mensaje + foto + audio, apertura 2030/2040/2050, oculta hasta su fecha.
- Mapa de hoy sin librerías: tiles OpenStreetMap (crédito visible), GPS opcional,
  marcadores aproximados, respaldo con lista si no hay internet, botón Google Maps.
- Reto de la semana con sellos/puntos y ranking LOCAL de perfiles de este celular.
- Antes/Después PNG compartible, Modo Abuelo, voz lectora, sonido de época,
  negocios «TU NEGOCIO AQUÍ» por separado ($149/mes, sin inventar) y planes
  accesibles Gratis / Vecino $29 / Familia $49 / Negocio $149 (prueba: todo gratis).

Honestidad: pasado = recreación ilustrada original; futuro = escenario «podría»;
dato no confirmado = «por confirmar»; ubicaciones del mapa aproximadas.

## Archivos

- `index.html` — la app completa (autocontenida salvo tiles del mapa).
- `manifest.webmanifest`, `icon-192.png`, `icon-512.png` — instalable.
- `descarga.html` — página de descarga Android/iPhone.
- `privacidad.html`, `terminos.html`, `eliminacion-datos.html`.
- `sw.js` — caché offline básico (versión v1.1; tiles del mapa no se cachean).
- `AUTORIA.md`, `LICENSE`, `kit-para-compartir.md`.

## Publicación (v1.1 publicada)

- App web / iPhone: https://elthorvalencia-collab.github.io/la-ciudad-en-el-espejo-del-tiempo-app/
- APK Android v1.1: https://github.com/elthorvalencia-collab/la-ciudad-en-el-espejo-del-tiempo-app/releases/download/v1.1/la-ciudad-en-el-espejo-del-tiempo.apk
- Repo: `elthorvalencia-collab/la-ciudad-en-el-espejo-del-tiempo-app`
  (GitHub Pages desde `main` vía Actions, release `v1.1` con el APK firmado
  con la llave fija propia de esta app, guardada fuera del repo).
- Google/Facebook: registrar la app a nombre de Héctor Valencia antes de
  encender esos botones; hoy dicen «en registro».
