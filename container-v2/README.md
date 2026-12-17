# container-v2 — PineEye AMG8833 Thermal Sensor Docker Container

## Overview

This Docker container provides a pre-configured environment for reading and displaying temperature data from the **PineEye** thermal imaging sensor (AMG8833) on a PinePhone.

The container installs all necessary dependencies and provides a Python script that continuously reads the 8×8 pixel thermal sensor via I2C and displays the temperature values with color-coded output.

---

## What It Does

| Feature | Description |
|---------|-------------|
| **Sensor** | AMG8833 8×8 thermal imaging sensor |
| **I2C Address** | `0x68` on I2C channel 3 |
| **Output** | Temperature values (°C) with ANSI color coding |
| **Color Scheme** | Blue (≤22°C) → Green (22–24°C) → Yellow (24–36°C) → Red (≥36°C) → Grey |
| **Refresh Rate** | ~3.3 Hz (0.3s between frames) |
| **Platforms** | Ubuntu, Manjaro, Debian, and other Linux distributions |

---

## Files Included

| File | Purpose |
|------|---------|
| `Dockerfile` | Builds the container image |
| `setup_ubuntu.sh` | Installs dependencies on Ubuntu/Debian |
| `setup_manjaro.sh` | Installs dependencies on Manjaro |
| `read_amg8833_pixels_colored.py` | Main Python script for reading the sensor |

---

## Quick Start

### Using Docker

```bash
docker build -t pineeye-thermal .
docker run --rm --privileged pineeye-thermal
```

### Using the Scripts Directly (No Docker)

```bash
# On Ubuntu / Debian
./setup_ubuntu.sh

# On Manjaro
./setup_manjaro.sh

# Run the sensor reader
python3 read_amg8833_pixels_colored.py
```

---

## How It Works

### 1. Initialization

```
I2C Bus → smbus.SMBus(channel=3)
        → Connects to AMG8833 at address 0x68
```

### 2. Reading Pixels

The script reads each of the 64 registers (8×8 grid):

```
0x80  0x82  0x84  0x86  0x88  0x8A  0x8C  0x8E
0x90  0x92  0x94  0x96  0x98  0x9A  0x9C  0x9E
0xA0  0xA2  0xA4  0xA6  0xA8  0xAA  0xAC  0xAE
0xB0  0xB2  0xB4  0xB6  0xB8  0xBA  0xBC  0xBE
0xC0  0xC2  0xC4  0xC6  0xC8  0xCA  0xCC  0xCE
0xD0  0xD2  0xD4  0xD6  0xD8  0xDA  0xDC  0xDE
0xA0  0xE2  0xE4  0xE6  0xE8  0xEA  0xEC  0xEE
0xF0  0xF2  0xF4  0xF6  0xF8  0xFA  0xFC  0xFE
```

### 3. Processing Each Pixel

```
raw_byte (0–255)
    ↓
decimal = int(hex_string, 16)
    ↓
temperature = decimal × 0.25   # °C
    ↓
color = color_select(temperature)
    ↓
print(color + temperature + "°C")
```

### 4. Color Mapping

```
≤ 22.0°C   → Blue  (44)
22.0–24.0°C → Green (42)
24.0–36.0°C → Yellow (43)
≥ 36.0°C    → Red   (41)
other       → Grey  (40)
```

---

## Dependencies

| Package | Purpose |
|---------|---------|
| `python3-smbus` | I2C communication via SMBus |
| `i2c-tools` | I2C bus utilities |
| `libi2c-dev` | I2C development headers |
| `python3` | Python 3 runtime |

---

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `I2C_CHANNEL` | `3` | I2C bus number |
| `I2C_ADDRESS` | `0x68` | AMG8833 I2C address |

---

## License

MIT License — See the header in each Python script.

---

## Author

Original script by **Jose Navarro** (2021).

---

## See Also

- [`read_amg8833_pixels_colored.py`](read_amg8833_pixels_colored.py) — raw values with color coding
