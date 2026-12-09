#!/usr/bin/env bash
# Reactiva el touchpad cuando el equipo vuelve de suspender (al abrir la tapa).
#
# Motivo: al cerrar la tapa, ciertos portátiles HP (Pavilion 15-ec1xxx, ELAN0718)
# envían el evento de "touchpad off". KWin/Plasma lo aplica y además lo guarda en
# ~/.config/kcminputrc (Enabled=false), por lo que el touchpad sigue apagado
# después de despertar. Este servicio lo vuelve a activar al salir de suspensión.
#
# Instalado por: dotfiles/kde-touchpad-lid-fix/install.sh
# Desinstalar:   systemctl --user disable --now touchpad-after-lid.service

set -u

enable_touchpad() {
    gdbus call --session --dest org.kde.touchpad \
               --object-path /modules/kded_touchpad \
               --method org.kde.touchpad.enable >/dev/null 2>&1 \
        || dbus-send --session --type=method_call --dest=org.kde.touchpad \
             /modules/kded_touchpad org.kde.touchpad.enable >/dev/null 2>&1
}

# PrepareForSleep(false) => el sistema ya despertó
gdbus monitor --system --dest org.freedesktop.login1 \
              --object-path /org/freedesktop/login1 2>/dev/null |
while IFS= read -r line; do
    case "$line" in
        *"PrepareForSleep (false"*)
            sleep 1
            enable_touchpad
            ;;
    esac
done
