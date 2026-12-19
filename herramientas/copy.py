#!/usr/bin/env python3
"""Revisa los textos del juego y arma el índice para saltar entre el guion y el código.

Uso:
  python3 herramientas/copy.py            valida y regenera juego/copy/INDICE.md
  python3 herramientas/copy.py --sueltos  además lista todos los literales sospechosos

Revisa:
  - claves usadas con Copy.t("...") que no están en juego/copy/textos.md
  - claves del guion que ningún script usa (es un error, salvo las de la lista blanca SIN_USO_PERMITIDAS)
  - variables {x} del texto que la llamada no completa, o que completa de más
  - literales con pinta de texto visible que quedaron fuera del guion
  - plata de 2006: montos en miles ("$ 4.500", "20 mil", "mil pesos", "lucas") en el guion y en los
    generadores de afiches, carteles y etiquetas, salvo los de la lista blanca MILES_PERMITIDOS

Salida:
  juego/copy/INDICE.md  cada clave con su línea en textos.md y los archivo:línea donde se usa

Las claves que viven en datos: un archivo `*_datos.gd` guarda la clave completa como literal entre comillas
(una bandeja de mensajes, una tabla de placas). Ahí cuenta como uso cualquier literal que coincida exactamente
con una clave definida. No hay reglas por prefijo ni claves armadas por concatenación.

Sale con código 1 si falta alguna clave, hay variables que no cierran, una clave se repite, aparece plata en
miles o queda una clave sin uso: un texto que nadie muestra se borra del guion o entra, con su motivo, en
SIN_USO_PERMITIDAS.
"""
import re
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
JUEGO = RAIZ / "juego"
TEXTOS = JUEGO / "copy/textos.md"
INDICE = JUEGO / "copy/INDICE.md"
# Pruebas, panel de desarrollo y diagnósticos no muestran texto al jugador.
FUERA = re.compile(r"^(prueba_|dev|escenas_dev|areas_dev|capturas_|medir_|diagnostico_|ensayo|copy\.gd)")
CLAVE = re.compile(r"^`([a-z0-9_.]+)`$")
USO = re.compile(r'Copy\.t\(\s*"([a-z0-9_.]+)"')
# Archivos de datos: ahí la clave va entera como literal y cuenta como uso si está definida.
DATOS = "_datos.gd"
VARIABLE = re.compile(r"\{(\w+)\}")
# Llamadas que muestran texto: si reciben un literal, se avisa siempre.
VISIBLES = re.compile(r"(aviso|hablar|ver|label|_text|rotulo|boton|texto|interruptor|barra|relato|corte|diario|final|dialogo|celular)\($")
# Textos que quedan en el código a propósito (formato, ids que también se muestran, datos generados).
PERMITIDOS = {
    "[%s]  ", "[ x ]  ", "[    ]  ", "[ x ]    ", "[    ]    ", "x  ", "□  ", "  >  ", "     ",
    "--:--", "88888888", "LMMJVSD",
}
# Noviembre de 2006: la nafta a $ 1,89, una gaseosa grande a $ 3,80. Un monto en miles casi siempre es
# plata de otra época. Lo que sí vale miles va acá, con su archivo y el texto exacto (docs/diseno/PRECIOS-2006.md).
PLATA = [JUEGO / "copy/textos.md", RAIZ / "herramientas/afiches.py", RAIZ / "herramientas/carteles.py",
    RAIZ / "herramientas/etiquetas.py"]
MILES = re.compile(
    r"\$\s?\d{1,3}(?:\.\d{3})+|\$\s?\d{4,}|\b\d+(?:[.,]\d+)?\s?mil\b|\bmil\s+(?:pesos|mangos|del\s+ala)\b"
    r"|\b(?:lucas?|luquitas?|palos\s+verdes)\b")
MILES_PERMITIDOS = {
    ("herramientas/afiches.py", "$ 4.500"),  # Falcon 81 usado, clasificado del shop
}


