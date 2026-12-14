# Kaleidoscope

<table>
<tr>
<td valign="top">

A Digital Kaleidoscope maker project: a glowing, hexagonal piece of wall art that never has to show
you the same thing twice. Hundreds of tiny triangles of light, driven by 600 LEDs and an ESP32, bloom
into stars, flowers and honeycombs of shifting color.

**Play with it.** Like a real kaleidoscope, you turn it to change the picture. The two knobs rotate two
virtual disks of colored glass, and the pattern they make is mirrored six, twelve or twenty-four ways.
Walk away, and after a minute it starts turning itself.

**Change the mood.** Press a button to switch from the kaleidoscope to flickering fire, rolling ocean
waves, twinkling holiday lights, ripples, plasma, falling "Matrix" rain and more. There's even a game
of Snake, steered with a knob.

**Live with it.** It can show an analog or digital clock over the animation, and it dims itself
after sunset. Pick the mode, speed, brightness and clock color from your phone, and update the firmware
over Wi-Fi without opening the frame.

</td>
<td valign="top" width="300">

https://github.com/user-attachments/assets/ca949cd9-a316-47c5-9374-08a048458deb

</td>
</tr>
</table>

## Hardware

### Main parts
- ESP32 38-pin development board (HiLetgo, ESP-WROOM-32). It must be a WROOM module; a WROVER uses GPIO16 and 17 itself.
- 4 strips of WS2812B LEDs: two of 144 and two of 156
- 2 KY-040 rotary encoders with push switches
- 5 V power supply with a 2.1 mm barrel plug
- The V3 PCB (`EasyEDA/Kaleidoscope_V3`)

### V3 PCB
| Reference | Purpose |
|---|---|
| `J1`, `J2` | Sockets the ESP32 board plugs into. The USB end is at `J1` pin 1 (Vin). |
| `DC_5V` | Power jack (PJ-002AH, rated 5 A) |
| `F1` | 5 A time-lag fuse |
| `P2` | 5 V and ground to the LED strips |
| `P1` | Data lines to LED strips 1 to 4 |
| `BUFFER1` | SN74HCT245N, raises the data lines from 3.3 V to 5 V (330 Ω in series with each) |
| `LEFT_ENCODER`, `RIGHT_ENCODER` | Screw terminals: CLK, DT, SW, 3V3, GND |
| `PHOTO` | Photoresistor (wired, but not used by the current firmware) |
| `POWER` | Jumper that powers the ESP32 from the board. **Pull it before connecting USB.** |
| `J3` | JTAG header |

All LED current passes through the jack and fuse, so the firmware limits the LEDs to 5.0 A by dimming
frames that would draw more. Keep that limit at or below the jack's 5 A rating.

### ESP32 pin assignments
| Function | GPIO |
|---|---|
| LED strip 1 | 32 on the V3 board, 14 on the original board |
| LED strips 2, 3, 4 | 27, 26, 25 |
| Left encoder CLK, DT, switch | 4, 16, 17 |
| Right encoder CLK, DT, switch | 5, 18, 19 |
| Photoresistor | 33 |
| JTAG TMS, TCK, TDI, TDO | 14, 13, 12, 15 |

The switches use the ESP32's internal pull-ups. The encoder CLK and DT lines rely on the pull-up
resistors on the KY-040 modules.

### JTAG header (`J3`)
A keyed 2x5, 2.54 mm header that matches the ESP-Prog **JTAG** connector (not its PROG connector).

| Pin | Signal | Pin | Signal |
|---|---|---|---|
| 1 | not connected | 2 | TMS |
| 3 | GND | 4 | TCK |
| 5 | GND | 6 | TDO |
| 7 | GND | 8 | TDI |
| 9 | GND | 10 | not connected |

GPIO12 (TDI) must be low at power-up. If the board does not boot with the debugger attached, unplug it
and try again.

## Controls
| Control | Action |
|---|---|
| Left button | Previous mode |
| Right button | Next mode |
| Left knob | Animation speed (steers the snake in Snake mode) |
| Right knob | Brightness |

In Kaleidoscope mode, the two knobs instead rotate the two virtual glass disks.

Settings are saved and restored after a power cycle.

## Developer Workflow
The project is built with PlatformIO. Choose the environment that matches the board:

