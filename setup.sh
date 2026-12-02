#!/usr/bin/env bash
# One-step tool setup for the "Finding and Using Biological Databases" Colab.
#
# In a Colab cell:
#   !curl -fsSL https://raw.githubusercontent.com/danmaclean/databases_colab/main/setup.sh | bash
#
# Installs kallisto, prokka, busco and seqfu into their own environment from an
# exact lock file (no dependency solving, same versions every time), and leaves
# Colab's own Python alone. Also installs the course stand-ins for fastq-dump
# and spades.py.
set -euo pipefail

REF="${DBSKILLS_REF:-main}"
BASE="${DBSKILLS_BASE:-https://raw.githubusercontent.com/danmaclean/databases_colab/$REF}"
PREFIX="${DBSKILLS_PREFIX:-/opt/dbskills}"
BIN=/usr/local/bin
MM_VERSION=2.9.0-0
MM_SHA256=366cd9cd8be14df1ab8ed50352a82111082a36686b2d389fdb79a92c3fafb3e3
TOOLS="kallisto prokka busco seqfu"

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

curl -fsSL -o "$WORK/dbskills-linux-64.lock" "$BASE/dbskills-linux-64.lock"
LOCK_SUM=$(sha256sum "$WORK/dbskills-linux-64.lock" | cut -d' ' -f1)

# (Re)install unless this exact lock file is already installed
if [ ! -f "$PREFIX/.lock-sha256" ] || [ "$(cat "$PREFIX/.lock-sha256")" != "$LOCK_SUM" ]; then
  echo "[1/3] Fetching micromamba $MM_VERSION"
  curl -fsSL -o "$WORK/micromamba" \
    "https://github.com/mamba-org/micromamba-releases/releases/download/$MM_VERSION/micromamba-linux-64"
  echo "$MM_SHA256  $WORK/micromamba" | sha256sum -c --quiet -
  install -m 755 "$WORK/micromamba" "$BIN/micromamba"

  echo "[2/3] Installing tools into $PREFIX (about 1.7 Gb to download, please wait)"
  rm -rf "$PREFIX"
  if ! MAMBA_ROOT_PREFIX=/opt/micromamba micromamba create --yes --quiet --prefix "$PREFIX" \
    --file "$WORK/dbskills-linux-64.lock" > "$WORK/install.log" 2>&1; then
    tail -n 20 "$WORK/install.log"
    echo "Tool installation failed (see above). Re-run this cell to try again." >&2
    exit 1
  fi
  echo "$LOCK_SUM" > "$PREFIX/.lock-sha256"
  MAMBA_ROOT_PREFIX=/opt/micromamba micromamba clean --all --yes --quiet >/dev/null 2>&1 || true
else
  echo "[1/3] Tools already installed in $PREFIX"
  echo "[2/3] Nothing to download"
fi

echo "[3/3] Adding commands"
# Each tool gets a small launcher that runs it inside the environment, so the
# notebook's PATH and Python are untouched.
for tool in $TOOLS; do
  cat > "$BIN/$tool" <<LAUNCHER
#!/bin/sh
MAMBA_ROOT_PREFIX=/opt/micromamba exec $BIN/micromamba run --prefix $PREFIX $tool "\$@"
LAUNCHER
  chmod 755 "$BIN/$tool"
done
# Course stand-ins
for script in fastq-dump spades.py; do
  curl -fsSL -o "$WORK/$script" "$BASE/$script"
  install -m 755 "$WORK/$script" "$BIN/$script"
done

echo
echo "Ready:"
echo "  kallisto $(kallisto version | awk '{print $NF}')"
echo "  prokka   $(prokka --version 2>&1 | tail -n 1 | awk '{print $NF}')"
echo "  busco    $(busco --version 2>/dev/null | tail -n 1 | awk '{print $NF}')"
echo "  seqfu    $(seqfu version 2>&1 | tail -1)"
