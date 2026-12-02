#!/bin/bash
set -e

cd "/Users/atakanatabey/Projects/MoleMenuBar"

APP_NAME="MoleMenuBar.app"
DMG_NAME="MoleMenuBar-Installer.dmg"
STAGING_DIR=".build/dmg_staging"

# Eğer app henüz derlenmemişse derle
if [ ! -d "$APP_NAME" ]; then
    echo "⚙️ Uygulama derleniyor..."
    ./build_app.sh
fi

echo "💿 macOS Kurulum Dosyası (Setup .dmg) oluşturuluyor..."

rm -rf "$STAGING_DIR" "$DMG_NAME"
mkdir -p "$STAGING_DIR"

# Uygulamayı kopyala
cp -R "$APP_NAME" "$STAGING_DIR/"

# Klasik macOS drag-and-drop kurulumu için /Applications sembolik linki
ln -s /Applications "$STAGING_DIR/Applications"

# DMG disk imajını oluştur
hdiutil create -volname "Mole Menu Bar Setup" \
               -srcfolder "$STAGING_DIR" \
               -ov -format UDZO \
               "$DMG_NAME"

rm -rf "$STAGING_DIR"

echo "✅ Tebrikler! Kurulum dosyası (Setup DMG) hazırlandı:"
echo "👉 $(pwd)/$DMG_NAME"
