#!/usr/bin/env bash
set -euo pipefail

PACKAGE_NAME="ppanggolin"

if [[ -r /etc/profile.d/ifb.sh ]]; then
    source /etc/profile.d/ifb.sh
fi

# Add MOTD
MOTD_FNAME=/etc/update-motd.d/99-cloud4sams-launch-VM
cat << MOTD > "$MOTD_FNAME"
#!/bin/bash
echo "Welcome to Biosphere $PACKAGE_NAME VM!"
echo
MOTD

chmod +x "$MOTD_FNAME"

CONDA_ROOT_PREFIX="${CONDA_ROOT_PREFIX:-/var/lib/miniforge}"

# Detect package manager
if command -v mamba >/dev/null 2>&1; then
    MAMBA_BIN=$(command -v mamba)

elif command -v micromamba >/dev/null 2>&1; then
    MAMBA_BIN=$(command -v micromamba)
    export MAMBA_ROOT_PREFIX="$CONDA_ROOT_PREFIX"

elif command -v conda >/dev/null 2>&1; then
    MAMBA_BIN=$(command -v conda)

else
    echo "Neither micromamba, mamba nor conda is available."
    exit 1
fi

# Install Bioconda package

echo "Installing $PACKAGE_NAME..."

"$MAMBA_BIN" create -y \\
    -c conda-forge \\
    -c bioconda \\
    -n "$PACKAGE_NAME" \\
    "$PACKAGE_NAME"

# Check installation
"$MAMBA_BIN" list -n "$PACKAGE_NAME" "$PACKAGE_NAME"

echo "Installation completed: $PACKAGE_NAME"
echo "You can activate the environment with: $MAMBA_BIN activate $PACKAGE_NAME"
`