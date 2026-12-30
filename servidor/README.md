# Servidor — La Ciudad en el Espejo del Tiempo v1.5 👑

© 2026 Héctor Valencia. Estado hoy: **preparado, por encender**. La app ya
trae la dirección pública del servidor compartido existente (el mismo de
Consentidogs / Taller / Mundo Vivo / Robots). Solo falta pegar una vez
`schema-espejo.sql` en Supabase > SQL Editor > Run, dentro de ese mismo
proyecto. No se crea servidor nuevo ni se toca ninguna tabla de las
otras apps: todo lo nuevo se llama `espejo_*`.

## Qué se enciende al pegar el SQL
- 👑 Reclamo de dueño atómico y de una sola vez en servidor (PIN 6-8
  dígitos con bcrypt; al crearlo el registro se cierra). Si Héctor ya
  reclamó en modo local en su celular, el panel le ofrece subir su PIN.
- 💛 Precios/anuncio/negocios/pagos/ajustes del dueño visibles en todos
  los celulares (lectura pública, escritura solo con PIN verificado).
- 📚 Biblioteca compartida de abuelos con moderación del dueño (entran
  pendientes, solo se publican aprobadas y con permiso).
- 🏙️ Ranking en vivo por barrios (opt-in, solo nombre de juego, barrio
  y puntos; el dueño puede borrar entradas).

## Honesto
- Mientras no se pegue el SQL, el panel trabaja en modo local reforzado
  en el celular de Héctor y la app así lo dice en pantalla.
- Sin datos bancarios completos en ninguna tabla: solo enlace de cobro
  y últimos 4, editables solo por el dueño, «por confirmar».
- Todo gratis en prueba; cobros reales tras el alta segura de Héctor.

## 🎁 Códigos de regalo v1.8

Pegar también `schema-espejo-codigos.sql` (después de `schema-espejo.sql`)
en el mismo proyecto Supabase: crea `espejo_codigos` (solo el hash SHA-256
del código, nunca en claro) y las RPC `espejo_generar_codigo`,
`espejo_canjear_codigo` (atómica), `espejo_listar_codigos` y
`espejo_apagar_codigo`. Generar/listar/apagar exigen el PIN del dueño 👑.
Mientras no se pegue, la app avisa «códigos por encenderse en el servidor»
y no inventa validación local. © 2026 Héctor Valencia.
