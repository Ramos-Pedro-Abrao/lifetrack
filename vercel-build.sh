#!/bin/bash
set -e

echo "Instalando Flutter..."

git clone --depth 1 --branch 3.50.4 \
https://github.com/flutter/flutter.git /tmp/flutter

export PATH="/tmp/flutter/bin:$PATH"

flutter --version

echo "Instalando dependências..."
flutter pub get

echo "Compilando LifeTrack..."
flutter build web --release

echo "Build concluído!"
