#!/usr/bin/env bash
# Install Google Antigravity, or update it to the latest release.
# Google publishes no apt repository or Linux update feed for it, so the latest release is read from the download page.
# Provisioning runs it as root on every run, which is how updates happen.
set -euo pipefail

DOWNLOAD_PAGE=https://antigravity.google/download
INSTALL_DIR=/opt/antigravity
VERSION_FILE="$INSTALL_DIR/.installed-version"
DESKTOP_FILE=/usr/share/applications/antigravity.desktop
ICON_FILE=/usr/share/pixmaps/antigravity.png

if [ "$(id -u)" -ne 0 ]; then
  echo "Run as root." >&2
  exit 1
fi

case "$(uname -m)" in
  x86_64) platform=linux-x64 ;;
  aarch64) platform=linux-arm ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

page=$(curl -fsSL "$DOWNLOAD_PAGE")
url=$(grep -oE "https://[^\"' ]+/antigravity-hub/[^/\"' ]+/$platform/Antigravity\.tar\.gz" <<<"$page" | head -n1 || true)
if [ -z "$url" ]; then
  echo "Could not find the $platform download on $DOWNLOAD_PAGE; the page layout may have changed." >&2
  exit 1
fi
# The release folder, such as 2.39.0-6460267027103744, names the version and build.
latest=$(basename "$(dirname "$(dirname "$url")")")

installed=$(cat "$VERSION_FILE" 2>/dev/null || true)
if [ "$installed" = "$latest" ]; then
  echo "Antigravity is up to date ($latest)."
  exit 0
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

echo "Downloading Antigravity $latest..."
curl -fL --progress-bar "$url" -o "$work/Antigravity.tar.gz"
mkdir "$work/extract"
tar -xzf "$work/Antigravity.tar.gz" -C "$work/extract"
src=$(find "$work/extract" -mindepth 2 -maxdepth 2 -type f -name antigravity -printf '%h\n' | head -n1)
if [ -z "$src" ]; then
  echo "The downloaded archive has no antigravity executable." >&2
  exit 1
fi

# Electron's sandbox helper must be setuid root: Ubuntu restricts the unprivileged user namespaces it would use otherwise.
chown -R root:root "$src"
chmod 4755 "$src/chrome-sandbox"
echo "$latest" >"$src/.installed-version"

# The app icon is only shipped inside app.asar.
python3 -I - "$src/resources/app.asar" icon.png >"$work/icon.png" <<'EOF'
import json, struct, sys
with open(sys.argv[1], 'rb') as f:
    _, header_size, _, json_size = struct.unpack('<4I', f.read(16))
    entry = json.loads(f.read(json_size))['files'][sys.argv[2]]
    f.seek(8 + header_size + int(entry['offset']))
    sys.stdout.buffer.write(f.read(entry['size']))
EOF

# Swap the new release in whole, so a failed download or extract leaves the current one untouched.
rm -rf "$INSTALL_DIR.new" "$INSTALL_DIR.old"
mv "$src" "$INSTALL_DIR.new"
[ ! -e "$INSTALL_DIR" ] || mv "$INSTALL_DIR" "$INSTALL_DIR.old"
mv "$INSTALL_DIR.new" "$INSTALL_DIR"
rm -rf "$INSTALL_DIR.old"

install -m 0644 "$work/icon.png" "$ICON_FILE"
cat >"$DESKTOP_FILE" <<EOF
[Desktop Entry]
Type=Application
Name=Antigravity
Comment=Google Antigravity
Exec=$INSTALL_DIR/antigravity %U
Icon=$ICON_FILE
Terminal=false
Categories=Development;
StartupWMClass=Antigravity
EOF
chmod 0644 "$DESKTOP_FILE"

if [ -n "$installed" ]; then
  echo "Updated Antigravity from $installed to $latest."
else
  echo "Installed Antigravity $latest."
fi
