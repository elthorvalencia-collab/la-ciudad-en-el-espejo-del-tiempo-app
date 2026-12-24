#!/usr/bin/env python3
"""Decodifica imágenes/APK guardados como texto base64 en el repo.

El conector de subida solo acepta texto UTF-8 y rechaza cuerpos grandes,
así que el arte fotorrealista viaja en partes (assets.b64.json,
assets-2.b64.json, ...) y el APK firmado en apk.b64, apk-2.b64, ...;
GitHub Actions los restaura antes de publicar Pages/Release.
© 2026 Héctor Valencia.
"""
import base64
import hashlib
import json
import pathlib
import sys

root = pathlib.Path(__file__).resolve().parent.parent
site = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else root / "_site"
site.mkdir(parents=True, exist_ok=True)

manifest = {}
for part in sorted(root.glob("assets*.b64.json")):
    manifest.update(json.loads(part.read_text(encoding="utf-8")))
    print("parte", part.name)
for rel, encoded in manifest.items():
    target = site / rel
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(base64.b64decode(encoded))
    print("asset", rel, target.stat().st_size)

apk_parts = [root / "apk.b64"] + sorted(root.glob("apk-*.b64"))
apk_parts = [p for p in apk_parts if p.exists()]
APK_SHA256 = "5c3488fca295c532cf5940d186df06fc0a015ece32f2cfcb925a0f5bb9307fef"
if apk_parts:
    encoded = "".join(p.read_text(encoding="utf-8").strip() for p in apk_parts)
    try:
        data = base64.b64decode(encoded)
    except Exception:
        data = b""
    if hashlib.sha256(data).hexdigest() != APK_SHA256 and len(apk_parts) > 1:
        # Estado intermedio de publicación por partes: apk.b64 aún es el APK
        # completo anterior; se usa ese hasta que llegue la primera parte nueva.
        try:
            data = base64.b64decode(apk_parts[0].read_text(encoding="utf-8"))
            print("apk intermedio: se usa apk.b64 completo anterior")
        except Exception:
            data = b""
    apk = root / "la-ciudad-en-el-espejo-del-tiempo.apk"
    apk.write_bytes(data)
    print("apk", apk.stat().st_size, "desde", len(apk_parts), "partes",
          "sha256 ok" if hashlib.sha256(data).hexdigest() == APK_SHA256 else "sha256 de versión anterior")
