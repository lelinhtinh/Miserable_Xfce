#!/usr/bin/env bash
set -euo pipefail
cd "$CHECKOUT"
export LC_ALL=C.UTF-8 TZ=UTC
export XDG_CURRENT_DESKTOP=XFCE XDG_SESSION_DESKTOP=xfce XDG_SESSION_TYPE=x11
if [[ ${1:-} != session ]]; then
    export XDG_RUNTIME_DIR
    XDG_RUNTIME_DIR=$(mktemp -d /tmp/miserable-runtime.XXXXXXXX)
    trap 'rm -rf -- "$XDG_RUNTIME_DIR" 2>/dev/null || true' EXIT
fi
export DISPLAY=:81 PANEL_DEBUG=module,module-factory
if [[ ${1:-} != session ]]; then
    mkdir -p "$HOME/.config/eww"
    sed -e 's|data_path = "/mnt/data"|data_path = "/work"|' \
        -e 's/^ping_host = .*/ping_host = "127.0.0.1"/' \
        -e 's/physical_at_login = true/physical_at_login = false/' \
        -e 's/^pinned_apps = .*/pinned_apps = ["thunar", "xfce4-terminal", "org.xfce.mousepad"]/' \
        home/.config/eww/settings.toml > "$HOME/.config/eww/settings.toml"
    # The offline guard uses the actual passwd home, so a fresh container starts here.
    bash scripts/installer.sh --apply
    dbus-run-session -- bash "$docker_dir/smoke.sh" session
    exit
fi

pids=()
cleanup() {
    "$HOME/.local/bin/eww" kill >/dev/null 2>&1 || :
    if (("${#pids[@]}")); then
        kill "${pids[@]}" 2>/dev/null || :
        wait "${pids[@]}" 2>/dev/null || :
    fi
}
trap cleanup EXIT
start() {
    local name=$1
    shift
    "$@" > "$EVIDENCE/$name.log" 2>&1 &
    pids+=("$!")
}
await_condition() {
    for ((attempt=0;attempt<80;attempt++)); do
        if "$@" >/dev/null 2>&1; then return; fi
        sleep 0.2
    done
    printf 'Timed out: %s\n' "$*" >&2
    return 1
}
visible() { xdotool search --onlyvisible --name "$1"; }
present_in_tree() { xwininfo -root -tree | grep -F "$1" >/dev/null; }
module_mapped() {
    local maps
    for maps in /proc/[0-9]*/maps; do
        if grep -F "lib$1.so" "$maps" >/dev/null 2>&1; then return 0; fi
    done
    return 1
}
snap() {
    if command -v magick >/dev/null; then
        magick import -window root "$EVIDENCE/$1.png"
    else
        import -window root "$EVIDENCE/$1.png"
    fi
}

start xvfb Xvfb "$DISPLAY" -screen 0 1280x800x24 -dpi 96 -nolisten tcp
await_condition xdpyinfo
python -m unittest discover -s tests -v 2>&1 | tee "$EVIDENCE/tests.log"
start sound pulseaudio --daemonize=no --exit-idle-time=-1
await_condition pactl info
pactl load-module module-null-sink sink_name=parity_a sink_properties=device.description=Parity-A
pactl load-module module-null-sink sink_name=parity_b sink_properties=device.description=Parity-B
pactl set-default-sink parity_a
# In this Xvfb session the services run under the test supervisor.
# Adapt only the requests to start the already running processes.
mkdir -p "$XDG_RUNTIME_DIR/bin"
cat > "$XDG_RUNTIME_DIR/bin/systemctl" <<'SYSTEMCTL'
#!/usr/bin/env bash
[[ $1 == --user && $2 == start ]] || exit 2
case $3 in
    skippy-overview.service) exec pgrep -x skippy-xd ;;
    miserable-sidebar-anchor.service) exec pgrep -f '[m]iserable-xfce/sidebar-anchor.py' ;;
    *) exit 2 ;;
