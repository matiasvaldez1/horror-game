#!/usr/bin/env python3
"""Editor local de Madrugada. Python 3.9+, sin dependencias."""
import argparse
import json
from http.client import HTTPConnection, HTTPException
from hashlib import sha256
import subprocess
import sys
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from guion import Conflicto, Guion

AQUI = Path(__file__).resolve().parent
RAIZ = AQUI.parents[1]
PROYECTO = sha256(str(RAIZ).encode("utf-8")).hexdigest()
RECURSOS = {
    "/": (AQUI / "index.html", "text/html; charset=utf-8"),
    "/editor.css": (AQUI / "editor.css", "text/css"),
    "/editor.js": (AQUI / "editor.js", "text/javascript; charset=utf-8"),
    "/escenas.js": (AQUI / "escenas.js", "text/javascript; charset=utf-8"),
    "/marca.svg": (RAIZ / "juego/logotipo.svg", "image/svg+xml"),
    "/voz.ttf": (RAIZ / "juego/fuentes/Cousine-Bold.ttf", "font/ttf"),
    "/hud.ttf": (RAIZ / "juego/fuentes/BarlowSemiCondensed-Medium.ttf", "font/ttf"),
}
for lugar in ("tarde_shop", "tarde_llegada", "apagon_shop", "niebla_playon", "sendero", "tajamar", "corte_shop"):
    fondo = RAIZ / "docs/auditorias/4.0/extras_vistas" / ("vista_" + lugar + "_alta.png")
    RECURSOS["/" + lugar + ".png"] = (fondo, "image/png")


class Editor(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def enviar(self, datos, tipo="application/json; charset=utf-8", codigo=200):
        cuerpo = datos if isinstance(datos, bytes) else json.dumps(datos, ensure_ascii=False).encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", tipo)
        self.send_header("Content-Length", str(len(cuerpo)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Content-Security-Policy", "default-src 'self'; style-src 'self' 'unsafe-inline'; "
                         "frame-ancestors 'none'; base-uri 'none'; form-action 'none'")
        self.end_headers()
        self.wfile.write(cuerpo)

    def valido(self):
        return self.headers.get("Host") == self.server.host and self.headers.get("Sec-Fetch-Site") != "cross-site"

    def do_GET(self):
        if not self.valido():
            return self.send_error(403)
        try:
            if self.path == "/proyecto":
                return self.enviar(PROYECTO)
            if self.path == "/guion":
                return self.enviar(self.server.guion.listar())
            if self.path in RECURSOS:
                ruta, tipo = RECURSOS[self.path]
                return self.enviar(ruta.read_bytes(), tipo)
            self.send_error(404)
        except (ValueError, OSError) as error:
            self.enviar({"error": str(error)}, codigo=500)

    def do_POST(self):
        if (not self.valido() or self.headers.get("Origin") != "http://" + self.server.host
                or self.headers.get_content_type() != "application/json"):
            return self.send_error(403)
        try:
            largo = int(self.headers.get("Content-Length", "0"))
            if not 0 < largo <= 262144:
                return self.send_error(413)
            pedido = json.loads(self.rfile.read(largo))
            if self.path == "/guardar":
                return self.enviar(self.server.guion.guardar(pedido))
            if self.path == "/validar":
                with self.server.guion.lock:
                    resultado = subprocess.run([sys.executable, "-X", "utf8", "herramientas/copy.py"], cwd=RAIZ,
                                               capture_output=True, text=True, encoding="utf-8", timeout=90)
                return self.enviar({"ok": resultado.returncode == 0, "informe": resultado.stdout + resultado.stderr})
            self.send_error(404)
        except Conflicto as error:
            self.enviar({"error": str(error)}, codigo=409)
        except (ValueError, KeyError, TypeError, OSError, subprocess.TimeoutExpired) as error:
            self.enviar({"error": str(error)}, codigo=400)


def iniciar(raiz=RAIZ, puerto=0):
    servidor = ThreadingHTTPServer(("127.0.0.1", puerto), Editor)
    servidor.host = "127.0.0.1:%s" % servidor.server_port
    servidor.guion = Guion(raiz)
    return servidor


def mismo_proyecto(puerto):
    conexion = HTTPConnection("127.0.0.1", puerto, timeout=1)
    try:
        conexion.request("GET", "/proyecto")
        respuesta = conexion.getresponse()
        return respuesta.status == 200 and json.loads(respuesta.read(128)) == PROYECTO
    except (OSError, HTTPException, ValueError):
        return False
    finally:
        conexion.close()


def abrir(host, sin_abrir):
    url = "http://" + host + "/"
    print("Madrugada · Editor de guion", url, flush=True)
    if not sin_abrir and not webbrowser.open(url):
        print("Abrí el enlace de arriba en tu navegador.", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sin-abrir", action="store_true")
    parser.add_argument("--puerto", type=int)
    args = parser.parse_args()
    if args.puerto is not None and not 0 <= args.puerto <= 65535:
        parser.error("El puerto debe estar entre 0 y 65535.")
    # Las copias en distintas carpetas nunca deben compartir el guion.
    puertos = [args.puerto] if args.puerto is not None else range(18423, 18433)
    for puerto in puertos:
        try:
            local = iniciar(puerto=puerto)
            break
        except OSError:
            if mismo_proyecto(puerto):
                print("El editor ya está abierto en otra terminal.")
                abrir(f"127.0.0.1:{puerto}", args.sin_abrir)
                return
    else:
        sys.exit("No hay un puerto disponible. Probá con --puerto 0.")
    with local:
        abrir(local.host, args.sin_abrir)
        print("Dejá esta ventana abierta. Ctrl+C para cerrar.", flush=True)
        try:
            local.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == "__main__":
    main()
