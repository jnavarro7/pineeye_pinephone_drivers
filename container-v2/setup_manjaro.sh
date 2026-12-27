#!/bin/bash
# =============================================================================
# setup_manjaro.sh - Manjaro host preparation script for PinePhone + PineEye
# =============================================================================
# Prepares a Manjaro Linux host system to run the PineEye AMG8833 thermal
# imaging sensor reader container. Installs I2C tools, Python SMBus bindings,
# and optionally Docker for baremetal deployment.
#
# Usage:   sudo ./setup_manjaro.sh
#
# Output:  Logs installation steps and package versions to logs/<DATE>.txt
#
# Author:  PineEye development team
# =============================================================================

set -euo pipefail

# -----------------------------------------------------------------------------
# Setup logging directory and file
# -----------------------------------------------------------------------------
mkdir -p /tests/logs
logfile="log_file"

pushd /tests/logs
    # Create timestamped log filename
    formatdate=$(date +"%m_%d_%Y_%R")
    date -u > "$logfile"
popd

# -----------------------------------------------------------------------------
# Function: update_upgrade
# Purpose: Update package database and upgrade all installed packages.
#          This ensures all dependencies are resolved before installing
#          new packages to avoid dependency conflicts.
# -----------------------------------------------------------------------------
update_upgrade() {
    sudo pacman -Syy
    # sudo pacman -Syu -y  # Uncomment to perform a full package upgrade
}

# -----------------------------------------------------------------------------
# Function: install_enable_docker
# Purpose: Install Docker Engine and enable it as a systemd service.
#          Required for baremetal deployments to run the container directly
#          on the host system.
# -----------------------------------------------------------------------------
install_enable_docker() {
    ## Docker
    sudo pacman -S docker -y
    sudo systemctl start docker.service
    sudo systemctl enable docker.service
    docker_version=$(docker --version)
    echo "Docker version installed: $docker_version" >> "$logfile"
}

# -----------------------------------------------------------------------------
# Function: install_i2c_tools
# Purpose: Install i2c-tools package which provides i2cdetect and i2cget
#          utilities needed to communicate with the AMG8833 sensor over
#          the I2C bus (address 0x68, channel 3).
# -----------------------------------------------------------------------------
install_i2c_tools() {
    sudo pacman -S i2c-tools -y
}

# -----------------------------------------------------------------------------
# Function: install_python_tools
# Purpose: Install python3-smbus which provides the smbus2 Python module.
#          This is required by read_amg8833_pixels_colored.py to send
#          I2C read/write commands to the sensor.
# -----------------------------------------------------------------------------
install_python_tools() {
    sudo pacman -S python-smbus -y
}

# -----------------------------------------------------------------------------
# Cleanup: remove the log file on exit
# -----------------------------------------------------------------------------
trap 'rm -f "$logfile"' EXIT

# -----------------------------------------------------------------------------
# Main execution: install all required components
# -----------------------------------------------------------------------------
pushd /tests/logs
    update_upgrade
    install_i2c_tools
    install_python_tools
popd

# Rename log file with timestamp for archival
mv "$logfile" "${logfile}_${formatdate}"