#!/bin/zsh
# Empaqueta la demo para repartir: firma ad hoc el .app, arma el LEEME del jugador y comprime los
# dos paquetes. Los .zip quedan fuera del repo (exportar/ y *.zip están en .gitignore).
#
# Uso, desde la raíz del repo:
#   herramientas/empaquetar.sh                  usa lo exportado en exportar/
#   herramientas/empaquetar.sh --exportar       exporta antes los dos presets en release
#   herramientas/empaquetar.sh --exportar /ruta/a/otra/carpeta
#
# El link de opinión sale de madrugada/feedback_url en juego/project.godot.
set -euo pipefail

raiz="${0:A:h:h}"
exportar=0
if [[ "${1:-}" == "--exportar" ]]; then
	exportar=1
	shift
fi
destino="${1:-$raiz/exportar}"
destino="${destino:A}"
engine="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
app="$destino/Turno Noche.app"
exe="$destino/Turno Noche.exe"

ajuste() {
	# Lee una clave de project.godot sin las comillas: ajuste <sección> <clave>
	awk -v sec="[$1]" -v clave="$2" '
		/^\[/ { dentro = ($0 == sec) }
		dentro && index($0, clave "=") == 1 { v = substr($0, length(clave) + 2); gsub(/^"|"$/, "", v); print v; exit }
	' "$raiz/juego/project.godot"
}

texto() {
	# El renglón que sigue a una clave de textos.md, como lo ve el jugador.
	awk -v clave="\`$1\`" 'encontrada && !/^>/ { print; exit } $0 == clave { encontrada = 1 }' "$raiz/juego/copy/textos.md"
}

version="$(ajuste application config/version)"
opinion="$(ajuste madrugada feedback_url)"
[[ -n "$version" ]] || { echo "No encuentro config/version en juego/project.godot" >&2; exit 1 }
mac_version="$(awk -F'"' '/^application\/short_version=/ { print $2 }' "$raiz/juego/export_presets.cfg")"
if [[ "$mac_version" != "$version" ]]; then
	echo "config/version ($version) y el preset de macOS ($mac_version) no coinciden" >&2
	exit 1
fi

if (( exportar )); then
	mkdir -p "$destino"
	[[ -x "$engine" ]] || { echo "No encuentro Godot en $engine (GODOT=/ruta/al/binario)" >&2; exit 1 }
	"$engine" --headless --path "$raiz/juego" --export-release "Windows" "$exe"
	"$engine" --headless --path "$raiz/juego" --export-release "macOS" "$app"
fi
[[ -d "$app" ]] || { echo "Falta $app: exportá primero o pasá --exportar" >&2; exit 1 }
[[ -f "$exe" ]] || { echo "Falta $exe: exportá primero o pasá --exportar" >&2; exit 1 }

# El release no lleva pruebas, mediciones ni el panel de desarrollo.
python3 "$raiz/herramientas/listar_pck.py" "$exe" --prohibidos
python3 "$raiz/herramientas/listar_pck.py" "$app" --prohibidos

# Un override.cfg olvidado al lado del ejecutable cambiaría ajustes del proyecto en la copia de todos.
for sobra in "$app/Contents/MacOS/override.cfg" "$destino/override.cfg"; do
	[[ ! -e "$sobra" ]] || { echo "Sobra $sobra: sacalo antes de empaquetar" >&2; exit 1 }
done

if [[ -z "$opinion" ]]; then
	echo "AVISO: madrugada/feedback_url está vacío: la demo sale sin link de opinión." >&2
	linea_opinion="Contale a quien te pasó la demo qué te dio miedo y dónde te trabaste."
else
	linea_opinion="Contanos qué te dio miedo, qué te aburrió y dónde te trabaste:
$opinion"
fi

# Firma ad hoc: sin cuenta de desarrollador, alcanza para que Apple Silicon la abra con clic derecho > Abrir.
xattr -cr "$app"
codesign --force --deep -s - "$app"
codesign --verify --deep --strict "$app"

leeme="$destino/LEEME.txt"
python3 - "$raiz/herramientas/LEEME-jugador.txt" "$leeme" "$version" "$linea_opinion" \
	"$(texto portada.autor)" "$(texto portada.desarrollo)" <<'PY'
import sys
plantilla, salida, version, opinion, autor, desarrollo = sys.argv[1:]
t = open(plantilla, encoding="utf-8").read()
t = t.format(version=version, opinion=opinion, autor=autor, desarrollo=desarrollo)
# Windows abre el LEEME con el Bloc de notas: fin de línea CRLF y BOM para los acentos.
open(salida, "w", encoding="utf-8-sig", newline="\r\n").write(t)
PY

nombre="MADRUGADA-El-Desvio-$version"
carpeta="MADRUGADA - El Desvío $version"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
for so in macOS Windows; do
	mkdir -p "$tmp/$so/$carpeta"
	cp "$leeme" "$tmp/$so/$carpeta/LEEME.txt"
done
ditto "$app" "$tmp/macOS/$carpeta/El Desvío.app"
cp "$exe" "$tmp/Windows/$carpeta/El Desvío.exe"
rm -f "$destino/$nombre-macOS.zip" "$destino/$nombre-Windows.zip"
# ditto conserva la firma y los permisos del .app; el de Windows es un zip común.
ditto -c -k --sequesterRsrc --keepParent "$tmp/macOS/$carpeta" "$destino/$nombre-macOS.zip"
(cd "$tmp/Windows" && zip -qr -X "$destino/$nombre-Windows.zip" "$carpeta")

echo
echo "Paquetes de la $version en $destino"
for z in "$destino/$nombre-macOS.zip" "$destino/$nombre-Windows.zip"; do
	echo "  ${z:t}  $(du -h "$z" | cut -f1)  sha256 $(shasum -a 256 "$z" | cut -c1-16)…"
done
