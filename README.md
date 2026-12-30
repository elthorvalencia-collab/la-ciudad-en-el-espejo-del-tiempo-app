# La Ciudad en el Espejo del Tiempo · v1.8 «códigos de regalo 🎁»

La v1.8 trae **códigos de regalo 🎁**: en su panel 👑 Héctor genera pases
gratis (plan Vecino/Familia/Negocio, 30 días/6 meses/1 año/sin vencimiento,
1–100 usos, nota para quién) con formato `ESPEJO-XXXX-XXXX`, copiar y
mandar por WhatsApp, lista con usos/estado y apagar/reactivar. La familia
canjea en Cuenta → Planes → «🎁 Tengo un código de regalo» y el plan queda
gratis en su perfil local por la duración del regalo (mismo plan extiende;
otro plan reemplaza solo tras confirmar). Servidor:
`servidor/schema-espejo-codigos.sql` (tabla `espejo_codigos`, solo hash
SHA-256 del código, canje atómico, RPCs con PIN de dueño; pegar una vez en
Supabase). Sin conexión o con los códigos por encender, la app lo dice
derecho y no inventa validación local.

La v1.7 abrió con el intro oficial de Héctor Valencia v22.4 (`hv-intro.js`): un solo ovni, música «Brisa del Golfo», sin saludo, final suave, orientación automática, sonido al primer toque y botón Saltar. © 2026 Héctor Valencia.

Invento original de **Héctor Valencia** · © 2026 Héctor Valencia · Todos los derechos reservados.

App para mirar Tampico, Ciudad Madero y Altamira en el espejo del tiempo:
palanca continua 1950 ← 1980 ← HOY (2026) → 2050 → 2100, con **20 zonas**
que cambian poco a poco, sin cortes. En la v1.5 de prueba **todo es gratis**;
planes accesibles propuestos: Gratis $0 · Vecino $29/mes · Familia $49/mes ·
Negocio $149/mes (cada negocio por separado).

## Qué trae la v1.5 (sobre la v1.3.1, sin perder datos ni perfiles)

- Navegación por categorías: barra fija abajo con 9 pantallas (Espejo, Zonas,
  Cámara, Abuelos, Cápsula, Reto, Negocios, Escuela, Cuenta), una a la vez.
- **Satélite real legal** en Zonas, con carga solo al abrir esa pantalla:
  base Sentinel-2 cloudless 2016 (EOX/Copernicus, CC BY 4.0; datos 2016–2017,
  no hoy) y ortofoto nítida encima (Fuente: INEGI, Ortofotos 1:10 000, Mapa
  Digital de México; libre uso, fecha de vuelo por confirmar); respaldo
  Landsat WELD NASA GIBS/USGS (dominio público); calles OpenStreetMap.
  Google Maps solo como enlace externo; Esri sin llave no se usa.
- Comparador foto real vs recreación de época, marcadores de las 20 zonas,
  GPS opcional, zoom hasta 16 (15–16 acercamiento digital etiquetado) y
  respaldo honesto sin internet.
- Arte mejorado: Miramar 1950, Puente 1980 (en construcción), Laguna 2100 y
  Centro 2100 regeneradas con el mismo encuadre, fotorrealistas originales.

## Qué trajo la v1.3.1 (arreglo de voz sobre la v1.3, sin perder datos ni perfiles)

- **Voz de lectura arreglada**: botón grande «🔊 Escuchar la historia» junto a la palanca (alterna a «⏹ Detener lectura»), panel «Probar la voz» con diagnóstico honesto y pasos si el celular no trae motor en español, y texto en letra grande de respaldo. En el APK la voz es **nativa de Android** (puente `AndroidTTS`, es-MX); en web/iPhone espera las voces de verdad (`voiceschanged`) y elige es-MX. Biblioteca y descripciones usan la misma función `leerTexto`.

## Qué trajo la v1.3 (sobre la v1.2, sin perder datos ni perfiles)

1. **20 zonas/colonias fotorrealistas**: las 10 de la v1.2 + Zona Dorada,
   Laguna del Chairel, Universidad, Ciudad Madero centro, Altamira centro,
   colonia Tampico Altamira, Borreguera, Serapio Venegas, Enrique Cárdenas y
   Kehoe/Las Flores. Cada una con su imagen protagonista (37 recreaciones
   originales en WebP ligero, carpeta `arte/`, carga perezosa + service
   worker), buscador y filtro por municipio (Tampico / Ciudad Madero /
   Altamira / Colonias). Etiqueta visible: «recreación fotorrealista
   original basada en la zona».
