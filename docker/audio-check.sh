#!/usr/bin/env bash
set -euo pipefail
sound_pid=
cleanup() {
  if [[ -n $sound_pid ]]; then kill "$sound_pid" 2>/dev/null || :; fi
  xdotool key Escape
}
trap cleanup EXIT

find_window() { python "$docker_dir/pulse-windows.py" | awk "$1"; }
snap() {
  if command -v magick >/dev/null; then
    magick import -window root "$EVIDENCE/$1.png"
  else
    import -window root "$EVIDENCE/$1.png"
  fi
}
await_condition() {
  for ((attempt=0;attempt<60;attempt++)); do
    if "$@"; then return; fi
    sleep .15
  done
  printf 'Timed out: %s\n' "$*" >&2
  return 1
}
open_menu() {
  local id x y width height
  read -r id x y width height _ < <(find_window '$3 == 754')
  xdotool key Escape mousemove "$((x + width / 2))" "$((y + height / 2))" click 1
  await_condition menu_open
}
menu_open() { [[ -n $(find_window '$4 > 300 && $5 > 100') ]]; }
submenu_open() { [[ -n $(find_window '$4 > 100 && $4 < 300 && $5 > 70') ]]; }
input_on_sink() {
  local sink
  sink=$(pactl --format=json list sinks | jq -r --arg name "$1" '.[] | select(.name == $name) | .index')
  pactl --format=json list sink-inputs |
    jq -e --argjson sink "$sink" '.[] | select(.properties["application.name"] == "ParityAudio") | .sink == $sink' >/dev/null
}

pactl set-default-sink parity_a
pacat --raw --playback --client-name=ParityAudio /dev/zero >/dev/null 2>&1 &
sound_pid=$!
await_condition input_on_sink parity_a
open_menu
sleep .3
read -r id x y width height title < <(find_window '$4 > 300 && $5 > 100')
xdotool mousemove "$((x + width - 55))" "$((y + 90))"
await_condition submenu_open
sleep .4
snap pulseaudio-outputs
read -r id x y width height title < <(find_window '$4 > 100 && $4 < 300 && $5 > 70')
xdotool mousemove "$((x + width / 2))" "$((y + 78))" click 1
await_condition input_on_sink parity_b
test "$(pactl get-default-sink)" = parity_b
printf 'PASS choosing Parity-B moved the already playing stream from Parity-A\n'

for key in Print Shift+Print Alt+Print; do
  open_menu
  sleep .2
  xdotool key "$key"
  await_condition xdotool search --onlyvisible --class flameshot
  if [[ $key == Print ]]; then snap flameshot; fi
  xdotool key Escape
  sleep .3
  printf 'PASS %s opened Flameshot from within the PulseAudio menu\n' "$key"
done
