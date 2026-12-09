#!/usr/bin/env bash
#
# Fix: en KDE Plasma 6 (Wayland) el touchpad se queda apagado tras cerrar la tapa
# en portátiles HP (ELAN0718). Plasma guarda "Enabled=false" en ~/.config/kcminputrc
# porque el firmware/EC envía el evento "touchpad off" al cerrar la tapa.
#
# Este script instala un servicio de usuario que vuelve a activar el touchpad
# cuando el sistema sale de suspensión (al abrir la tapa).
#
#   ./install.sh              instala o actualiza
#   ./install.sh --uninstall  desinstala
#   ./install.sh --help       ayuda
#
# No requiere root.

set -euo pipefail

APP="touchpad-after-lid"
HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${HOME}/.local/bin"
UNIT_DIR="${XDG_CONFIG_HOME:-${HOME}/.config}/systemd/user"
SRC_SH="${HERE}/${APP}.sh"
SRC_UNIT="${HERE}/${APP}.service"
DST_SH="${BIN_DIR}/${APP}.sh"
DST_UNIT="${UNIT_DIR}/${APP}.service"

if [[ -t 1 ]]; then
    RED=$'\033[0;31m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[0;33m'
    BLUE=$'\033[0;34m'; BOLD=$'\033[1m'; NC=$'\033[0m'
else
    RED=''; GREEN=''; YELLOW=''; BLUE=''; BOLD=''; NC=''
fi

info()  { echo -e "${BLUE}==>${NC} $*"; }
ok()    { echo -e "${GREEN}  ok${NC} $*"; }
warn()  { echo -e "${YELLOW}  !!${NC} $*"; }
err()   { echo -e "${RED}  xx${NC} $*" >&2; }

have() { command -v "$1" >/dev/null 2>&1; }

systemctl_user_ok() {
    have systemctl && systemctl --user show-environment >/dev/null 2>&1
}

kde_running() {
    have busctl && busctl --user status org.kde.touchpad >/dev/null 2>&1
}

enable_touchpad_now() {
    gdbus call --session --dest org.kde.touchpad \
            --object-path /modules/kded_touchpad \
            --method org.kde.touchpad.enable >/dev/null 2>&1 \
        || dbus-send --session --type=method_call --dest=org.kde.touchpad \
            /modules/kded_touchpad org.kde.touchpad.enable >/dev/null 2>&1
}

usage() {
    cat <<EOF
${BOLD}${APP}${NC} — reactiva el touchpad al abrir la tapa (KDE Plasma)

Uso:
  ./install.sh              instala o actualiza el servicio de usuario
  ./install.sh --uninstall  desinstala el servicio
  ./install.sh --help       muestra esta ayuda

Instala:
  ${DST_SH}
  ${DST_UNIT}
EOF
}

do_uninstall() {
    info "Desinstalando ${APP}"
    if systemctl_user_ok; then
        systemctl --user disable --now "${APP}.service" >/dev/null 2>&1 || true
    fi
    rm -f "${DST_SH}" "${DST_UNIT}"
    ok "archivos eliminados"
    if systemctl_user_ok; then
        systemctl --user daemon-reload || true
    fi
    warn "el touchpad queda como esté ahora (no se toca kcminputrc)"
    echo
    ok "listo"
}

do_install() {
    for f in "${SRC_SH}" "${SRC_UNIT}"; do
        [[ -f "$f" ]] || { err "falta ${f}"; exit 1; }
    done

    if ! have busctl || ! have gdbus; then
        err "faltan dependencias: busctl (systemd) y gdbus (glib2)"
        exit 1
    fi

    if ! [[ "${XDG_CURRENT_DESKTOP:-}" =~ KDE|Plasma ]]; then
        warn "no parece una sesión KDE Plasma (XDG_CURRENT_DESKTOP=${XDG_CURRENT_DESKTOP:-vacío})"
        warn "el fix está pensado para Plasma/KWin en Wayland; se instala igual"
    fi

    info "Instalando ${APP}"
    install -d "${BIN_DIR}" "${UNIT_DIR}"
    install -m 755 "${SRC_SH}" "${DST_SH}"
    install -m 644 "${SRC_UNIT}" "${DST_UNIT}"
    ok "${DST_SH}"
    ok "${DST_UNIT}"

    if systemctl_user_ok; then
        systemctl --user daemon-reload
        systemctl --user enable "${APP}.service" >/dev/null 2>&1 || true
        systemctl --user restart "${APP}.service" >/dev/null 2>&1 || \
            warn "no se pudo arrancar el servicio; revisa: systemctl --user status ${APP}.service"
        ok "servicio habilitado y activo"
    else
        warn "no hay gestor systemd de usuario disponible ahora mismo"
        warn "el servicio arrancará en tu próxima sesión gráfica"
    fi

    echo
    if kde_running; then
        enable_touchpad_now && ok "touchpad reactivado ahora mismo" || \
            warn "no se pudo reactivar el touchpad ahora; usa Preferencias → Touchpad"
    else
        warn "org.kde.touchpad no está disponible (¿sesión no gráfica?)"
        warn "cuando entres a Plasma podrás reactivarlo con:"
        echo "     gdbus call --session --dest org.kde.touchpad --object-path /modules/kded_touchpad --method org.kde.touchpad.enable"
    fi

    echo
    info "Verificación"
    systemctl_user_ok && systemctl --user --no-pager --lines=0 status "${APP}.service" 2>/dev/null | sed 's/^/     /' || true
    echo
    ok "listo — desinstalar con: ./install.sh --uninstall"
}

case "${1:-}" in
    ""|--install)  do_install ;;
    --uninstall)   do_uninstall ;;
    -h|--help)     usage ;;
    *)             err "opción desconocida: $1"; echo; usage; exit 1 ;;
esac
