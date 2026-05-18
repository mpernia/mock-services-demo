#!/usr/bin/env bash
# configure.sh — Prepara mock-services-demo para compilar
#
# Descarga la biblioteca precompilada mock-services desde la última release
# y la extrae en lib/. Luego solo queda ejecutar make.
#
# Uso:  ./configure.sh
#       ./configure.sh --version v0.1.0   # versión específica

set -euo pipefail

REPO="mpernia/mock-services"
LIB_DIR="lib"
ARCH="linux-x86_64"

echo "========================================"
echo " mock-services-demo configure"
echo "========================================"
echo ""

# ---- Resolver versión ----
if [ "${1:-}" = "--version" ] && [ -n "${2:-}" ]; then
    VERSION="$2"
    echo "  [INFO]  Versión solicitada: ${VERSION}"
else
    echo "  [..]    Buscando última release..."
    VERSION=$(curl -sL "https://api.github.com/repos/${REPO}/releases/latest" | jq -r '.tag_name // empty')
    if [ -z "$VERSION" ]; then
        echo "  [ERROR] No se pudo determinar la última release."
        echo "          Visita https://github.com/${REPO}/releases"
        exit 1
    fi
    echo "  [INFO]  Última release: ${VERSION}"
fi

TARBALL="mock-services-${VERSION}-${ARCH}.tar.gz"
URL="https://github.com/${REPO}/releases/download/${VERSION}/${TARBALL}"

# ---- Crear directorio lib ----
mkdir -p "${LIB_DIR}"

# ---- Descargar ----
echo "  [FETCH] ${URL}"
if ! curl -sL -o "/tmp/${TARBALL}" "${URL}"; then
    echo "  [ERROR] Falló la descarga de ${TARBALL}"
    echo "          Verificá que la versión ${VERSION} tenga un asset para ${ARCH}"
    exit 1
fi
echo "  [OK]    Descargado (${TARBALL})"

# ---- Extraer ----
echo "  [EXTRACT] → ${LIB_DIR}/"
tar -xzf "/tmp/${TARBALL}" -C "${LIB_DIR}"
rm -f "/tmp/${TARBALL}"
echo "  [OK]    Extraído en ${LIB_DIR}/mock-services/"

echo ""
echo "  ¡Listo! Ahora ejecutá:"
echo ""
echo "    make"
echo "    make -j\$(nproc)   # compilación paralela"
echo ""
echo "  Para ejecutar un ejemplo:"
echo ""
echo "    ./bin/rest_example"
echo "    ./bin/sftp_example"
echo ""
