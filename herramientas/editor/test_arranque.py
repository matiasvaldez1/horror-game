"""Pruebas del comando de apertura, sin lanzar el navegador del usuario."""
import unittest
from unittest.mock import patch

import servidor


class PruebaArranque(unittest.TestCase):
    def test_abre_el_navegador_en_el_puerto_disponible(self):
        with patch("sys.argv", ["servidor.py"]), patch("webbrowser.open") as abrir, \
                patch.object(servidor, "mismo_proyecto", return_value=False), \
                patch.object(servidor, "iniciar") as iniciar:
            with servidor.ThreadingHTTPServer(("127.0.0.1", 0), servidor.Editor) as local:
                local.host = f"127.0.0.1:{local.server_port}"
                iniciar.side_effect = [OSError(), local]
                with patch.object(local, "serve_forever"):
                    servidor.main()
                self.assertEqual([c.kwargs["puerto"] for c in iniciar.call_args_list], [18423, 18424])
                abrir.assert_called_once_with("http://" + local.host + "/")

    def test_reutiliza_la_misma_carpeta(self):
        with patch("sys.argv", ["servidor.py"]), patch("webbrowser.open") as abrir, \
                patch.object(servidor, "mismo_proyecto", return_value=True), \
                patch.object(servidor, "iniciar", side_effect=OSError()) as iniciar:
            servidor.main()
            iniciar.assert_called_once_with(puerto=18423)
            abrir.assert_called_once_with("http://127.0.0.1:18423/")
