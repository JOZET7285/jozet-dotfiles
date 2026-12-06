#!/bin/bash

CONFIG_DIR="$HOME/.local/share/jzt/config"
mkdir -p "$CONFIG_DIR"

# Opción A: Extraer con jq desde rice-settings.json (más robusto si tienes jq instalado)
if command -v jq >/dev/null 2>&1 && [ -f "$HOME/.config/hypr/rice-settings.json" ]; then
    WALLPAPER=$(jq -r '.theme.wallpaper_path // empty' "$HOME/.config/hypr/rice-settings.json")
fi

# Opción B (Fallback): Si no se obtuvo con jq, extraerlo directamente de datos.lua
if [ -z "$WALLPAPER" ]; then
    DATOS_FILE="$CONFIG_DIR/datos.lua"
    [ ! -f "$DATOS_FILE" ] && DATOS_FILE="$HOME/.config/hypr/lua/datos.lua"
    
    WALLPAPER=$(awk -F'["'\'']' '/wallpapers *= *\{/ {print $2}' "$DATOS_FILE")
fi

# Expandir ~ si viniera con tilde
WALLPAPER="${WALLPAPER/#\~/$HOME}"

# Comprobación de que la ruta exista
if [ ! -f "$WALLPAPER" ]; then
    echo "Error: No se encontró la imagen en '$WALLPAPER'"
    exit 1
fi

# Obtener extensión original (.gif, .png, etc.)
EXT="${WALLPAPER##*.}"
TEMP_A="$CONFIG_DIR/awww_ws_a.$EXT"
TEMP_B="$CONFIG_DIR/awww_ws_b.$EXT"

ln -sf "$WALLPAPER" "$TEMP_A"
ln -sf "$WALLPAPER" "$TEMP_B"

# Iniciar awww-daemon si no está activo
if ! pgrep -x "awww-daemon" > /dev/null; then
    awww-daemon &
    sleep 0.5
fi

awww img "$TEMP_A"

prev_ws=1
current_target="$TEMP_B"

SOCKET="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

socat -U - UNIX-CONNECT:"$SOCKET" | while read -r line; do
    case "$line" in
        workspace*)
            next_ws=$(echo "$line" | cut -d'>' -f3 | cut -d',' -f1)

            if [[ "$next_ws" =~ ^[0-9]+$ ]] && [ "$next_ws" -ne "$prev_ws" ]; then
                if [ "$next_ws" -gt "$prev_ws" ]; then
                    angle=0
                else
                    angle=180
                fi

                awww img "$current_target" \
                    --transition-type wipe \
                    --transition-angle "$angle" \
                    --transition-step 90 \
                    --transition-fps 60

                if [ "$current_target" = "$TEMP_A" ]; then
                    current_target="$TEMP_B"
                else
                    current_target="$TEMP_A"
                fi

                prev_ws="$next_ws"
            fi
            ;;
    esac
done