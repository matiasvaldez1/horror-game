#!/bin/sh
cd "$(dirname "$0")" || exit 1
if ! python3 -c 'import sys; sys.exit(sys.version_info < (3, 9))' 2>/dev/null; then
    echo 'Necesitás Python 3.9 o posterior. Descargalo desde https://www.python.org/downloads/' >&2
    exit 1
fi
exec python3 -X utf8 herramientas/editor/servidor.py "$@"