| Board | First flash over USB | Later updates over Wi-Fi |
|---|---|---|
| V3 | `release-v3` | `release-ota-v3` |
| Original | `release` | `release-ota` |

`debug-ota` (original board) builds with serial logging at 921600 baud. `JTAG` builds and debugs with an
ESP-Prog and drives strip 1 from GPIO32, so use it with the V3 board.

### First flash
Build the `release-v3` (or `release`) environment, then, from the project folder, flash the whole image
(bootloader, partition table, SafeBoot and application):

```
python %USERPROFILE%\.platformio\packages\tool-esptoolpy\esptool.py write_flash 0x0 .pio\build\release-v3\firmware.factory.bin
```

### Updates
Upload with `release-ota-v3` (or `release-ota`), which finds the device by the name `kaleidoscope`.
You can also click the cloud upload icon on the web page, refresh to load the SafeBoot page, and drop in
the `firmware.bin` file.

### Build notes
- FastLED is pinned to 3.10.3, and `platformio.ini` selects its older RMT4 LED driver to reduce random
  sparkles while Wi-Fi is busy. FastLED 3.10.10 no longer allows that setting, so revisit both together.
- The web page the device serves is embedded in `src/WebUI.cpp`. The files in `data/` are the readable
  copies; a change there must also be made in `WebUI.cpp`.
- The encoders count in half-quadrature (two counts per click) to reject contact bounce. Read them
  with `knobClicks()`.

## User Workflow

### First Time Setup
1. The device starts without saved Wi-Fi credentials.
2. It starts an access point named `kaleidoscopeAP`.
3. Connect a phone or computer to `kaleidoscopeAP`.
4. The captive portal opens (or go to `http://192.168.4.1`).
5. Enter your Wi-Fi name and password.
6. The device saves them and reconnects.
7. Open `http://kaleidoscope.local` (or the device's IP address).

### Subsequent Starts
The device connects to the saved network. The animation runs whether or not Wi-Fi is available.

### Recovery
Reset or power cycle the device twice within 10 seconds to start SafeBoot, where new firmware can be
uploaded. `http://kaleidoscope.local/clear` forgets the saved Wi-Fi network and `/restart` reboots.

## Clock, time zone and automatic dimming
Time comes from internet time servers. The time zone is US Eastern, set in `src/RealTimeClock.cpp`.

The brightness you set applies during the day and is halved at night, fading over an hour around
sunrise and sunset. The device looks up its approximate location from its internet address
(using ip-api.com) to work out those times, and uses the coordinates in `src/WiFiHelpers.cpp` if that fails.

## REST API
| Endpoint | Methods | Returns |
|---|---|---|
| `/api/settings` | GET, POST | Current settings |
| `/api/modes` | GET | Available modes |
| `/api/faces` | GET | Available clock faces |
| `/api/drawstyles` | GET | Available draw styles |
| `/api/safeboot` | POST | Restarts into SafeBoot |

### Settings
A GET returns all of these. A POST with a JSON body sets any of them.

```json
{
    "mode": "Twinkle Fox",
    "drawStyle": "Six way",
    "brightness": 255,
    "speed": 128,
    "clockFace": "Off",
    "clockColor": "#FFFFFF"
}
```

| Setting | Values |
|---|---|
| `mode` | `Kaleidoscope`, `Plasma`, `Ripples`, `Twinkle Fox`, `AA Lines`, `Distortion Waves`, `Matrix`, `Pacifica`, `Snake`, `Fire`, or `off` |
| `drawStyle` | `Six way`, `Twelve way`, `Twenty four way` |
| `brightness` | 32 to 255 |
| `speed` | 0 (slow) to 255 (fast). Not every mode uses it. |
| `clockFace` | `Off`, `Digital`, `Analog` |
| `clockColor` | `#RRGGBB` |

`/api/modes` does not list `off`.

## Folders
| Folder | Contents |
|---|---|
| `src` | Firmware |
| `data` | Web page source files |
| `tools` | Build scripts |
| `EasyEDA/Kaleidoscope_V3` | Schematic, PCB, and the Gerber, parts list and placement files for JLCPCB |
| `docs` | Datasheets, wiring diagrams, LED maps and frame notes |
| `3dmodels` | Printable parts |
| `old`, `unused` | Superseded documents and code |
