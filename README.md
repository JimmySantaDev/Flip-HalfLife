# Half-Life for the Miyoo Flip

Half-Life on the Xash3D FWGS engine, set up for the Miyoo Flip running JimmyOS or Zlyme. Blue Shift and Opposing Force work too if you add their files. The release zip copies straight onto the SD card. No game data is included: you add your own copy.

## Install

1. Buy Half-Life on [Steam](https://store.steampowered.com/app/70/HalfLife/) and install it on your Mac. Steam has a Mac version.
2. Download `Flip-HalfLife.zip` from the latest release and unzip it onto the root of the Flip's main SD card.
3. Copy the `valve` folder from Steam (on a Mac: `~/Library/Application Support/Steam/steamapps/common/Half-Life/valve`) into `Roms/Ports (PORTS)/Half-Life/valve/`.
4. Optional: copy `bshift` (Blue Shift) and `gearbox` (Opposing Force) the same way. Each gets its own entry in Ports after the first start.
5. On the Flip, open Ports and start **Half-Life**.

## Flip settings

| Setting | Value | Why |
| --- | --- | --- |
| Frame rate cap | 60 with VSync | Matches the 60 Hz panel; no tearing |
| FPS counter | Off | It was on by default |
| Anisotropic filtering | 2x | 8x costs the Mali-G52 more than it shows at 640x480 |

On Zlyme the launcher asks for the CPU class Zlyme gives its N64 emulators (1104 MHz minimum instead of the 648 MHz Ports default), so 3D scenes don't stutter while the CPU speeds up. The Flip returns to its normal class when you leave the game.

## Controls

| Flip | Game |
| --- | --- |
| Left stick | Move |
| Right stick | Look |
| R1 | Fire |
| R2 | Secondary fire |
| L1 | Crouch |
| L2 | Walk |
| A | Use |
| B | Jump |
| Y | Reload |
| X | Flashlight |
| D-pad left / right | Previous / next weapon |
| D-pad down | Last weapon |
| Start | Pause |
| Hold Select + R1 / L1 | Quick save / quick load |
| Menu + Start | Quit to the Flip menu |

## How this repo works

`port.lock` pins the PortMaster build by URL and SHA-256. `files/` holds the Flip changes, laid over the port. `build.py` downloads the pin, checks it, drops the x86_64 builds and writes the SD card zip. `names.txt` sets the game's name on the Flip's Ports list and its box art. Publishing a release on GitHub, such as `v1`, builds the zip in GitHub Actions and attaches it to the release.

The engine is [Xash3D FWGS](https://github.com/FWGS/xash3d-fwgs); the PortMaster package is by kloptops. This repo only adds the Flip setup.
