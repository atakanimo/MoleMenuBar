#!/bin/bash
set -e

echo "🚀 Building MoleMenuBar (Release Mode)..."
swift build -c release

APP_NAME="MoleMenuBar.app"
RELEASE_DIR=".build/release"
APP_DIR="$RELEASE_DIR/$APP_NAME"

echo "📦 Assembling $APP_NAME bundle..."
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"

cp "$RELEASE_DIR/MoleMenuBar" "$APP_DIR/Contents/MacOS/MoleMenuBar"
cp "Info.plist" "$APP_DIR/Contents/Info.plist"
if [ -d "Resources" ]; then
    cp -R Resources/* "$APP_DIR/Contents/Resources/"
fi
chmod +x "$APP_DIR/Contents/MacOS/MoleMenuBar"

echo "🔏 Kod imzası oluşturuluyor (Ad-hoc codesign)..."
codesign --force --deep --sign - "$APP_DIR"

# Create a copy in root directory for easy access
rm -rf "./$APP_NAME"
cp -R "$APP_DIR" "./$APP_NAME"

# Eğer /Applications içinde varsa orayı da otomatik güncelle
if [ -d "/Applications/$APP_NAME" ]; then
    echo "🔄 /Applications/$APP_NAME güncelleniyor..."
    rm -rf "/Applications/$APP_NAME"
    cp -R "$APP_DIR" "/Applications/$APP_NAME"
fi

echo "✅ Başarılı! Uygulama paketi hazırlandı: ./$APP_NAME"
echo "İsterseniz 'open ./$APP_NAME' ile doğrudan başlatabilir veya /Applications klasörüne taşıyabilirsiniz."
