#!/bin/zsh
cd "$(dirname "$0")/juego" || exit 1
engine="/Applications/Godot.app/Contents/MacOS/Godot"
if [[ ! -x "$engine" ]]; then
    engine="$(command -v godot)"
fi
if [[ ! -x "$engine" ]]; then
    echo "Abrí juego/project.godot en Godot 4.6 para jugar."
    exit 1
fi
if [[ ! -d .godot/imported ]]; then
    "$engine" --headless --import --path "$PWD" || exit 1
fi
exec "$engine" --path "$PWD" "$@"
