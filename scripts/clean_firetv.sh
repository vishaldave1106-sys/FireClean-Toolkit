#!/usr/bin/env bash
set -e

TV_IP="${1:-192.168.31.41}"
BACKUP_FILE="firetv_backup_$(date +%Y%m%d_%H%M%S).txt"

echo "Connecting to Xiaomi Fire TV at $TV_IP:5555..."
adb connect "$TV_IP:5555"

echo "1. Backing up current package states to $BACKUP_FILE..."
adb -s "$TV_IP:5555" shell pm list packages -d > "$BACKUP_FILE"

echo "2. Disabling Fire TV ad banners & telemetry ONLY (preserving Inputs, Appstore, Settings & Launcher)..."
SAFE_BLOAT=(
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

for pkg in "${SAFE_BLOAT[@]}"; do
  adb -s "$TV_IP:5555" shell pm disable-user --user 0 "$pkg" 2>/dev/null || true
done

echo "3. Enabling Home & Menu Bridge Accessibility Service..."
adb -s "$TV_IP:5555" shell pm grant com.vishal.appletvlauncher android.permission.WRITE_SECURE_SETTINGS 2>/dev/null || true
adb -s "$TV_IP:5555" shell settings put secure enabled_accessibility_services com.vishal.appletvlauncher/.HomeBridgeService
adb -s "$TV_IP:5555" shell settings put secure accessibility_enabled 1

echo "Done! Stock Inputs, Appstore, and Settings remain 100% intact."
