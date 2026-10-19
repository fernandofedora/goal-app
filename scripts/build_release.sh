#!/usr/bin/env bash
# APK de release para pruebas directas en el teléfono (sin Google Play).
#
#   scripts/build_release.sh https://api.midominio.com
#
# - API_URL es la raíz del servidor, sin /api, y debe ser https (en release
#   Android bloquea HTTP sin cifrar).
# - Firma con la llave de android/key.properties (ver README).
# - Ofusca el código Dart; los símbolos para leer stack traces quedan en
#   build/symbols/ (no se suben a git).
set -euo pipefail

API_URL="${1:-}"
API_URL="${API_URL%/}"
if [[ ! "$API_URL" =~ ^https:// ]]; then
  echo "Uso: $0 https://<dominio-del-api>   (sin /api, solo https)" >&2
  exit 1
fi
if [[ "$API_URL" == */api ]]; then
  echo "API_URL no debe terminar en /api: la app lo agrega." >&2
  exit 1
fi

cd "$(dirname "$0")/.."
if [[ ! -f android/key.properties ]]; then
  echo "Aviso: no hay android/key.properties; se firmará con la llave debug." >&2
fi

flutter build apk --release \
  --dart-define=API_URL="$API_URL" \
  --obfuscate --split-debug-info=build/symbols

APK=build/app/outputs/flutter-apk/app-release.apk
echo
echo "APK listo: $APK ($(du -h "$APK" | cut -f1))"
echo "Instalar con el teléfono conectado por USB:  adb install -r $APK"
