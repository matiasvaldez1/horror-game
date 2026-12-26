"""Arma el editor portátil de Windows x64 con el guion actual y el validador."""
from hashlib import sha256
from io import BytesIO
from urllib.request import urlopen
from zipfile import ZIP_DEFLATED, ZipFile

from servidor import RAIZ, RECURSOS

PYTHON = "https://www.python.org/ftp/python/3.14.11/python-3.14.11-embed-amd64.zip"
SHA256 = "52b9775fe08eb7344068fb2ea161482cd78fdccbbe921603271cd60aaaec5964"
SALIDA = RAIZ / "exportar/Madrugada-Guion-Windows.zip"
LEEME = """MADRUGADA · Editor de guion para Windows de 64 bits

1. Extraé todo el ZIP en una carpeta nueva. Hacé doble clic en guion.cmd.
   Si preferís usar PowerShell, abrilo en esta carpeta y ejecutá .\\guion.cmd
2. Dejá la consola abierta mientras editás. Si el navegador no se abre,
   copiá la dirección que aparece en la consola.
3. Buscá una frase con Ctrl + K y hacé clic en el texto para cambiarlo.
   Respetá las variables entre llaves. Los cambios se guardan en tu PC.
4. Al terminar, esperá a ver «Guardado» y pulsá «Verificar guion».
   Si está todo bien, cerrá la pestaña y presioná Ctrl + C en la consola.
5. Devolvé juego\\copy\\textos.md. Si querés compartir también tus notas
   e historial, incluí .editor-guion\\revision.json.

Guardá tu carpeta de trabajo. No extraigas otro ZIP encima de tus cambios.
"""


def empaquetar(runtime):
    if sha256(runtime).hexdigest() != SHA256:
        raise ValueError("La descarga de Python no coincide con el SHA-256 de python.org.")
    archivos = {ruta for ruta, _ in RECURSOS.values()}
    archivos.update(RAIZ / nombre for nombre in (
        "herramientas/editor/servidor.py", "herramientas/editor/guion.py",
        "juego/fuentes/OFL-Cousine.txt", "juego/fuentes/OFL-Barlow.txt", "juego/copy/textos.md",
        "herramientas/copy.py", "herramientas/afiches.py", "herramientas/carteles.py",
        "herramientas/etiquetas.py",
    ))
    # Verificar guion busca usos de las claves en los scripts del juego.
    archivos.update((RAIZ / "juego").glob("*.gd"))
    SALIDA.parent.mkdir(parents=True, exist_ok=True)
    temporal = SALIDA.with_suffix(".tmp")
    with ZipFile(temporal, "w", ZIP_DEFLATED) as salida, ZipFile(BytesIO(runtime)) as python:
        salida.writestr("LEEME.txt", LEEME.replace("\n", "\r\n").encode("utf-8-sig"))
        salida.writestr("guion.cmd", (RAIZ / "guion.cmd").read_text().replace("\n", "\r\n"))
        for ruta in sorted(archivos):
            salida.write(ruta, ruta.relative_to(RAIZ).as_posix())
        for nombre in python.namelist():
            contenido = python.read(nombre)
            if nombre.endswith("._pth"):
                # Python portable no agrega automáticamente la carpeta del script.
                contenido += b"\r\n..\\herramientas\\editor\r\n"
            salida.writestr("python/" + nombre, contenido)
    temporal.replace(SALIDA)
    print(SALIDA)


if __name__ == "__main__":
    with urlopen(PYTHON, timeout=60) as descarga:
        empaquetar(descarga.read())
