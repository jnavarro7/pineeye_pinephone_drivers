#!/bin/bash
set -euo pipefail

## Script to prepare Ubuntu for PinePhone to use with the PineEye thermal sensor.
## Installation log file "log_file" gets created in logs/.

mkdir -p /tests/logs
logfile="log_file"

pushd /tests/logs
formatdate=$(date +"%m_%d_%Y_%R")
date -u > "$logfile"
popd

# Update and upgrade system packages
update_upgrade() {
    apt update
    apt upgrade -y
    apt install apt-utils -y
    apt install nano -y
}

# Installation of Docker if using Baremetal
install_enable_docker() {
    ## Docker
    apt install docker.io -y
    systemctl start docker.service
    systemctl enable docker.service
    docker_version=$(docker --version)
    echo "Docker version installed: $docker_version" >> "$logfile"
}

# Installation of I2C tools
install_i2c_tools() {
    apt install i2c-tools -y
    apt install libi2c-dev -y
}

# Installation of Python tools
install_python_tools() {
    apt install python3 -y
    apt install python3-smbus -y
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
