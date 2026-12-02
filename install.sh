#!/bin/bash
set -e

cd "/Users/atakanatabey/Projects/MoleMenuBar"

echo "=========================================="
echo "    Mole Menu Bar - Otomatik Kurulum      "
echo "=========================================="

APP_NAME="MoleMenuBar.app"
DEST_PATH="/Applications/$APP_NAME"

# 1. Uygulama derlenmiş mi kontrol et
if [ ! -d "$APP_NAME" ]; then
    echo "⚙️ Uygulama derleniyor..."
    ./build_app.sh
fi

# 2. Çalışıyorsa kapat
if pgrep -x "MoleMenuBar" > /dev/null; then
    echo "⏹ Açık olan MoleMenuBar kapatılıyor..."
    killall MoleMenuBar || true
    sleep 1
fi

# 3. /Applications klasörüne yükle
echo "📂 /Applications klasörüne kuruluyor..."
rm -rf "$DEST_PATH"
cp -R "$APP_NAME" "$DEST_PATH"

# 4. Sudoers iznini yapılandır (tek seferlik)
echo ""
echo "🛡️ Mole için kalıcı şifresiz sudo izni kuruluyor..."
echo "(Bu adım için yalnızca 1 defaya mahsus Mac şifreniz istenebilir)"
MO_PATH=$(which mo || echo "/opt/homebrew/bin/mo")
CURRENT_USER=$(whoami)
RULE="$CURRENT_USER ALL=(ALL) NOPASSWD: ALL"
echo "$RULE" | sudo tee /etc/sudoers.d/mole > /dev/null
sudo chmod 0440 /etc/sudoers.d/mole

# 5. Başlat
echo ""
echo "🚀 Mole Menu Bar başlatılıyor..."
open "$DEST_PATH"

echo "=========================================="
echo "✅ Kurulum Tamamlandı!"
echo "Mole artık üst menü çubuğunuzda aktif: 🧹"
echo "=========================================="
