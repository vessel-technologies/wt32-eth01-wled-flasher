#!/bin/bash
# Flash WLED to WT32-ETH01 with Ethernet enabled by default

set -e

PORT="${1:-/dev/cu.usbserial-0001}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
FIRMWARE_DIR="$SCRIPT_DIR/firmware"

echo "==================================="
echo "WT32-ETH01 WLED Flasher"
echo "==================================="
echo ""
echo "Using port: $PORT"
echo ""
echo "Make sure the board is in boot mode:"
echo "  1. Connect GPIO0 (IO0) to GND"
echo "  2. Power cycle the board"
echo ""
read -p "Press Enter when ready to flash..."

echo ""
echo "Flashing firmware..."

esptool -p "$PORT" -b 460800 --chip esp32 write_flash \
  --flash_mode dout \
  --flash_freq 40m \
  --flash_size 4MB \
  0x1000 "$FIRMWARE_DIR/bootloader.bin" \
  0x8000 "$FIRMWARE_DIR/partitions.bin" \
  0x10000 "$FIRMWARE_DIR/firmware.bin"

echo ""
echo "==================================="
echo "Flash complete!"
echo "==================================="
echo ""
echo "Next steps:"
echo "  1. Remove the GPIO0 jumper wire"
echo "  2. Power cycle the board"
echo "  3. Connect Ethernet cable"
echo "  4. Access WLED at the board's IP address"
echo ""
echo "Remember to change the LED data pin from GPIO16 to GPIO2 in WLED settings!"
