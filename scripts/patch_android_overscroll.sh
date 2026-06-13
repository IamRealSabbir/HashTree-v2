#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ANDROID_DIR="$ROOT_DIR/android"
BACKUP_DIR="$ROOT_DIR/android_overscroll_backup_$(date +%s)"

echo "Looking for Android MainActivity files under: $ANDROID_DIR"
if [ ! -d "$ANDROID_DIR" ]; then
  echo "No android/ directory found. If you're using Capacitor, run: npx cap add android && npx cap sync android" >&2
  exit 1
fi

mkdir -p "$BACKUP_DIR"
patched=0

# Patch Java MainActivity files
while IFS= read -r -d '' file; do
  echo "Patching Java file: $file"
  cp "$file" "$BACKUP_DIR/$(basename "$file").bak"
  perl -0777 -pe '
    if (s/super\.onCreate\((.*?)\);/super.onCreate($1);\n    try { this.getBridge().getWebView().getView().setOverScrollMode(android.view.View.OVER_SCROLL_NEVER); } catch (Throwable _e) { }\n/s){ $patched=1 }
    ' -i "$file" || true
  patched=$((patched+1))
done < <(find "$ANDROID_DIR" -type f -name 'MainActivity.java' -print0)

# Patch Kotlin MainActivity files
while IFS= read -r -d '' file; do
  echo "Patching Kotlin file: $file"
  cp "$file" "$BACKUP_DIR/$(basename "$file").bak"
  perl -0777 -pe '
    # Insert after super.onCreate(...) { or after super.onCreate(...)\n if (s/(super\.onCreate\((.*?)\)\s*\{)/$1\n    try { bridge.webView?.view?.overScrollMode = android.view.View.OVER_SCROLL_NEVER } catch (e: Throwable) { }\n/s){ $patched=1 }
    ' -i "$file" || true
  patched=$((patched+1))
done < <(find "$ANDROID_DIR" -type f -name 'MainActivity.kt' -print0)

if [ "$patched" -eq 0 ]; then
  echo "No MainActivity.java or MainActivity.kt files found or nothing was patched. Please inspect your Android project and apply the change manually." >&2
  echo "Backup of files (if any) is at: $BACKUP_DIR"
  exit 2
fi

echo "Patched $patched file(s). Backup saved in: $BACKUP_DIR"
echo "Open Android Studio and rebuild the app (or run 'npx cap sync android' then build)."

exit 0
