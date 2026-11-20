#!/usr/bin/env bash
# Gera as pastas ios/ e android/ e aplica as configurações que o app precisa.
# Rode uma vez, na raiz do projeto:  ./scripts/setup_platforms.sh
set -euo pipefail

ORG="${1:-br.com.acuidadevisual}"

flutter create . --org "$ORG" --project-name acuidade_visual --platforms ios,android
flutter pub get

# --- iOS (só no Mac) --------------------------------------------------------
if [ "$(uname)" = "Darwin" ]; then
  PLIST=ios/Runner/Info.plist
  if ! grep -q NSCameraUsageDescription "$PLIST"; then
    /usr/libexec/PlistBuddy -c "Add :NSCameraUsageDescription string 'A câmera é usada para medir a distância entre o paciente e a tela. As imagens não são gravadas nem enviadas.'" "$PLIST"
  fi
  # ML Kit exige iOS 15.5 ou mais novo. O Podfile só aparece após o 1º build.
  [ -f ios/Podfile ] || flutter build ios --config-only --no-codesign
  sed -i '' -E "s/^#? ?platform :ios, .*/platform :ios, '15.5'/" ios/Podfile
  sed -i '' -E "s/IPHONEOS_DEPLOYMENT_TARGET = [0-9.]+;/IPHONEOS_DEPLOYMENT_TARGET = 15.5;/" ios/Runner.xcodeproj/project.pbxproj
fi

# Android: o plugin da câmera já declara a permissão CAMERA, e o minSdk
# padrão do Flutter já atende ao ML Kit. Nada a fazer.

echo "Pronto. Conecte o aparelho e rode: flutter run --release"
