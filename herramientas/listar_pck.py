#!/usr/bin/env python3
"""Lista los archivos de un paquete de Godot 4 (.pck suelto, .exe con el paquete adentro o .app).

Uso:
  python3 herramientas/listar_pck.py "exportar/Turno Noche.exe"
  python3 herramientas/listar_pck.py "exportar/Turno Noche.app" --prohibidos

--prohibidos sale con código 1 si el paquete trae pruebas/, medicion/ o el panel de desarrollo
(dev.gd, escenas_dev.gd, areas_dev.gd), que el release no tiene que llevar.
"""
import glob
import os
import struct
import sys

MAGIA = b"GDPC"
PROHIBIDOS = ("pruebas/", "medicion/", "dev.gd", "escenas_dev.gd", "areas_dev.gd")


def _u32(f):
	return struct.unpack("<I", f.read(4))[0]


def _u64(f):
	return struct.unpack("<Q", f.read(8))[0]


def _inicio(f, ruta):
	"""Dónde empieza el paquete: al principio de un .pck o al final de un ejecutable con el paquete pegado."""
	if f.read(4) == MAGIA:
		return 0
	f.seek(-4, os.SEEK_END)
	if f.read(4) != MAGIA:
		raise SystemExit(f"{ruta}: no tiene un paquete de Godot")
	f.seek(-12, os.SEEK_END)
	tam = _u64(f)
	return f.tell() - 8 - tam


def listar(ruta):
	if os.path.isdir(ruta):
		paquetes = glob.glob(os.path.join(ruta, "Contents", "Resources", "*.pck"))
		if not paquetes:
			raise SystemExit(f"{ruta}: no encuentro Contents/Resources/*.pck")
		ruta = paquetes[0]
	with open(ruta, "rb") as f:
		base = _inicio(f, ruta)
		f.seek(base)
		if f.read(4) != MAGIA:
			raise SystemExit(f"{ruta}: cabecera inválida")
		version = _u32(f)
		f.read(12)  # versión de Godot
		banderas = _u32(f)
		_u64(f)  # base de los archivos
		if banderas & 1:
			raise SystemExit(f"{ruta}: el directorio está cifrado")
		if version >= 3:
			directorio = _u64(f)
			f.seek(base + directorio)
		else:
			f.read(16 * 4)
		cantidad = _u32(f)
		nombres = []
		for _ in range(cantidad):
			largo = _u32(f)
			nombres.append(f.read(largo).rstrip(b"\0").decode("utf-8"))
			f.read(8 + 8 + 16 + (4 if version >= 2 else 0))
		return [n[len("res://"):] if n.startswith("res://") else n for n in nombres]


def main():
	args = [a for a in sys.argv[1:] if not a.startswith("--")]
	if len(args) != 1:
		raise SystemExit(__doc__)
	nombres = listar(args[0])
	malos = [n for n in nombres if any(n.startswith(p) or os.path.basename(n).split(".")[0] + ".gd" == p for p in PROHIBIDOS)]
	if "--prohibidos" in sys.argv:
		print(f"{len(nombres)} archivos en el paquete")
		for n in malos:
			print("SOBRA", n)
		print("Sin pruebas, medicion ni panel de desarrollo" if not malos else f"{len(malos)} archivos de desarrollo")
		sys.exit(1 if malos else 0)
	print("\n".join(sorted(nombres)))


if __name__ == "__main__":
	main()
