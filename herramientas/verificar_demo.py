"""Regresión local. Desde la raíz, python3 herramientas/verificar_demo.py [--solo prueba_mate prueba_desvio] [--paralelo 4].

Mientras conviven los dos directores (turno.gd), --campana desvio o --campana dias elige con cuál corren las
pruebas de mundo; sin la opción corre la de turno.CAMPANA. Las pruebas de una trama fijan la suya (la marca
tn_campana del árbol) y no dependen de la opción. Hay que correrla con los dos valores.

Imprime cuánto tardó cada prueba y avisa desde los 300 s (el tope es 600): la que se acerca se parte, no
se recorta. Una prueba que todavía espera a su dueño se declara pendiente con una línea
«PENDIENTE <paquete>: <qué falta>» (con print o con push_warning) y sale con 0: no cuenta como fallo y
queda listada al final.

--paralelo N corre N pruebas a la vez, las largas primero y cada proceso con su carpeta de datos de usuario
(user://: guardados, ajustes.cfg, ritmo.csv). La que falla acompañada se repite una vez sola al final: si
pasa queda como «inestable bajo carga» (no cuenta como fallo; su primer registro queda en
<nombre>.paralelo.log). Las de SOLAS no se reparten. Sin la opción (N = 1) corren de a una, en orden
alfabético y sobre la carpeta de datos de siempre.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import time

RAIZ = Path(__file__).resolve().parents[1]
JUEGO = RAIZ / "juego"
TOPE = 600
LENTA = 300
PENDIENTE = re.compile(r"^(?:WARNING: )?PENDIENTE\b[ :|]*(.*)", re.MULTILINE)

# Con --paralelo estas no se reparten: corren de a una al final, sin compañía. Nombre → motivo.
# Va acá la que necesita ventana o la que queda «inestable bajo carga» más de una vez.
SOLAS = {}

# Segundos de cada prueba sola, para repartir las largas primero en una copia recién bajada. Lo que mide
# cada corrida en paralelo (juego/.godot/verificar_demo.json, se escribe solo) pisa esta tabla, y la que
# no figura en ninguna de las dos va primera.
SEGUNDOS = {}


def casos():
    for archivo in sorted((RAIZ / "juego/pruebas").glob("prueba_*.gd")):
        args = ["--script", "res://pruebas/" + archivo.name]
        if archivo.stem == "prueba_coplanares":
            args.extend(["--", "--sin-fundir"])
        yield archivo.stem, args
    yield "general", ["--", "--prueba"]


def importacion_vencida():
    """Qué le falta a juego/.godot/imported: un destino que no está o una fuente que cambió después de importarla."""
    for ficha in JUEGO.rglob("*.import"):
        if ".godot" in ficha.parts:
            continue
        texto = ficha.read_text(encoding="utf-8", errors="replace")
        destinos = re.search(r"^dest_files=\[(.*)\]", texto, re.MULTILINE)
        for destino in re.findall(r'"res://([^"]+)"', destinos[1] if destinos else ""):
            if not (JUEGO / destino).exists():
                return "falta " + destino
            sello = re.match(r"(.*-[0-9a-f]{32})\.", destino)
            fuente = ficha.with_suffix("")
            if sello and fuente.exists() and (JUEGO / (sello[1] + ".md5")).exists():
                anotado = (JUEGO / (sello[1] + ".md5")).read_text(encoding="utf-8", errors="replace")
                if 'source_md5="%s"' % hashlib.md5(fuente.read_bytes()).hexdigest() not in anotado:
                    return "cambió " + str(fuente.relative_to(JUEGO))
    return ""


def importar(godot, carpeta):
    """Una sola importación antes de repartir: el juego no importa al arrancar y dos Godot no deben hacerlo a la vez."""
    motivo = importacion_vencida()
    if not motivo:
        return
    print("Importando recursos (%s)" % motivo, flush=True)
    with (carpeta / "importacion.log").open("w", encoding="utf-8") as archivo:
        subprocess.run([godot, "--headless", "--import", "--path", str(JUEGO)], cwd=RAIZ, timeout=TOPE,
                       stdout=archivo, stderr=subprocess.STDOUT)
    motivo = importacion_vencida()
    if motivo:
        print("La importación quedó incompleta (%s). Ver importacion.log" % motivo, flush=True)


def main():
    pruebas = dict(casos())
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--solo", nargs="+", choices=pruebas)
    cli.add_argument("--salida", type=Path)
    cli.add_argument("--campana", choices=["desvio", "dias"],
                     help="la campaña que corre mientras conviven los dos directores (turno.gd); "
                          "las pruebas de una trama fijan la suya con la marca tn_campana")
    cli.add_argument("--paralelo", type=int, default=1, metavar="N",
                     help="pruebas a la vez, cada una con su carpeta de datos de usuario (1: de a una, como siempre)")
    args = cli.parse_args()
    if args.paralelo < 1:
        cli.error("--paralelo va de 1 en adelante")
    carpeta = args.salida or Path(tempfile.mkdtemp(prefix="madrugada-"))
    carpeta.mkdir(exist_ok=True, parents=True)
    print("Registros en", carpeta, flush=True)
    godot = os.getenv("GODOT") or shutil.which("godot") or "/Applications/Godot.app/Contents/MacOS/Godot"
    base = [godot, "--path", str(RAIZ / "juego"), "--headless", "--fixed-fps", "30"]
    importar(godot, carpeta)
    entorno = dict(os.environ)
    if args.campana:
        entorno["MADRUGADA_CAMPANA"] = args.campana
        print("Campaña:", args.campana, flush=True)
    fallos = []
    inestables = []
    lentas = []
    pendientes = []
    hechas = []
    inicio = time.monotonic()

    def correr(nombre, datos=None):
        """Corre una prueba. Con `datos`, user:// queda en esa carpeta, que se borra al terminar."""
        propio = entorno
        if datos:
            datos.mkdir(parents=True, exist_ok=True)
            # Godot arma user:// con HOME en macOS, con XDG_DATA_HOME (o HOME) en Linux y con APPDATA en Windows.
            aparte = {"APPDATA": str(datos)} if os.name == "nt" else {"HOME": str(datos), "XDG_DATA_HOME": str(datos)}
            propio = dict(entorno, **aparte)
        log = carpeta / (nombre + ".log")
        antes = time.monotonic()
        with log.open("w", encoding="utf-8") as archivo:
            try:
                r = subprocess.run(base + pruebas[nombre], cwd=RAIZ, timeout=TOPE, env=propio,
                                   stdout=archivo, stderr=subprocess.STDOUT)
                codigo = r.returncode
            except subprocess.TimeoutExpired:
                codigo = 124
        segundos = time.monotonic() - antes
        if datos:
            shutil.rmtree(datos, ignore_errors=True)
        salida = log.read_text(encoding="utf-8", errors="replace")
        error = re.search(r"^(?:SCRIPT ERROR:|ERROR:|FALLÓ).*", salida, re.MULTILINE)
        ok = not codigo and not error
        return ok, error[0] if error else codigo, segundos, ok and PENDIENTE.search(salida)

    def anotar(nombre, ok, detalle, segundos, pendiente, nota="", cuenta=True):
        """La línea de cada prueba. `cuenta` es falso en el intento acompañado que se va a repetir."""
        hechas.append(segundos)
        if cuenta:
            if not ok:
                fallos.append(nombre)
            if pendiente:
                pendientes.append((nombre, pendiente[1].strip()))
            if segundos >= LENTA:
                lentas.append((nombre, segundos))
        print(nombre.ljust(ancho), ("PENDIENTE" if pendiente else "OK" if ok else "FALLÓ").ljust(9), detalle,
              "%.0f s" % segundos, "(¡lenta!)" if segundos >= LENTA else "", nota, flush=True)

    elegidas = list(args.solo or pruebas)
    ancho = max(map(len, elegidas))
    if args.paralelo == 1:
        for nombre in elegidas:
            anotar(nombre, *correr(nombre))
    else:
        raiz_datos = Path(tempfile.mkdtemp(prefix="madrugada-datos-"))
        guardado = JUEGO / ".godot/verificar_demo.json"
        try:
            medidas = dict(json.loads(guardado.read_text(encoding="utf-8")))
        except (OSError, ValueError):
            medidas = {}
        juntas = sorted((n for n in elegidas if n not in SOLAS),
                        key=lambda n: -medidas.get(n, SEGUNDOS.get(n, TOPE)))
        solas = [n for n in elegidas if n in SOLAS]
        repetir = []
        print("%d pruebas de a %d, las largas primero%s. Datos de usuario de cada proceso en %s"
              % (len(juntas), args.paralelo, " y %d solas al final" % len(solas) if solas else "", raiz_datos),
              flush=True)
        pileta = ThreadPoolExecutor(args.paralelo)
        try:
            tandas = {pileta.submit(correr, n, raiz_datos / n): n for n in juntas}
            for tanda in as_completed(tandas):
                nombre = tandas[tanda]
                ok, detalle, segundos, pendiente = tanda.result()
                cuenta = "[%d/%d]" % (len(hechas) + 1, len(elegidas))
                anotar(nombre, ok, detalle, segundos, pendiente,
                       cuenta if ok else cuenta + " se repite sola al final", ok)
                if ok:
                    medidas[nombre] = round(segundos, 1)
                else:
                    repetir.append(nombre)
        finally:
            pileta.shutdown(wait=True, cancel_futures=True)
        if solas:
            print("Solas, sin compañía (%d):" % len(solas), flush=True)
        for nombre in solas:
            anotar(nombre, *correr(nombre, raiz_datos / nombre), "[%s]" % SOLAS[nombre])
        if repetir:
            print("Repetición a solas de las que fallaron acompañadas (%d):" % len(repetir), flush=True)
        for nombre in sorted(repetir):
            (carpeta / (nombre + ".log")).replace(carpeta / (nombre + ".paralelo.log"))
            resultado = correr(nombre, raiz_datos / nombre)
            anotar(nombre, *resultado, "inestable bajo carga" if resultado[0] else "")
            if resultado[0]:
                inestables.append(nombre)
        shutil.rmtree(raiz_datos, ignore_errors=True)
        try:
            guardado.with_suffix(".tmp").write_text(json.dumps(medidas, indent=0, sort_keys=True), encoding="utf-8")
            guardado.with_suffix(".tmp").replace(guardado)
        except OSError:
            pass
    print("Total %.0f s" % (time.monotonic() - inicio),
          "(%.0f s sumando las pruebas, de a %d)" % (sum(hechas), args.paralelo) if args.paralelo > 1 else "",
          flush=True)
    if fallos:
        print("Fallaron (%d):" % len(fallos), " ".join(fallos))
    if inestables:
        print("Inestables bajo carga (%d): fallaron acompañadas y pasaron solas." % len(inestables))
        for nombre in inestables:
            print("  %s  ver %s.paralelo.log" % (nombre, nombre))
    if lentas:
        print("Pasaron de %d s (el tope es %d): partirlas, no recortarlas." % (LENTA, TOPE))
        for nombre, segundos in lentas:
            print("  %s  %.0f s" % (nombre, segundos))
    if pendientes:
        print("Pendientes con dueño (%d):" % len(pendientes))
        for nombre, detalle in pendientes:
            print("  %s  %s" % (nombre, detalle))
    return int(len(fallos) > 0)


if __name__ == "__main__":
    raise SystemExit(main())
