"""Resumen local de la última sesión de MADRUGADA, sin transmitir datos."""
import argparse
import csv
import os
import sys
from collections import Counter
from pathlib import Path


def archivo_local():
    if sys.platform == "darwin":
        base = Path.home() / "Library/Application Support"
    elif sys.platform == "win32":
        base = Path(os.environ["APPDATA"])
    else:
        base = Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local/share"))
    return base / ("godot" if sys.platform.startswith("linux") else "Godot") / "app_userdata/Turno Noche/ritmo.csv"


def reloj(t):
    m, s = divmod(round(t), 60)
    return f"{m:02d}:{s:02d}"


def resumir(filas):
    etapas = Counter()
    eventos = [f["evento"] for f in filas]
    for a, b in zip(filas, filas[1:]):
        etapas[a["etapa"]] += max(0, float(b["segundos"]) - float(a["segundos"]))
    print("Tiempo registrado hasta el último evento", reloj(float(filas[-1]["segundos"])))
    print("Última etapa", filas[-1]["etapa"])
    print("Tramos más largos")
    for nombre, t in etapas.most_common(6):
        print(f"  {reloj(t)}  {nombre}")
    for clave in ("zona", "inquietud", "perceptible", "espontaneo", "percibe", "opcion", "repite", "fallida", "rechazo", "final", "salida"):
        valores = [e.split(":", 1)[1] for e in eventos if e.startswith(clave + ":")]
        if valores:
            print(f"{clave} ({len(valores)})", ", ".join(valores))
    muestras = []
    fallidas = rechazos = 0
    tramos = []
    for evento in eventos:
        campos = evento.split(":")
        try:
            if campos[0] == "muestra" and len(campos) == 5:
                muestras.append(tuple(map(int, campos[1:])))
            elif campos[0] == "latido" and len(campos) == 9:
                fps, lentos, intentos, vacios, fallos, sin_respuesta, _ = map(int, campos[1:8])
                muestras.append((fps, lentos, intentos, vacios))
                fallidas += fallos
                rechazos += sin_respuesta
            elif campos[0] == "sin_progreso" and len(campos) == 4:
                tramos.append((int(campos[2]), campos[1], int(campos[3])))
        except ValueError:
            continue  # Puede faltar el final de la última línea tras un cierre forzado.
    if tramos:
        print("Intervalos más largos sin avanzar (incluyen esperas narrativas)")
        for segundos, etapa, quieto in sorted(tramos, reverse=True)[:4]:
            print(f"  {reloj(segundos)}  {etapa}  (quieto en toda la etapa {reloj(quieto)})")
    if muestras:
        print(f"Usos incompatibles {fallidas} · sin respuesta {rechazos}")
        fps, lentos, intentos, vacios = zip(*muestras)
        print("FPS de simulación por intervalo (mínimo)", min(fps))
        print("Cuadros de más de 50 ms", sum(lentos))
        print(f"Intentos sin blanco con manos libres {sum(vacios)} de {sum(intentos)}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archivo", nargs="?", type=Path, default=archivo_local())
    parser.add_argument("--todas", action="store_true", help="Mostrar cada sesión por separado")
    args = parser.parse_args()
    sesiones = {}
    try:
        with args.archivo.open(encoding="utf-8-sig", newline="") as archivo:
            for f in csv.DictReader(archivo):
                if f.get("evento") and f.get("sesion"):
                    sesiones.setdefault(f["sesion"], []).append(f)
    except OSError as error:
        parser.error(str(error))
    if not sesiones:
        parser.error("Todavía no hay partidas registradas.")
    for i, filas in enumerate(list(sesiones.values()) if args.todas else [list(sesiones.values())[-1]], 1):
        print(f"Partida {i}")
        resumir(filas)
