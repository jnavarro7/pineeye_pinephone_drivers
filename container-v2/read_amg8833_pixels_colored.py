"""
MIT License
Copyright (c) 2021 Jose Navarro

Python script to read the pixels on the AMG8833 sensor which is a thermal
imaging solution from Panasonic.
"""

import sys
import time
import os

# Try to import smbus; fall back to smbus2 if not available
try:
    import smbus
except ImportError:
    try:
        import smbus2 as smbus
    except ImportError:
        raise ImportError(
            "Please install smbus (apt install python3-smbus) "
            "or smbus2 (pip install smbus2)."
        )


# I2C channel (sensor is on channel 3)
I2C_CHANNEL: int = 3

# AMG8833 I2C address
I2C_ADDRESS: int = 0x68

# Debug register (unused in this version)
DEBUG_REGISTER: int = 0x80

# Pixel register grid (8x8)
ROW1: list[int] = [0x80, 0x82, 0x84, 0x86, 0x88, 0x8A, 0x8C, 0x8E]
ROW2: list[int] = [0x90, 0x92, 0x94, 0x96, 0x98, 0x9A, 0x9C, 0x9E]
ROW3: list[int] = [0xA0, 0xA2, 0xA4, 0xA6, 0xA8, 0xAA, 0xAC, 0xAE]
ROW4: list[int] = [0xB0, 0xB2, 0xB4, 0xB6, 0xB8, 0xBA, 0xBC, 0xBE]
ROW5: list[int] = [0xC0, 0xC2, 0xC4, 0xC6, 0xC8, 0xCA, 0xCC, 0xCE]
ROW6: list[int] = [0xD0, 0xD2, 0xD4, 0xD6, 0xD8, 0xDA, 0xDC, 0xDE]
ROW7: list[int] = [0xE0, 0xE2, 0xE4, 0xE6, 0xE8, 0xEA, 0xEC, 0xEE]
ROW8: list[int] = [0xF0, 0xF2, 0xF4, 0xF6, 0xF8, 0xFA, 0xFC, 0xFE]

ROWS: list[list[int]] = [ROW1, ROW2, ROW3, ROW4, ROW5, ROW6, ROW7, ROW8]

# Temperature-to-color mapping
COLOR_BLUE: str = "\x1b[6;37;44m"    # ≤ 22.0°C
COLOR_GREEN: str = "\x1b[6;37;42m"   # 22.0–24.0°C
COLOR_YELLOW: str = "\x1b[6;30;43m"  # 24.0–36.0°C
COLOR_RED: str = "\x1b[6;37;41m"     # ≥ 36.0°C
COLOR_GREY: str = "\x1b[6;37;40m"    # other

# Color thresholds
TEMP_BLUE: float = 22.0
TEMP_GREEN: float = 24.0
TEMP_RED: float = 36.0

# Timing constants
CLEAR_TIMEOUT: float = 0.3
PIXEL_SLEEP: float = 0.001


def color_select(temp_round: float) -> str:
    """Return the ANSI color code for a given temperature.

    Args:
        temp_round: Temperature in degrees Celsius, rounded to 1 decimal.

    Returns:
        ANSI escape code string for the appropriate color.
    """
    if temp_round <= TEMP_BLUE:
        return COLOR_BLUE
    elif temp_round <= TEMP_GREEN:
        return COLOR_GREEN
    elif temp_round <= TEMP_RED:
        return COLOR_YELLOW
    else:
        return COLOR_RED


def read_rows(bus: "smbus.SMBus", address: int) -> None:
    """Read all 64 pixels from the AMG8833 sensor and display them.

    For each pixel:
        1. Read the raw 8-bit value from the I2C register.
        2. Convert from hex string to decimal.
        3. Convert to Celsius (decimal × 0.25).
        4. Round to one decimal place.
        5. Select the appropriate ANSI color.
        6. Print the color-coded temperature.

    Args:
        bus: The SMBus object connected to the I2C bus.
        address: The I2C address of the AMG8833 sensor.
    """
    for row in ROWS:
        for register in row:
            val = bus.read_byte_data(address, register)
            val_str: str = str(val)
            dec: int = int(val_str, 16)
            temp: float = dec * 0.25
            temp_round: float = round(temp, 1)
            color: str = color_select(temp_round)
            print(f"{color}{temp_round}°C\x1b[0m", end=" ")
            time.sleep(PIXEL_SLEEP)
        print()


def main() -> None:
    """Main entry point: initialize I2C bus and continuously read the sensor."""
    print("Initializing the I2C Bus")
    bus = smbus.SMBus(I2C_CHANNEL)
    time.sleep(1)

    os.system("clear")
    while True:
        read_rows(bus, I2C_ADDRESS)
        time.sleep(CLEAR_TIMEOUT)
        os.system("clear")


if __name__ == "__main__":
    main()
