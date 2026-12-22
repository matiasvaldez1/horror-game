"""Pruebas del editor. No se escribe sobre el guion del proyecto."""
import json
import runpy
import tempfile
import unittest
from pathlib import Path

from guion import Conflicto, Guion, leer, reemplazar
from servidor import RAIZ, RECURSOS


class PruebaGuion(unittest.TestCase):
    def setUp(self):
        temporal = tempfile.TemporaryDirectory()
        self.addCleanup(temporal.cleanup)
        self.g = Guion(Path(temporal.name))
        self.g.archivo.parent.mkdir(parents=True)
        self.original = ("## Martes\r\n### La caja\r\n> Nota de escena\r\n\r\n`a`\r\n"
                         "> No mostrar\r\n¿Nico?\r\n\r\nDale.\r\n\r\n`b`\r\n[{tecla_usar}]  Cobrar\r\n")
        self.g.archivo.write_bytes(self.original.encode())

    def pedido(self, i=0, **cambios):
        fila = self.g.listar()[i]
        base = {k: fila[k] for k in ("texto", "comentario", "estado")}
        return dict(base, base=base, clave=fila["clave"], **cambios)

    def test_paridad_con_el_juego(self):
        copia = runpy.run_path(str(RAIZ / "herramientas/copy.py"))
        datos, repetidas = copia["leer_textos"]()
        self.assertFalse(repetidas)
        fuente = copia["TEXTOS"].read_bytes().decode()
        filas = leer(fuente)
        self.assertEqual({k: (x["texto"], x["linea"]) for k,x in filas.items()}, datos)
        for fila in filas.values():
            prueba = reemplazar(fuente, fila, fila["texto"])
            self.assertEqual(prueba, fuente, fila["clave"])
        for ruta, _ in RECURSOS.values():
            self.assertTrue(ruta.is_file(), ruta)

    def test_preserva_estructura_y_recupera_historial(self):
        fila = self.g.guardar(self.pedido(texto="¿Estás?\n\nChe."))
        self.assertEqual(fila["historial"], ["¿Nico?\n\nDale."])
        self.assertEqual(self.g.archivo.read_bytes(), self.original.replace("¿Nico?\r\n\r\nDale.", "¿Estás?\r\n\r\nChe.").encode())
        self.g.guardar(self.pedido(texto=fila["historial"][0]))
        self.assertEqual(self.g.archivo.read_bytes(), self.original.encode())

    def test_no_publica_notas(self):
        self.g.guardar(self.pedido(comentario="Revisar", estado="quitar"))
        self.assertEqual(self.g.archivo.read_bytes(), self.original.encode())
        self.assertEqual(json.loads(self.g.revisiones.read_text())["a"]["comentario"], "Revisar")
        self.assertEqual(self.g.listar()[0]["estado"], "quitar")

    def test_errores_no_tocan_archivo(self):
        for texto in ("", "\n", "Hola\n> comentario", "`otra`", "# escena", "{otra}", "Sin tecla"):
            with self.assertRaises(ValueError):
                self.g.guardar(self.pedido(1, texto=texto))
        self.assertEqual(self.g.archivo.read_bytes(), self.original.encode())

    def test_dos_ventanas_y_edicion_externa(self):
        vieja = self.pedido(texto="Otro cambio")
        otra = self.pedido(1, texto="Dale [{tecla_usar}]")
        self.g.guardar(self.pedido(estado="aprobado"))
        with self.assertRaises(Conflicto):
            self.g.guardar(vieja)
        vieja = self.pedido(texto="Desde el editor")
        self.g.archivo.write_bytes(self.original.replace("Dale.", "Desde afuera.").encode())
        self.g.guardar(otra)
        self.assertEqual(self.g.listar()[0]["estado"], "pendiente")
        with self.assertRaises(Conflicto):
            self.g.guardar(vieja)
        self.assertIn("Desde afuera.", self.g.listar()[0]["texto"])


if __name__ == "__main__":
    unittest.main()
