#!/bin/bash
# toggle-transparency: Cambia la opacidad global de las ventanas de Hyprland usando la API de Lua

CURRENT_OPACITY=$(hyprctl getoption decoration:active_opacity | awk '/float:/ {print $2}')

if [ "$CURRENT_OPACITY" = "1.000000" ]; then
    # Restaurar opacidad por defecto (activa 0.9, inactiva 0.7)
    hyprctl eval "hl.config({ decoration = { active_opacity = 0.9, inactive_opacity = 0.7 } })"
else
    # Volver todo opaco (activa 1.0, inactiva 1.0)
    hyprctl eval "hl.config({ decoration = { active_opacity = 1.0, inactive_opacity = 1.0 } })"
fi
