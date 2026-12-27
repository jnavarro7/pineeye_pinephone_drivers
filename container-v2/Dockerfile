# =============================================================================
# Dockerfile for PineEye AMG8833 thermal imaging sensor reader
# Container v2 - Ubuntu 22.04 base with Python sensor reader
# =============================================================================

# Base image: Ubuntu 22.04 LTS
# Provides a stable, well-supported environment for I2C sensor drivers
FROM ubuntu:22.04

# Copy the Python sensor reader script into the container
# This script reads the 8x8 thermal sensor (I2C address 0x68, channel 3)
# and outputs temperatures with ANSI color coding:
#   blue   <= 22°C
#   green  22-24°C
#   yellow 24-36°C
#   red    >= 36°C
#   grey   otherwise
ADD /python_scripts/read_amg8833_pixels_colored.py /tests/

# Copy the setup script that installs runtime dependencies:
#   - i2c-tools       : I2C bus utilities (i2cdetect, i2cget)
#   - python3-smbus   : Python SMBus protocol library
#   - libi2c-dev      : I2C kernel module and development headers
ADD setup_ubuntu.sh /tests/

# Execute the setup script to install dependencies
# The script runs in a non-interactive shell to prevent prompts
RUN /tests/setup_ubuntu.sh
