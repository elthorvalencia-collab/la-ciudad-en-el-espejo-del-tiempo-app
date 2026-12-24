# La Ciudad en el Espejo del Tiempo · v1.2 «sin límite»

Invento original de **Héctor Valencia** · © 2026 Héctor Valencia · Todos los derechos reservados.

App para mirar Tampico, Ciudad Madero y Altamira en el espejo del tiempo:
palanca 1950 ← 1980 ← HOY (2026) → 2050 → 2100, con 10 lugares que cambian
por época. En la v1.2 de prueba **todo es gratis**; planes accesibles propuestos:
Gratis $0 · Vecino $29/mes · Familia $49/mes · Negocio $149/mes (cada negocio
por separado).

## Qué trae la v1.2 (sobre la v1.1, sin perder datos ni perfiles)

1. **Salto visual**: arte original realista (portada + escenas grandes) incrustado
   y optimizado, con filtros/velos por época (sepia 1950, color 1980, hoy,
   verde/tecnológico 2050/2100) sobre la escena ilustrada con volumen y luz.
   Palanca suave con crossfade en los 10 lugares.
2. **Espejo con cámara**: cámara trasera con velo de época, captura
   antes/después, guardar en álbum / descargar / compartir; respaldo subir foto.
   Nada sale del celular; la cámara se apaga al salir.
3. **Google real encendido**: app registrada a nombre de Héctor Valencia,
   consentimiento externo en producción, Client ID público en
   `const GOOGLE_CLIENT_ID` de `index.html` (sin client secret; origen
   autorizado https://elthorvalencia-collab.github.io). Botón oficial GIS +
   perfil Google separado con nombre/correo/foto si Google los comparte, sin
   guardar token. En el APK abre la web segura. Facebook honesto «en registro».
4. **Satélite del tiempo**: recreación ilustrada honesta del crecimiento por
   décadas 1950→2100 marcada «recreación» (las capas satelitales históricas
   públicas revisadas, p. ej. Esri Wayback, exigen licencia de su proveedor; no
   se usan cuadritos sin licencia clara) + mapa real de hoy OpenStreetMap con
   crédito y GPS opcional.
5. **Biblioteca de abuelos**: historias por colonia/lugar con permiso, locales
   por perfil, compartir; ejemplos solo etiquetados «EJEMPLO» con guion leído
   por voz, nunca testimonios falsos.
6. **Respaldo que no se pierde**: exportar/importar álbum + cápsula + voces +
   perfil en archivo cifrado con PIN (WebCrypto AES-GCM + PBKDF2).
7. **Ranking ciudad**: reto semanal por barrios, ranking local + compartir
   resultado (WhatsApp/código). Ranking en vivo con servidor: después, honesto;
   no se inventan participantes.
8. **Negocios QR**: generador local propio de cartel QR por negocio ($149/mes,
   por separado) que abre `?negocio=NOMBRE` con su espejo personalizado.
9. **Modo escuela**: misiones por edad (6-9, 10-12, 13+), hoja imprimible y
   certificado PNG descargable con nombre.

Conserva todo lo de la v1.1: perfiles invitado/PIN/WhatsApp separados y locales,
álbum privado, cápsula foto/audio, voces, mapa OSM, reto/sellos, Antes/Después,
Modo Abuelo y negocios «TU NEGOCIO AQUÍ» sin inventar.

Honestidad: pasado = recreación ilustrada original; futuro = escenario
«podría»; dato no confirmado = «por confirmar»; ubicaciones del mapa
aproximadas; terceros solo públicos/con permiso y crédito.

## Archivos

- `index.html` — la app completa v1.2 (autocontenida salvo tiles OSM y Google si se registra).
- `manifest.webmanifest`, `icon-192.png`, `icon-512.png` — instalable.
- `descarga.html` — página de descarga Android/iPhone (v1.2).
- `privacidad.html`, `terminos.html`, `eliminacion-datos.html`.
- `sw.js` — caché offline (versión v1.2; tiles del mapa no se cachean) + aviso de actualización en la app.
- `qr-la-ciudad-en-el-espejo-del-tiempo.png`, `cartel-la-ciudad-en-el-espejo-del-tiempo.png` — QR/cartel v1.2.
- `AUTORIA.md`, `LICENSE`, `kit-para-compartir.md`.

## Publicación

- App web / iPhone: https://elthorvalencia-collab.github.io/la-ciudad-en-el-espejo-del-tiempo-app/
- APK Android v1.2 (al publicar): https://github.com/elthorvalencia-collab/la-ciudad-en-el-espejo-del-tiempo-app/releases/download/v1.2/la-ciudad-en-el-espejo-del-tiempo.apk
  (versionCode 3, firmado con la misma llave fija de esta app, guardada fuera del repo).
- Repo: `elthorvalencia-collab/la-ciudad-en-el-espejo-del-tiempo-app`
  (GitHub Pages desde `main` vía Actions, release `v1.2`).
- Google: registrado a nombre de Héctor Valencia y encendido en la v1.2.
  Facebook: sigue «en registro».
