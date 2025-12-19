# WT32-ETH01 WLED Flasher

Flash [WLED](https://github.com/Aircoookie/WLED) firmware to WT32-ETH01 boards with Ethernet enabled by default from macOS.

The WT32-ETH01 is an ESP32 board with built-in Ethernet (LAN8720). The standard WLED firmware requires WiFi for initial configuration, but this board's WiFi is often not accessible. This repo provides a custom build with Ethernet enabled on first boot.

## Prerequisites

- macOS
- Python 3
- [esptool](https://github.com/espressif/esptool): `brew install esptool` or `pip install esptool`
- USB-to-TTL adapter (CP2102, CH340, or FTDI)

## Hardware Setup

### Wiring USB-TTL Adapter to WT32-ETH01

| USB-TTL Adapter | WT32-ETH01 |
|-----------------|------------|
| TX              | RX0        |
| RX              | TX0        |
| GND             | GND        |
| 3.3V (or 5V)    | 5V         |

### Boot Mode

To flash, the board must be in boot mode:
1. Connect **GPIO0 (IO0) to GND** with a jumper wire
2. Power cycle the board (disconnect/reconnect power or press EN/RST button)
3. Keep GPIO0 grounded during flashing

## Quick Flash

1. Put the board in boot mode (see above)
2. Find your serial port: `ls /dev/cu.usb*`
3. Run the flash script:

```bash
./flash.sh /dev/cu.usbserial-0001
```

Or manually:

```bash
esptool -p /dev/cu.usbserial-0001 -b 460800 --chip esp32 write_flash \
  --flash_mode dout \
  --flash_freq 40m \
  --flash_size 4MB \
  0x1000 firmware/bootloader.bin \
  0x8000 firmware/partitions.bin \
  0x10000 firmware/firmware.bin
```

## Post-Flash Setup

1. **Remove the GPIO0 jumper wire**
2. **Power cycle the board**
3. **Connect Ethernet cable** - the board will get an IP via DHCP
4. Access WLED at the board's IP address or try `http://wled.local`

### Configure LED Output

**Important:** Change the default data pin from GPIO16 (conflicts with Ethernet):

1. Go to **Config → LED Preferences**
2. Change data GPIO to **GPIO2** (recommended), GPIO4, or GPIO14
3. Save and reboot

### LED Strip Wiring

| WT32-ETH01 | LED Strip |
|------------|-----------|
| 5V         | 5V (or external PSU) |
| GND        | GND |
| IO2        | DATA (DIN) |

## Building from Source

If you want to compile the firmware yourself:

```bash
# Install PlatformIO
brew install platformio

# Clone WLED
git clone --depth 1 https://github.com/Aircoookie/WLED.git

# Copy the custom config
cp platformio_override.ini WLED/

# Build
cd WLED && pio run -e wt32_eth01

# Firmware will be in .pio/build/wt32_eth01/
```

## Troubleshooting

### "flash read err, 1000" boot loop
The flash mode is wrong. Reflash with `--flash_mode dout` flag.

### No Ethernet activity after flash
- Make sure GPIO0 jumper is removed
- Power cycle the board completely
- Verify Ethernet cable is connected

### Can't connect to ESP32
- Ensure GPIO0 is connected to GND
- Try pressing the EN/RST button while GPIO0 is grounded
- Check USB-TTL wiring (TX↔RX crossed)

## License

MIT

## Credits

- [WLED](https://github.com/Aircoookie/WLED) by Aircoookie
- [WT32-ETH01 Documentation](https://wled.discourse.group/t/wt32-eth01-lan-wifi-flash-tutorial/2786)