2. **Paso del tiempo continuo y creíble**: palanca 1950-2100 con crossfade
   por interpolación entre imágenes de época (1950/1980/hoy/2100 según la
   zona), filtros de luz/sepia/saturación que cambian poco a poco, capas
   vivas (agua que brilla, nubes, pájaros, calor), zoom cinematográfico
   Ken Burns con viñeta y ambiente sonoro WebAudio que evoluciona por
   lugar y época (agua, pájaros, ciudad, viento; futuro con pad suave).
   En zonas con solo imagen de hoy, la época se simula con filtros y capas
   sobre la misma recreación, etiquetado con honestidad. Nada de cortes secos.
3. **Inmersivo**: portada fotorrealista nueva, narración por voz es-MX con
   frases por lugar y época, Antes/Después con el arte nuevo.
4. **Misiones con historia**: capítulos de explorador, títulos/niveles
   (Vecino curioso → Leyenda de Tampico–Madero–Altamira), sellos por zona
   nueva (20) y reto semanal actualizado.
5. **Álbum/cápsula/biblioteca pulidos** (foto de abuelos en la biblioteca),
   mapa de hoy con 20 marcadores y satélite del tiempo con el río Pánuco
   fotorrealista + 20 puntos, negocios con cartel QR con portada nueva y
   modo escuela con misiones de las 20 zonas y certificado con portada.
6. **Conserva toda la v1.2**: perfiles invitado/PIN/WhatsApp/Google real
   (Client ID público en `index.html`, sin client secret; en el APK abre la
   web segura), espejo con cámara, respaldo cifrado con PIN, biblioteca,
   ranking local, precios Gratis/$29/$49/$149 en prueba gratis.

Honestidad: cada imagen es **recreación fotorrealista original basada en la
zona**, no foto histórica ni foto real del lugar; futuro = escenario
«podría»; dato no confirmado = «por confirmar»; ubicaciones del mapa
aproximadas; terceros solo públicos/con permiso y crédito (INEGI, Sentinel-2 EOX/Copernicus CC BY 4.0, Landsat NASA/USGS, OpenStreetMap).

## Archivos

- `index.html` — la app v1.5 (ligera; el arte vive en `arte/`).
- `arte/*.webp` + `arte/mini/*.webp` — 37 recreaciones fotorrealistas
  originales (960-1280 px) y miniaturas de las 20 zonas, carga perezosa.
  En el repo viajan como base64 en partes (`assets*.b64.json`,
  `apk*.b64`) y GitHub Actions las restaura al publicar (el conector de
  subida solo acepta texto UTF-8 y rechaza cuerpos grandes).
- `manifest.webmanifest`, `icon-192.png`, `icon-512.png` — instalable.
- `descarga.html` — página de descarga Android/iPhone (v1.5, con portada).
- `privacidad.html`, `terminos.html`, `eliminacion-datos.html`.
- `sw.js` — caché offline v1.5 (núcleo + portada precargados; el arte de
  cada zona se guarda al primer uso; tiles del mapa no se cachean).
- `qr-la-ciudad-en-el-espejo-del-tiempo.png`,
  `cartel-la-ciudad-en-el-espejo-del-tiempo.png` — QR/cartel v1.3 con portada (sigue válido).
- `AUTORIA.md`, `LICENSE`, `kit-para-compartir.md`.

## Publicación

- App web / iPhone: https://elthorvalencia-collab.github.io/la-ciudad-en-el-espejo-del-tiempo-app/
- APK Android v1.8: https://github.com/elthorvalencia-collab/la-ciudad-en-el-espejo-del-tiempo-app/releases/download/v1.8/la-ciudad-en-el-espejo-del-tiempo.apk
  (versionCode 10, firmado con la misma llave fija de esta app, guardada fuera
  del repo; trae las 20 zonas adentro y funciona sin internet).
- Repo: `elthorvalencia-collab/la-ciudad-en-el-espejo-del-tiempo-app`
  (GitHub Pages desde `main` vía Actions, release `v1.8`).
- Google: registrado a nombre de Héctor Valencia y encendido.
  Facebook: sigue «en registro».
