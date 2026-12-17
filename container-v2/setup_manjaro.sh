#!/bin/bash
set -euo pipefail

## Script to prepare Manjaro for PinePhone to use with the PineEye thermal sensor.
## Installation log file "log_file" gets created in logs/.

mkdir -p /tests/logs
logfile="log_file"

pushd /tests/logs
formatdate=$(date +"%m_%d_%Y_%R")
date -u > "$logfile"
popd

# Update and upgrade system packages
update_upgrade() {
    sudo pacman -Syy
    # sudo pacman -Syu -y  # Uncomment to upgrade packages
}

# Installation of Docker if using Baremetal
install_enable_docker() {
    ## Docker
    sudo pacman -S docker -y
    sudo systemctl start docker.service
    sudo systemctl enable docker.service
    docker_version=$(docker --version)
    echo "Docker version installed: $docker_version" >> "$logfile"
}

# Installation of I2C tools
install_i2c_tools() {
    sudo pacman -S i2c-tools -y
}

# Installation of Python tools
install_python_tools() {
    sudo pacman -S python-smbus -y
}

# Cleanup: remove the log file on exit
trap 'rm -f "$logfile"' EXIT

pushd /tests/logs
update_upgrade
install_i2c_tools
install_python_tools

# Appending date to logfile name
mv "$logfile" "${logfile}_${formatdate}"
popd