esac
SYSTEMCTL
chmod +x "$XDG_RUNTIME_DIR/bin/systemctl"
export PATH="$XDG_RUNTIME_DIR/bin:$PATH"

start settings xfsettingsd --replace
start wm xfwm4 --replace
await_condition xdotool get_num_desktops
python "$HOME/.local/share/miserable-xfce/configure.py"
start desktop xfdesktop
start panel xfce4-panel
await_condition visible '^xfce4-panel$'
await_condition module_mapped pulseaudio-fixed
await_condition module_mapped docklike
await_condition module_mapped whiskermenu
test "$(xfconf-query -c xfce4-panel -p /panels/panel-2/size)" = 46
test "$(xdotool get_num_desktops)" = 4
test "$(xfconf-query -c xsettings -p /Net/ThemeName)" = Lavanda-Dark-Compact-Tokyonight
test "$(xfconf-query -c xsettings -p /Net/IconThemeName)" = Numix-Circle
printf 'PASS panel height 46, workspace count 4, theme, Docklike, Whisker, patched PulseAudio\n'

helper="$HOME/.local/share/miserable-xfce"
bin="$HOME/.local/bin"
python "$HOME/.config/cortile/start-disabled.py"
start cortile "$bin/cortile"
start overview "$bin/skippy-xd" --start-daemon
start sidebar-anchor python "$helper/sidebar-anchor.py"
start display-tray python "$helper/display-tray.py"
"$bin/xcape" -t 500 -e 'Super_L=Control_L|Alt_L|Shift_L|F11;Super_R=Control_L|Alt_L|Shift_L|F11'
await_condition present_in_tree miserable-display
sleep 2
snap desktop
xdotool key Super_L
await_condition visible '^xfce4-popup-whiskermenu$|^Whisker Menu$|^whiskermenu$'
snap whisker
xdotool key Escape
xdotool key ctrl+space
await_condition visible '^Applications$|^rofi - drun$'
snap applications
xdotool key Escape
printf 'PASS tray, Super opens Whisker, Ctrl+Space opens Rofi\n'

for widget in sidebar sysstat; do
    "$helper/toggle-widget.sh" "$widget"
    await_condition visible "^Eww - $widget$"
    sleep 1
    xwininfo -id "$(visible "^Eww - $widget$" | sed -n '1p')" > "$EVIDENCE/$widget.geometry"
    snap "$widget"
    "$bin/eww" close "$widget"
done
printf 'PASS Eww Sidebar and System Stats\n'
"$bin/eww" get musicdata | jq -er .art | xargs -r test -f

start terminal xfce4-terminal --disable-server --title=Parity-terminal
await_condition visible Parity-terminal
xdotool key ctrl+Tab
await_condition visible "^skippy-xd fullscreen window$"
sleep 1
xwininfo -root -tree > "$EVIDENCE/overview.windows"
snap overview
xdotool key Escape
printf 'PASS Ctrl+Tab opens Skippy overview\n'

tiling_state() {
    local state
    state=$(find "$HOME/.cache/cortile" -path '*/workspace-0/*.json' -print -quit)
    [[ -n $state ]] && jq -e --argjson expected "$1" '.Tiling == $expected' "$state"
}
await_condition tiling_state false
xdotool key ctrl+alt+shift+t
await_condition tiling_state true
xdotool key ctrl+alt+shift+t
await_condition tiling_state false
printf 'PASS Ctrl+Alt+Shift+T toggles Cortile\n'

xprop -root _NET_WORKAREA _NET_NUMBER_OF_DESKTOPS > "$EVIDENCE/workarea.txt"
xwininfo -root -tree > "$EVIDENCE/windows.txt"
bash "$docker_dir/audio-check.sh" 2>&1 | tee "$EVIDENCE/audio.log"
printf 'PASS X11 smoke complete\n'
