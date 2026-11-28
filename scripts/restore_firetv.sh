#!/usr/bin/env bash
set -e

TV_IP="${1:-192.168.31.41}"
adb connect "$TV_IP:5555"

echo "Restoring Fire TV packages & disabling custom redirect..."
RESTORE_PKGS=(
  "com.amazon.device.sale.service"
  "com.amazon.advertisingidsettings"
  "com.amazon.recess"
  "com.amazon.tv.csapp"
  "com.amazon.hedwig"
  "com.amazon.aria"
  "com.amazon.ags.app"
  "com.amazon.bueller.photos"
  "com.amazon.imdb.tv.android.app"
)

for pkg in "${RESTORE_PKGS[@]}"; do
  adb -s "$TV_IP:5555" shell pm enable "$pkg" 2>/dev/null || true
done

adb -s "$TV_IP:5555" shell settings put secure accessibility_enabled 0
echo "TV restored to 100% stock state."
