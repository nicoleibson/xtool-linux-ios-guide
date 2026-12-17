#!/usr/bin/env bash
# check-env.sh — Comprueba el entorno de xtool y muestra versiones y estado.
# Uso: ./scripts/check-env.sh
set -u

ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
bad()  { printf '  \033[31m✗\033[0m %s\n' "$*"; }
info() { printf '  \033[36m·\033[0m %s\n' "$*"; }

# Carga Swiftly si está disponible
[ -f /opt/swiftly/env.sh ] && . /opt/swiftly/env.sh
[ -f "$HOME/.local/share/swiftly/env.sh" ] && . "$HOME/.local/share/swiftly/env.sh"

echo "== Herramientas =="
if command -v swift >/dev/null 2>&1; then
    ok "swift: $(swift --version 2>/dev/null | head -1)"
else
    bad "swift no encontrado en PATH"
fi

if command -v swiftly >/dev/null 2>&1; then
    info "swiftly: $(swiftly --version 2>&1 | head -1)"
else
    bad "swiftly no encontrado"
fi

if command -v xtool >/dev/null 2>&1; then
    ok "xtool: $(xtool --version 2>&1 | head -1)"
else
    bad "xtool no encontrado"
fi

echo
echo "== SDK de Darwin =="
if command -v xtool >/dev/null 2>&1; then
    if xtool sdk status >/dev/null 2>&1; then
        xtool sdk status 2>&1 | sed 's/^/  /'
    else
        bad "SDK no instalado (xtool sdk install --slim Xcode.xip)"
    fi
fi

echo
echo "== Cuenta Apple =="
if command -v xtool >/dev/null 2>&1; then
    if xtool auth status 2>&1 | grep -qi 'Logged in'; then
        xtool auth status 2>&1 | sed 's/^/  /'
    else
        bad "sin sesión (xtool auth login --username TU_APPLE_ID --mode password)"
    fi
fi

echo
echo "== Dispositivos =="
if command -v xtool >/dev/null 2>&1; then
    out=$(xtool devices 2>&1)
    if [ -n "$out" ]; then
        echo "$out" | sed 's/^/  /'
    else
        bad "ningún dispositivo detectado (USB, desbloqueado y confiado)"
    fi
fi

echo
echo "== Espacio en disco =="
df -h / /opt 2>/dev/null | awk 'NR==1 || /\//{printf "  %-20s %s usados, %s libres\n", $6, $3, $4}'
