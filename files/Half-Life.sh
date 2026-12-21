#!/bin/bash
# JimmyOS launcher for Half-Life (Xash3D FWGS) on the Miyoo Flip. Based on the
# PortMaster launcher (2025-10-04). Changes: messages go through pm_message,
# which Zlyme shows (the upstream script wrote to an ArkOS console), and the
# ArkOS-only oga_events restart is gone.

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
source $controlfolder/tasksetter
source $controlfolder/device_info.txt

[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

# Zlyme starts ports in its light CPU class (648 MHz floor). This is a 3D
# game, so ask for the class Zlyme gives its N64 emulators (1104 MHz floor).
# NextUI goes back to its own class on exit. Other firmwares skip this.
command -v zlyme-governor >/dev/null 2>&1 && zlyme-governor emu n64 >/dev/null 2>&1
CUR_TTY=/dev/tty0

SCRIPTDIR="$(dirname "$0")"
PORTDIR="/$directory/ports/"
GAMEDIR="${PORTDIR}/Half-Life"
cd $GAMEDIR

# Grab text output...
$ESUDO chmod 666 $CUR_TTY
$ESUDO touch log.txt
$ESUDO chmod 666 log.txt
export TERM=linux
printf "\033c" > $CUR_TTY

## Load directly into a mod
RUNMOD=

# Install half life binaries / config files
if [[ -f "${GAMEDIR}/binaries/valve_first_run" ]]; then
  if [[ ! -f "${GAMEDIR}/valve/halflife.wad" ]]; then
    pm_message "Half-Life needs your game files. Copy the valve folder from Steam into Roms/Ports (PORTS)/Half-Life/valve on the SD card."
    sleep 8
    pm_finish
    exit 1
  fi

  pm_message "Setting up Half-Life for the Flip..."

  $ESUDO cp -rfv "${GAMEDIR}/binaries/valve" "${GAMEDIR}/" | $ESUDO tee -a ./log.txt

  # Mark step as done
  $ESUDO rm -fv "${GAMEDIR}/binaries/valve_first_run" | $ESUDO tee -a ./log.txt
fi

# Do bshift install if the files exist
if [[ -f "${GAMEDIR}/bshift/halflife.wad" ]] && [[ -f "${GAMEDIR}/binaries/bshift_first_run" ]]; then

  pm_message "Setting up Blue Shift..."

  $ESUDO cp -rfv "${GAMEDIR}/binaries/bshift" "${GAMEDIR}/" | $ESUDO tee -a ./log.txt

  # Make mod run script
  $ESUDO cp -v "${SCRIPTDIR}/Half-Life.sh" "${SCRIPTDIR}/Half-Life Blue Shift.sh" | $ESUDO tee -a ./log.txt
  $ESUDO sed -i 's/RUNMOD=/RUNMOD="-game bshift"/' "${SCRIPTDIR}/Half-Life Blue Shift.sh"

  # Mark step as done
  $ESUDO rm -fv "${GAMEDIR}/binaries/bshift_first_run" | $ESUDO tee -a ./log.txt
fi

# Do opforce install if the files exist
if [[ -f "${GAMEDIR}/gearbox/OPFOR.WAD" ]] && [[ -f "${GAMEDIR}/binaries/gearbox_first_run" ]]; then

  pm_message "Setting up Opposing Force..."

  $ESUDO cp -rfv "${GAMEDIR}/binaries/gearbox" "${GAMEDIR}/" | $ESUDO tee -a ./log.txt

  # Make mod run script
  $ESUDO cp -v "${SCRIPTDIR}/Half-Life.sh" "${SCRIPTDIR}/Half-Life Opposing Force.sh"  | $ESUDO tee -a ./log.txt
  $ESUDO sed -i 's/RUNMOD=/RUNMOD="-game gearbox"/' "${SCRIPTDIR}/Half-Life Opposing Force.sh"

  # Mark step as done
  $ESUDO rm -fv "${GAMEDIR}/binaries/gearbox_first_run"  | $ESUDO tee -a ./log.txt
fi

DEVICE_ARCH="${DEVICE_ARCH:-aarch64}"

$ESUDO chmod 666 /dev/tty1
$ESUDO chmod 666 /dev/uinput
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
export LD_LIBRARY_PATH="$GAMEDIR/libs.${DEVICE_ARCH}:$LD_LIBRARY_PATH:/usr/lib32:$GAMEDIR/valve/dlls:$GAMEDIR/valve/cl_dlls"

$GPTOKEYB "xash3d.${DEVICE_ARCH}" &
$TASKSET ./xash3d.${DEVICE_ARCH} -ref gles2 -fullscreen -console $RUNMOD 2>&1 | tee -a ./log.txt

$ESUDO kill -9 $(pidof gptokeyb)
unset LD_LIBRARY_PATH
unset SDL_GAMECONTROLLERCONFIG

pm_finish

