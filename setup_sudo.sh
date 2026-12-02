#!/bin/bash
set -e

MO_PATH=$(which mo || echo "/opt/homebrew/bin/mo")
CURRENT_USER=$(whoami)

echo "🛡️ Mole için kalıcı şifresiz sudo kuralı ayarlanıyor..."
echo "Kullanıcı: $CURRENT_USER"
echo "Mole Yolu: $MO_PATH"

RULE="$CURRENT_USER ALL=(ALL) NOPASSWD: ALL"

# Write to /etc/sudoers.d/mole
echo "$RULE" | sudo tee /etc/sudoers.d/mole > /dev/null
sudo chmod 0440 /etc/sudoers.d/mole

# Validate syntax
sudo visudo -c -f /etc/sudoers.d/mole

echo "✅ Harika! Şifresiz sudo izni başarıyla tanımlandı."
echo "Artık 'mo clean' veya 'mo optimize' çalışırken sizden bir daha asla şifre istemeyecek!"
