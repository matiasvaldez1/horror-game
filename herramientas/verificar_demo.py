"""Regresión local. Desde la raíz, python3 herramientas/verificar_demo.py [--solo prueba_mate historia]."""
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

RAIZ = Path(__file__).resolve().parents[1]


def casos():
    for archivo in sorted((RAIZ / "juego/pruebas").glob("prueba_*.gd")):
        if archivo.stem == "prueba_historia":
            continue
        args = ["--script", "res://pruebas/" + archivo.name]
        if archivo.stem == "prueba_coplanares":
            args.extend(["--", "--sin-fundir"])
        yield archivo.stem, args
    yield "general", ["--", "--prueba"]
    yield "historia", ["--", "--historia"]
    for ruta in ("alternativa", "intermedia", "sin_monitor", "sin_atender", "quedarse", "desorden"):
        yield ruta, ["--", "--historia", "--" + ruta]


def main():
    pruebas = dict(casos())
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--solo", nargs="+", choices=pruebas)
    cli.add_argument("--salida", type=Path)
    args = cli.parse_args()
    carpeta = args.salida or Path(tempfile.mkdtemp(prefix="madrugada-"))
    carpeta.mkdir(exist_ok=True, parents=True)
    print("Registros en", carpeta, flush=True)
    godot = os.getenv("GODOT") or shutil.which("godot") or "/Applications/Godot.app/Contents/MacOS/Godot"
    base = [godot, "--path", str(RAIZ / "juego"), "--headless", "--fixed-fps", "30"]
    fallos = 0
    for nombre in args.solo or pruebas:
        log = carpeta / (nombre + ".log")
        with log.open("w", encoding="utf-8") as archivo:
            try:
                r = subprocess.run(base + pruebas[nombre], cwd=RAIZ, timeout=600,
                                   stdout=archivo, stderr=subprocess.STDOUT)
                codigo = r.returncode
            except subprocess.TimeoutExpired:
                codigo = 124
        salida = log.read_text(encoding="utf-8", errors="replace")
        error = re.search(r"^(?:SCRIPT ERROR:|ERROR:|FALLÓ).*", salida, re.MULTILINE)
        ok = not codigo and not error
        fallos += int(not ok)
        print(nombre, "OK" if ok else "FALLÓ", error[0] if error else codigo, flush=True)
    return int(fallos > 0)


if __name__ == "__main__":
    raise SystemExit(main())