# Claves del guion que ningún script usa y aun así se quedan. Cada una con su motivo: la lista es mínima y
# explícita, y una clave que está acá y sí se usa también es un error (la lista no junta polvo).
SIN_USO_PERMITIDAS = {}


def revisar_plata():
    """Montos en miles fuera de la lista blanca: [archivo:línea  texto]."""
    fuera = []
    for f in PLATA:
        rel = f.relative_to(RAIZ).as_posix()
        for n, linea in enumerate(f.read_text(encoding="utf-8").split("\n"), 1):
            for m in MILES.finditer(linea):
                if (rel, m.group(0)) not in MILES_PERMITIDOS:
                    fuera.append(f"{rel}:{n}  {m.group(0)!r}  en  {linea.strip()[:70]!r}")
    return fuera


def leer_textos():
    """Mismo formato que juego/copy.gd: devuelve {clave: (texto, línea)}."""
    datos = {}
    repetidas = []
    clave, desde, lineas = "", 0, []

    def guardar():
        if not clave:
            return
        while lineas and lineas[0] == "":
            lineas.pop(0)
        while lineas and lineas[-1] == "":
            lineas.pop()
        if clave in datos:
            repetidas.append(clave)
        datos[clave] = ("\n".join(lineas), desde)

    for n, crudo in enumerate(TEXTOS.read_text(encoding="utf-8").split("\n"), 1):
        linea = crudo.rstrip("\r").rstrip(" \t")
        m = CLAVE.match(linea)
        if m or linea.startswith("#"):
            guardar()
            clave, desde, lineas = (m.group(1), n, []) if m else ("", 0, [])
        elif clave and not linea.startswith(">"):
            lineas.append(linea)
    guardar()
    return datos, repetidas


def literales(src):
    """Literales de GDScript fuera de comentarios: (inicio, fin, prefijo, valor)."""
    i, n, out = 0, len(src), []
    while i < n:
        c = src[i]
        if c == "#":
            j = src.find("\n", i)
            i = n if j < 0 else j
            continue
        if c in "\"'":
            pre = src[i - 1] if i > 0 and src[i - 1] in "&^" else ""
            if src.startswith(c * 3, i):
                j = src.find(c * 3, i + 3)
                out.append((i, j + 3, pre, src[i + 3:j]))
                i = j + 3
                continue
            j = i + 1
            while src[j] != c:
                j += 2 if src[j] == "\\" else 1
            out.append((i, j + 1, pre, src[i + 1:j]))
            i = j + 1
            continue
        i += 1
    return out


def cierre(src, abre, marcas):
    """Índice del paréntesis que cierra al que está en `abre`, salteando literales."""
    prof, i = 0, abre
    while i < len(src):
        if i in marcas:
            i = marcas[i]
            continue
        if src[i] == "(":
            prof += 1
        elif src[i] == ")":
            prof -= 1
            if prof == 0:
                return i
        i += 1
    return len(src)


def parece_texto(v):
    if v in PERMITIDOS or v.startswith(("res://", "user://", "#")) or "shader_type" in v:
        return False
    letras = re.sub(r"\\[nt]|%[0-9.]*[dsf]|\{\w+\}", " ", v)
    palabras = re.findall(r"[A-Za-zÁÉÍÓÚÑáéíóúñü]{2,}", letras)
    if not palabras or re.fullmatch(r"[a-z0-9_/:.>\-%]+", v):
        return False
    return len(palabras) >= 2 or v[:1].isupper() or v[:1] in "¿¡—["


