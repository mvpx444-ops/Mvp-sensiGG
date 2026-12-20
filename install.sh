
#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

REPO="mvpx444-ops/Mvp-sensiGG"
BRANCH="main"
ZIP="MVP-Sensi-OneCommand.zip"
APP="$HOME/mvp-sensi"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [ -z "${PREFIX:-}" ]; then
  echo "ERROR: Please run this in Termux."
  exit 1
fi

echo "================================"
echo "       MVP SENSI INSTALLER"
echo "================================"

echo "[1/4] Installing packages..."
pkg install -y python curl unzip coreutils

echo "[2/4] Downloading project..."
URL="https://raw.githubusercontent.com/$REPO/$BRANCH/$ZIP"
curl -fL --retry 3 "$URL" -o "$TMP/project.zip"

echo "[3/4] Extracting project..."
unzip -q "$TMP/project.zip" -d "$TMP/files"

SERVER="$(find "$TMP/files" -type f -name server.py | head -n 1)"
if [ -z "$SERVER" ]; then
  echo "ERROR: Project files not found."
  exit 1
fi

PROJECT="$(dirname "$SERVER")"
for f in start.sh stop.sh web/index.html; do
  if [ ! -f "$PROJECT/$f" ]; then
    echo "ERROR: Missing $f"
    exit 1
  fi
done

mkdir -p "$APP"
cp -a "$PROJECT/." "$APP/"
chmod +x "$APP"/*.sh

echo "[4/4] Setting up launcher..."
cat > "$PREFIX/bin/mvp-sensi" <<EOF
#!/data/data/com.termux/files/usr/bin/bash
bash "$APP/start.sh"
EOF
chmod +x "$PREFIX/bin/mvp-sensi"

echo "Installation complete!"
echo "Starting MVP Sensi..."
mvp-sensi
