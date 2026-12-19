"""Exporta y empaqueta la demo para Windows. Ver docs/windows/Desarrollo.md."""
import argparse
import configparser
import os
from pathlib import Path
import shutil
import struct
import subprocess
import sys
import tempfile
import zipfile

from listar_pck import listar

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "juego"
DOCS = ROOT / "docs" / "windows"


def verificar(exe):
    with exe.open("rb") as f:
        if f.read(2) != b"MZ":
            raise SystemExit("El archivo no es un ejecutable de Windows.")
        f.seek(60)
        f.seek(struct.unpack("<I", f.read(4))[0])
        if f.read(6) != b"PE\0\0\x64\x86":
            raise SystemExit("Se esperaba un ejecutable Windows x86_64.")
    subprocess.run([sys.executable, str(ROOT / "herramientas/listar_pck.py"),
                    str(exe), "--prohibidos"], check=True)
    necesarios = {"project.binary", "inicio.tscn.remap", "inicio.gdc", "carga.gdc", "diagnostico.gdc", "turno.tscn.remap", "dias.gdc",
                  "copy/textos.md"}
    # Los afiches se leen crudos con FileAccess: cada .svg tiene que viajar (importer="keep").
    necesarios |= {f"afiches/{svg.name}" for svg in (GAME / "afiches").glob("*.svg")}
    faltan = necesarios.difference(listar(exe))
    if faltan:
        raise SystemExit(f"Recursos ausentes en el EXE: {sorted(faltan)}")


def documentos(version, opinion):
    inicio = ROOT / "herramientas/README-windows.txt"
    yield "README.txt", inicio.read_text(encoding="utf-8").format(version=version)
    for nombre in ["docs/Controles.txt", "docs/Ayuda.txt"]:
        contenido = (DOCS / Path(nombre).name).read_text(encoding="utf-8")
        yield nombre, contenido
    lineas = (GAME / "copy/textos.md").read_text(encoding="utf-8").splitlines()

    def texto(clave):
        return next(s for s in lineas[lineas.index(f"`{clave}`") + 1:] if not s.startswith(">"))

    plantilla = (ROOT / "herramientas/LEEME-jugador.txt").read_text(encoding="utf-8")
    creditos = plantilla[plantilla.index("CRÉDITOS\n"):]
    yield "docs/Creditos.txt", creditos.format(
        autor=texto("portada.autor"), desarrollo=texto("portada.desarrollo")
    ) + "\n" + (opinion or "Contale a quien te pasó la demo dónde te trabaste y qué te dio miedo.")


def main():
    config = configparser.ConfigParser(interpolation=None)
    config.read_string("[godot]\n" + (GAME / "project.godot").read_text(encoding="utf-8"))
    version = config["application"]["config/version"].strip('"')
    opinion = config["madrugada"]["feedback_url"].strip('"')
    cli = argparse.ArgumentParser(description=__doc__)
    origen = cli.add_mutually_exclusive_group(required=True)
    origen.add_argument("--exportar", action="store_true", help="Usa GODOT o godot en PATH")
    origen.add_argument("--exe", type=Path, help="Empaqueta un release x64 ya exportado")
    cli.add_argument("--destino", type=Path, default=ROOT / "exportar" / version)
    args = cli.parse_args()
    destino = args.destino.resolve()
    destino.mkdir(parents=True, exist_ok=True)
    carpeta = f"MADRUGADA - Ahora no {version}"
    salida = destino / f"MADRUGADA-Ahora-no-{version}-Windows.zip"
    with tempfile.TemporaryDirectory(dir=destino) as tmp:
        exe = args.exe
        if args.exportar:
            motor = os.environ.get("GODOT") or shutil.which("godot")
            if not motor:
                cli.error("Definí GODOT con la ruta completa al ejecutable de Godot.")
            exe = Path(tmp) / "El Desvío.exe"
            base = [motor, "--headless", "--path", str(GAME)]
            subprocess.run(base + ["--import"], check=True)
            subprocess.run(base + ["--export-release", "Windows", str(exe)], check=True)
        if not exe.is_file():
            cli.error(f"No se encontró {exe}")
        verificar(exe)
        archivo = Path(tmp) / salida.name
        with zipfile.ZipFile(archivo, "w", zipfile.ZIP_DEFLATED) as z:
            z.write(exe, carpeta + "/El Desvío.exe")
            for nombre, texto in documentos(version, opinion):
                datos = (texto.rstrip() + "\n").replace("\n", "\r\n").encode("utf-8-sig")
                z.writestr(carpeta + "/" + nombre, datos)
        with zipfile.ZipFile(archivo) as z:
            if z.testzip():
                raise SystemExit("Falló la comprobación del ZIP.")
        archivo.replace(salida)
    print(salida)


if __name__ == "__main__":
    main()