def main():
    sueltos_todos = "--sueltos" in sys.argv
    textos, repetidas = leer_textos()
    usos, problemas, sueltos = {}, [], []
    for f in sorted(JUEGO.glob("*.gd")):
        if FUERA.match(f.name):
            continue
        src = f.read_text(encoding="utf-8")
        rel = f.relative_to(RAIZ).as_posix()
        todos = literales(src)
        marcas = {a: b for a, b, _, _ in todos}
        for m in USO.finditer(src):
            linea = src.count("\n", 0, m.start()) + 1
            clave = m.group(1)
            usos.setdefault(clave, []).append(f"{rel}:{linea}")
            if clave not in textos:
                continue
            llamada = src[m.start():cierre(src, m.start() + len("Copy.t"), marcas)]
            dadas = set(re.findall(r'"(\w+)"\s*:', llamada[m.end() - m.start():]))
            # Las teclas ({tecla_usar}…) las completa Copy.t solo: ninguna llamada las pasa.
            pedidas = {v for v in VARIABLE.findall(textos[clave][0]) if not v.startswith("tecla_")}
            if pedidas != dadas and not ("%" in llamada and not dadas):
                problemas.append(f"{rel}:{linea}  {clave}: el texto pide {sorted(pedidas)} y el código da {sorted(dadas)}")
        en_datos = set()
        if f.name.endswith(DATOS):
            for a, b, pre, v in todos:
                if not pre and v in textos:
                    en_datos.add(a)
                    usos.setdefault(v, []).append(f"{rel}:{src.count(chr(10), 0, a) + 1}")
        for a, b, pre, v in todos:
            if pre or a in en_datos or not parece_texto(v):
                continue
            antes = src[max(0, a - 40):a]
            if re.search(r'Copy\.t\(\s*$', antes):
                continue
            visible = VISIBLES.search(antes.rstrip()) is not None
            linea = src.count("\n", 0, a) + 1
            if visible or sueltos_todos:
                sueltos.append(f"{rel}:{linea}  {v[:70]!r}")

    faltan = sorted(k for k in usos if k not in textos)
    sin_uso = [k for k in textos if k not in usos and k not in SIN_USO_PERMITIDAS]
    de_mas = [f"{k}  (está en SIN_USO_PERMITIDAS y {'se usa' if k in usos else 'no existe'})"
        for k in SIN_USO_PERMITIDAS if k in usos or k not in textos]
    plata = revisar_plata()
    escribir_indice(textos, usos)

    print(f"{len(textos)} textos en {TEXTOS.relative_to(RAIZ)}, {sum(len(u) for u in usos.values())} usos en el código.")
    for titulo, lista in [("Claves repetidas en textos.md", repetidas), ("Claves usadas sin definir", [f"{k}  ({', '.join(usos[k])})" for k in faltan]),
            ("Variables que no cierran", problemas), ("Plata en miles (pesos de 2006)", plata), ("Claves sin uso", [f"{k}  ({TEXTOS.relative_to(RAIZ)}:{textos[k][1]})" for k in sin_uso]),
            ("Lista blanca de claves sin uso, vencida", de_mas),
            ("Literales visibles fuera del guion" if not sueltos_todos else "Literales sospechosos", sueltos)]:
        if lista:
            print(f"\n{titulo} ({len(lista)}):")
            for x in lista:
                print("  " + x)
    print(f"\nÍndice: {INDICE.relative_to(RAIZ)}")
    return 1 if faltan or problemas or repetidas or plata or sin_uso or de_mas else 0


def escribir_indice(textos, usos):
    out = ["# Índice de textos", "",
        "Generado por `python3 herramientas/copy.py`. No se edita a mano.", "",
        "Cada clave lleva a su texto en `textos.md` y a los lugares del código que la usan.", ""]
    for linea, contenido in enumerate(TEXTOS.read_text(encoding="utf-8").splitlines(), 1):
        if contenido.startswith("##"):
            out.extend(["", contenido, ""])
            continue
        m = CLAVE.fullmatch(contenido.rstrip())
        if not m:
            continue
        clave = m.group(1)
        if clave not in textos:
            continue
        donde = []
        for referencia in usos.get(clave, []):
            archivo, numero = referencia.rsplit(":", 1)
            donde.append(f"[{Path(archivo).name} L{numero}](../../{archivo}#L{numero})")
        destino = ", ".join(donde) or "sin uso"
        out.append(f"- [`{clave}`](textos.md#L{linea}) · {destino}")
    INDICE.write_text("\n".join(out) + "\n", encoding="utf-8")


if __name__ == "__main__":
    sys.exit(main())
