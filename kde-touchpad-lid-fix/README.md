# Fix: touchpad apagado al cerrar la tapa (KDE Plasma 6 + HP Pavilion)

## Síntoma

Cierras la tapa del portátil, lo vuelves a abrir y el touchpad ya no responde.
No es un fallo de hardware ni del driver: `libinput`/`hid-multitouch` siguen viendo
el dispositivo `ELAN0718:00 04F3:30FD Touchpad` correctamente.

## Causa

Al cerrar la tapa, el firmware/EC del equipo envía el evento de "touchpad off"
(los HP Pavilion lo hacen porque la tapa presiona la esquina del touchpad).
KWin/Plasma lo interpreta como el atajo *Desactivar touchpad* y:

1. apaga el dispositivo en caliente, y
2. lo **persiste** en `~/.config/kcminputrc`:

```ini
[Libinput][1267][12541][ELAN0718:00 04F3:30FD Touchpad]
Enabled=false
```

Por eso sigue apagado después de despertar, incluso tras reiniciar sesión.

Evidencia en el journal (todo en el mismo segundo):

```
Started app-org.kde.touchpadshortcuts@...service - Touchpad
dbus-send[...] -> org.kde.touchpad.disable
Lid closed.
```

Y el mtime de `kcminputrc` coincide exactamente con el `Lid closed`.

## Solución

1. **Inmediata** (una vez): reactivar el touchpad.

   ```bash
   gdbus call --session --dest org.kde.touchpad \
       --object-path /modules/kded_touchpad --method org.kde.touchpad.enable
   ```

   o en *Preferencias del sistema → Touchpad → Habilitar*.

2. **Permanente**: este módulo instala un servicio de usuario que escucha
   `PrepareForSleep(false)` en logind y vuelve a activar el touchpad al salir de
   suspensión (es decir, al abrir la tapa).

## Instalación

```bash
cd ~/Documents/dotfiles/kde-touchpad-lid-fix
./install.sh
```

Sin root. Instala:

| Archivo | Destino |
| --- | --- |
| `touchpad-after-lid.sh` | `~/.local/bin/touchpad-after-lid.sh` |
| `touchpad-after-lid.service` | `~/.config/systemd/user/touchpad-after-lid.service` |

y hace `systemctl --user enable --now touchpad-after-lid.service`.

Es idempotente: puedes volver a ejecutarlo tras reinstalar el sistema o Plasma.

## Desinstalar

```bash
./install.sh --uninstall
```

## Alternativa (sin servicio)

Si prefieres que el evento del firmware no haga nada, borra los atajos
*Desactivar touchpad* y *Conmutar touchpad* en
*Preferencias del sistema → Atajos → Touchpad* (requiere reiniciar sesión).
El touchpad seguirá pudiéndose apagar desde *Preferencias → Touchpad*.

## Depuración

```bash
systemctl --user status touchpad-after-lid.service
journalctl --user -u touchpad-after-lid.service -f
```

Si el servicio está activo pero el touchpad sigue apagado, comprueba que
`org.kde.touchpad` exista en el bus de sesión:

```bash
busctl --user introspect org.kde.touchpad /modules/kded_touchpad
```
