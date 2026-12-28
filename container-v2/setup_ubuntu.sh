#!/bin/bash
set -euo pipefail

# =============================================================================
# setup_ubuntu.sh - Prepare Ubuntu for PinePhone to use the PineEye thermal sensor
# =============================================================================
# This script installs and configures the necessary software stack for running
# the PineEye AMG8833 thermal imaging sensor reader on a PinePhone.
#
# Prerequisites:
#   - Ubuntu 20.04/22.04 LTS or similar
#   - Sudo access to install system packages
#
# Output:
#   - A log file in /tests/logs/ named log_file_<timestamp> containing
#     the installation timestamp and Docker version (if installed).
# =============================================================================

# Create log directory and file
LOG_DIR="/tests/logs"
LOGFILE="log_file"

mkdir -p "$LOG_DIR"
pushd "$LOG_DIR"

# Log the current timestamp to the log file
formatdate=$(date +'%m_%d_%Y_%R')
date -u > "$LOGFILE"

# -----------------------------------------------------------------------------
# update_upgrade() - Update and upgrade system packages
# -----------------------------------------------------------------------------
# Runs apt update/upgrade and installs basic utilities (apt-utils, nano).
# These are needed for subsequent package installations.
update_upgrade() {
    echo ">>> Updating system packages..."
    apt update
    apt upgrade -y
    apt install apt-utils -y
    apt install nano -y
}

# -----------------------------------------------------------------------------
# install_enable_docker() - Install and enable Docker
# -----------------------------------------------------------------------------
# Installs Docker (docker.io) and enables the Docker service.
# Docker is used to run the PineEye sensor reader container.
#
# The Docker version is logged for reference.
install_enable_docker() {
    echo ">>> Installing Docker..."
    apt install docker.io -y
    systemctl start docker.service
    systemctl enable docker.service
    docker_version=$(docker --version)
    echo "Docker version installed: $docker_version" >> "$LOGFILE"
}

# -----------------------------------------------------------------------------
# install_i2c_tools() - Install I2C communication tools
# -----------------------------------------------------------------------------
# Installs i2c-tools (for reading I2C sensor data) and libi2c-dev
# (development headers if Python bindings need them).
#
# The PineEye AMG8833 sensor communicates over the I2C bus (address 0x68,
# channel 3), so these tools are required to read raw sensor data.
install_i2c_tools() {
    echo ">>> Installing I2C tools..."
    apt install i2c-tools -y
    apt install libi2c-dev -y
}

# -----------------------------------------------------------------------------
# install_python_tools() - Install Python runtime and I2C bindings
# -----------------------------------------------------------------------------
# Installs Python 3 and the smbus2 module (python3-smbus).
# smbus2 is used by the PineEye reader script to communicate with the
# AMG8833 thermal sensor over the I2C bus.
install_python_tools() {
    echo ">>> Installing Python tools..."
    apt install python3 -y
    apt install python3-smbus -y
}

# -----------------------------------------------------------------------------
# Cleanup: remove the log file on exit
# -----------------------------------------------------------------------------
# The log file is renamed with a timestamp before cleanup, so we only
# need to remove the original (unrenamed) file if it exists.
trap 'rm -f "$LOGFILE"' EXIT

# -----------------------------------------------------------------------------
# Main execution
# -----------------------------------------------------------------------------
pushd "$LOG_DIR"

update_upgrade
install_i2c_tools
install_python_tools

# Rename the log file with a timestamp for easy identification
mv "$LOGFILE" "${LOGFILE}_${formatdate}"

popd

echo ">>> Setup complete. Log saved to: $LOG_DIR/${LOGFILE}_${formatdate}"
