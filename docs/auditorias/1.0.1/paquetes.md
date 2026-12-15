# MADRUGADA 1.0.1 · Control de paquetes

Auditoría estática de la exportación final del 15 de diciembre de 2026 a las 14:07, después de la corrección del guardado.

## SHA-256 de los ZIP

```text
87ac95ffb32f9861fb47523992a29578c7b750027ee3c95388b6df0250d1da53  MADRUGADA-Turno-Noche-1.0.1-Windows.zip
8193dbeb7dcd299ef53a2fa519811cb33f5d48596413ce3e1b59d46d5e48974d  MADRUGADA-Turno-Noche-1.0.1-macOS.zip
```

## Resultados

| Control | Resultado |
|---|---|
| macOS | Aplicación universal arm64 y x86_64. Versión corta y de compilación 1.0.1. Identificador `ar.pampa.turnonoche`. Firma local ad hoc válida con `codesign --verify --deep --strict`. |
| Windows | PE32+ GUI x86-64. Versión de archivo y producto 1.0.1.0 en el recurso de versión. Tabla de certificados vacía. |
| Recursos de Godot | Los dos índices contienen los mismos 533 nombres, incluidos el guion y las cinco licencias tipográficas. `herramientas/listar_pck.py --prohibidos` pasó en ambos. Se excluyeron pruebas, mediciones y panel de desarrollo. |
| ZIP | Ambos pasaron `unzip -tq`. Comparación byte a byte de cada archivo de la carpeta del juego y de `LEEME.txt` con los originales de exportación. Sin diferencias. Se excluyeron los metadatos auxiliares de `__MACOSX`. |

Esta revisión no ejecutó los binarios. Falta validar el arranque en Windows nativo y la experiencia de descarga en otro equipo. macOS carece de notarización y Windows de firma de editor. Ante un aviso de archivo dañado conviene comprobar origen e integridad antes de abrirlo.
