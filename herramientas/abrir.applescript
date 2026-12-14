on run
    set miRuta to POSIX path of (path to me)
    set carpeta to do shell script "/usr/bin/dirname " & quoted form of miRuta
    set juego to carpeta & "/juego"
    try
        do shell script "test -f " & quoted form of (juego & "/project.godot") & " || { echo 'Dejá la aplicación junto a la carpeta juego.' >&2; exit 1; }"
        do shell script "test -x /Applications/Godot.app/Contents/MacOS/Godot || { echo 'Falta Godot en Aplicaciones.' >&2; exit 1; }"
        do shell script "cd " & quoted form of juego & " && if [ ! -d .godot/imported ]; then /Applications/Godot.app/Contents/MacOS/Godot --headless --import --path . ; fi"
        do shell script "/usr/bin/open -n -a /Applications/Godot.app --args --path " & quoted form of juego
    on error mensaje
        display alert "No se pudo abrir Turno Noche" message mensaje as critical
    end try
end run
