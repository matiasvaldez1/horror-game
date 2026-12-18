"""Regresión local. Desde la raíz, python3 herramientas/verificar_demo.py [--solo prueba_mate prueba_desvio].

Mientras conviven los dos directores (turno.gd), --campana desvio o --campana dias elige con cuál corren las
pruebas de mundo; sin la opción corre la de turno.CAMPANA. Las pruebas de una trama fijan la suya (la marca
tn_campana del árbol) y no dependen de la opción. Hay que correrla con los dos valores.

Imprime cuánto tardó cada prueba y avisa desde los 300 s (el tope es 600): la que se acerca se parte, no
se recorta. Una prueba que todavía espera a su dueño se declara pendiente con una línea
«PENDIENTE <paquete>: <qué falta>» (con print o con push_warning) y sale con 0: no cuenta como fallo y
queda listada al final.
"""
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import time

RAIZ = Path(__file__).resolve().parents[1]
TOPE = 600
LENTA = 300
PENDIENTE = re.compile(r"^(?:WARNING: )?PENDIENTE\b[ :|]*(.*)", re.MULTILINE)


def casos():
    for archivo in sorted((RAIZ / "juego/pruebas").glob("prueba_*.gd")):
        args = ["--script", "res://pruebas/" + archivo.name]
        if archivo.stem == "prueba_coplanares":
            args.extend(["--", "--sin-fundir"])
        yield archivo.stem, args
    yield "general", ["--", "--prueba"]


def main():
    pruebas = dict(casos())
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--solo", nargs="+", choices=pruebas)
    cli.add_argument("--salida", type=Path)
    cli.add_argument("--campana", choices=["desvio", "dias"],
                     help="la campaña que corre mientras conviven los dos directores (turno.gd); "
                          "las pruebas de una trama fijan la suya con la marca tn_campana")
    args = cli.parse_args()
    carpeta = args.salida or Path(tempfile.mkdtemp(prefix="madrugada-"))
    carpeta.mkdir(exist_ok=True, parents=True)
    print("Registros en", carpeta, flush=True)
    godot = os.getenv("GODOT") or shutil.which("godot") or "/Applications/Godot.app/Contents/MacOS/Godot"
    base = [godot, "--path", str(RAIZ / "juego"), "--headless", "--fixed-fps", "30"]
    entorno = dict(os.environ)
    if args.campana:
        entorno["MADRUGADA_CAMPANA"] = args.campana
        print("Campaña:", args.campana, flush=True)
    fallos = 0
    lentas = []
    pendientes = []
    inicio = time.monotonic()
    for nombre in args.solo or pruebas:
        log = carpeta / (nombre + ".log")
        antes = time.monotonic()
        with log.open("w", encoding="utf-8") as archivo:
            try:
                r = subprocess.run(base + pruebas[nombre], cwd=RAIZ, timeout=TOPE, env=entorno,
                                   stdout=archivo, stderr=subprocess.STDOUT)
                codigo = r.returncode
            except subprocess.TimeoutExpired:
                codigo = 124
        segundos = time.monotonic() - antes
        salida = log.read_text(encoding="utf-8", errors="replace")
        error = re.search(r"^(?:SCRIPT ERROR:|ERROR:|FALLÓ).*", salida, re.MULTILINE)
        ok = not codigo and not error
        fallos += int(not ok)
        pendiente = PENDIENTE.search(salida)
        if ok and pendiente:
            pendientes.append((nombre, pendiente[1].strip()))
        if segundos >= LENTA:
            lentas.append((nombre, segundos))
        print(nombre, "PENDIENTE" if ok and pendiente else "OK" if ok else "FALLÓ", error[0] if error else codigo,
              "%.0f s" % segundos, "(¡lenta!)" if segundos >= LENTA else "", flush=True)
    print("Total %.0f s" % (time.monotonic() - inicio), flush=True)
    if lentas:
        print("Pasaron de %d s (el tope es %d): partirlas, no recortarlas." % (LENTA, TOPE))
        for nombre, segundos in lentas:
            print("  %s  %.0f s" % (nombre, segundos))
    if pendientes:
        print("Pendientes con dueño (%d):" % len(pendientes))
        for nombre, detalle in pendientes:
            print("  %s  %s" % (nombre, detalle))
    return int(fallos > 0)


if __name__ == "__main__":
    raise SystemExit(main())
