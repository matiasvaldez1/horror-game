"""Edición por clave. Conserva la estructura del Markdown que lee copy.gd."""
import hashlib
import json
import os
import re
import tempfile
from collections import Counter
from pathlib import Path
from threading import Lock

CLAVE = re.compile(r"^`([a-z0-9_.]+)`$")
VARIABLE = re.compile(r"\{\w+\}|%(?:[0-9.]*[dsf]|%)")
ESTADOS = ("pendiente", "aprobado", "quitar")


class Conflicto(ValueError):
    pass


def leer(contenido):
    """Posiciones en caracteres, incluyendo CRLF si el archivo viene de Windows."""
    lineas = contenido.splitlines(keepends=True)
    datos = {}
    capitulo, escena, bloque = "", "", ""
    notas = []
    actual = None
    inicio = 0
    for numero, cruda in enumerate(lineas, 1):
        linea = cruda.rstrip("\r\n \t")
        clave = CLAVE.fullmatch(linea)
        if linea.startswith("#") or clave:
            actual = None
            if linea.startswith("#"):
                nivel = len(linea) - len(linea.lstrip("#"))
                nombre = linea[nivel:].strip()
                if nivel == 2:
                    capitulo, escena = nombre, ""
                if nivel <= 3:
                    bloque = ""
                if nivel == 3:
                    escena = nombre
                if nivel == 4:
                    bloque = nombre
                notas = []
            else:
                k = clave[1]
                if k in datos:
                    raise ValueError("Clave repetida en el guion: " + k)
                actual = dict(clave=k, linea=numero, capitulo=capitulo, escena=escena or capitulo,
                              bloque=bloque, contexto="\n".join(notas), notas=[], contenido=[])
                datos[k] = actual
        elif linea.startswith(">"):
            (actual["notas"] if actual else notas).append(linea[1:].strip())
        elif actual:
            actual["contenido"].append((inicio, inicio + len(cruda.rstrip("\r\n")), linea))
        inicio += len(cruda)
    for fila in datos.values():
        partes = fila.pop("contenido")
        while partes and not partes[0][2]:
            partes.pop(0)
        while partes and not partes[-1][2]:
            partes.pop()
        if not partes:
            raise ValueError("Falta texto en " + fila["clave"])
        fila["texto"] = "\n".join(p[2] for p in partes)
        fila["desde"], fila["hasta"] = partes[0][0], partes[-1][1]
        fila["notas"] = "\n".join(fila["notas"])
    return datos


def reemplazar(fuente, fila, texto):
    if not texto.strip():
        raise ValueError("Cada clave necesita texto. Para proponer un corte, marcá «Para quitar».")
    if any(s.startswith(("#", ">")) or CLAVE.fullmatch(s) for s in texto.split("\n")):
        raise ValueError("Hay una línea que el juego leería como título, comentario o clave.")
    if (Counter(VARIABLE.findall(texto)) != Counter(VARIABLE.findall(fila["texto"]))
            or re.findall(r"[{}]", texto) != re.findall(r"[{}]", fila["texto"])):
        raise ValueError("Conservá las variables del original. " + " ".join(VARIABLE.findall(fila["texto"])))
    tramo = fuente[fila["desde"]:fila["hasta"]]
    if any(s.startswith(">") for s in tramo.splitlines()):
        raise ValueError("Hay una nota entre párrafos. Movela antes del texto en el archivo.")
    salto = "\r\n" if "\r\n" in fuente else "\n"
    return fuente[:fila["desde"]] + texto.replace("\n", salto) + fuente[fila["hasta"]:]


def atomico(ruta, contenido):
    ruta.parent.mkdir(exist_ok=True, parents=True)
    with tempfile.NamedTemporaryFile(dir=ruta.parent, delete=False) as f:
        temporal = Path(f.name)
        try:
            f.write(contenido.encode("utf-8"))
            f.flush()
            os.fsync(f.fileno())
            f.close()
            if ruta.exists():
                temporal.chmod(ruta.stat().st_mode & 0o777)
            os.replace(temporal, ruta)
        finally:
            f.close()
            temporal.unlink(missing_ok=True)


def version(texto):
    return hashlib.sha256(texto.encode("utf-8")).hexdigest()


class Guion:
    def __init__(self, raiz):
        self.archivo = raiz / "juego/copy/textos.md"
        self.revisiones = raiz / ".editor-guion/revision.json"
        self.lock = Lock()

    def cargar(self):
        fuente = self.archivo.read_bytes().decode("utf-8")
        notas = json.loads(self.revisiones.read_text(encoding="utf-8")) if self.revisiones.exists() else {}
        return fuente, notas

    @staticmethod
    def presentar(fila, notas):
        meta = notas.get(fila["clave"], {})
        estado = meta.get("estado", "pendiente")
        if meta.get("huella") != version(fila["texto"]):
            estado = "pendiente"
        return dict(fila, estado=estado, comentario=meta.get("comentario", ""),
                    historial=meta.get("historial", []))

    def listar(self):
        with self.lock:
            fuente, notas = self.cargar()
            return [self.presentar(f, notas) for f in leer(fuente).values()]

    def guardar(self, pedido):
        with self.lock:
            fuente, notas = self.cargar()
            filas = leer(fuente)
            clave = pedido["clave"]
            if clave not in filas:
                raise Conflicto("Cambió la clave del texto.")
            fila = self.presentar(filas[clave], notas)
            campos = ["texto", "estado", "comentario"]
            if any(fila[k] != pedido["base"][k] for k in campos):
                raise Conflicto("Esta línea cambió en otra ventana o en el archivo.")
            if not all(isinstance(pedido[k], str) for k in campos) or pedido["estado"] not in ESTADOS:
                raise ValueError("Datos de revisión inválidos.")
            texto = "\n".join(x.rstrip(" \t") for x in pedido["texto"].split("\n")).strip("\n")
            cambia = texto != fila["texto"]
            historial = fila["historial"]
            nueva = fuente
            if cambia:
                nueva = reemplazar(fuente, fila, texto)
                revisada = leer(nueva)
                if list(revisada) != list(filas) or revisada[clave]["texto"] != texto:
                    raise ValueError("No se puede leer el cambio sin alterar el formato.")
                historial = [fila["texto"]] + [x for x in historial if x not in (fila["texto"], texto)]
                fila = revisada[clave]
            notas[clave] = dict(estado=pedido["estado"], comentario=pedido["comentario"],
                                huella=version(texto), historial=historial[:30])
            if self.archivo.read_bytes() != fuente.encode("utf-8"):
                raise Conflicto("El guion cambió mientras guardabas.")
            # Primero se resguarda la versión anterior, fuera de la carpeta de Godot.
            atomico(self.revisiones, json.dumps(notas, ensure_ascii=False, indent=2) + "\n")
            if cambia:
                atomico(self.archivo, nueva)
            return self.presentar(fila, notas)
