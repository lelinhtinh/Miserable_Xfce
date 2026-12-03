#!/usr/bin/env bash
set -euo pipefail
docker_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source_root=$(dirname -- "$docker_dir")
test -f "$source_root/config/sources.lock.json"

if (( EUID == 0 )); then
    # Ubuntu images can already reserve UID 1000 for the ubuntu account.
    if account=$(getent passwd 1000); then
        account=${account%%:*}
        if [[ $account != desktop ]]; then
            usermod -l desktop -d /home/desktop "$account"
        fi
    else
        useradd -M -u 1000 -d /home/desktop -s /bin/bash desktop
    fi
    install -d -o desktop -g "$(id -gn desktop)" /home/desktop /work
    mkdir -p /run/dbus
    if [[ ! -s /etc/machine-id ]]; then
        dbus-uuidgen > /etc/machine-id
    fi
    if [[ ! -S /run/dbus/system_bus_socket ]]; then
        dbus-daemon --system --fork
    fi
    exec runuser -u desktop -- bash "$0"
fi

export CARGO_HOME=/work/cargo
export EVIDENCE="${EVIDENCE:-/work/evidence}"
export docker_dir
mkdir -p "$CARGO_HOME" "$EVIDENCE" /work/build
exec 9>/work/.lock
flock -x 9
checkout=$(mktemp -d /work/source.XXXXXXXX)
trap 'rm -rf -- "$checkout"' EXIT
export CHECKOUT=$checkout
tar -C "$source_root" --exclude=__pycache__ --exclude='*.pyc' -cf - \
    config home patches scripts tests vendor | tar -xf - -C "$CHECKOUT"
cd "$CHECKOUT"
ln -s /work/build .build

bash scripts/installer.sh --build 2>&1 | tee "$EVIDENCE/build.log"
bash "$docker_dir/smoke.sh" 2>&1 | tee "$EVIDENCE/smoke.log"
