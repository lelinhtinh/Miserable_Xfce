#!/usr/bin/env bash
# Usage: sudo bash scripts/install_greeter_appearance.sh USER WALLPAPER AVATAR
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
[[ $EUID == 0 && $# == 3 ]] || { echo 'Usage (root): install_greeter_appearance.sh USER WALLPAPER AVATAR' >&2; exit 1; }
account=$1
account_uid=$(id -u -- "$account")
[[ $account_uid != 0 ]] || { echo 'Choose a desktop account.' >&2; exit 1; }
[[ -f $2 && -f $3 ]] || { echo 'Wallpaper and avatar must be existing image files.' >&2; exit 1; }
command -v lightdm-gtk-greeter >/dev/null || {
  echo 'Install the lightdm-gtk-greeter package first.' >&2; exit 1;
}
appearance=70-desktop-appearance.conf
config_dir=/etc/lightdm/lightdm-gtk-greeter.conf.d
account_path=/org/freedesktop/Accounts/User$account_uid
original_icon=$(busctl get-property org.freedesktop.Accounts "$account_path" org.freedesktop.Accounts.User IconFile)
mkdir -p -- /var/backups
backup_dir=$(mktemp -d /var/backups/lightdm-appearance.XXXXXXXX)
printf '%s\n' "$original_icon" > "$backup_dir/original-icon.txt"
for file in "$config_dir/$appearance" /usr/local/share/lightdm/assets/background.png /usr/local/share/lightdm/assets/avatar.png; do
  if [[ -e $file ]]; then cp -a --parents "$file" "$backup_dir/"; fi
done
install -d -m 755 /usr/local/share/lightdm/assets "$config_dir"
install -m 644 -- "$2" /usr/local/share/lightdm/assets/background.png
install -m 644 -- "$3" /usr/local/share/lightdm/assets/avatar.png
busctl call org.freedesktop.Accounts "$account_path" org.freedesktop.Accounts.User SetIconFile s /usr/local/share/lightdm/assets/avatar.png
install -m 644 "$root/config/lightdm/$appearance" "$config_dir/"
printf 'Applies at the next greeter. Previous files: %s\n' "$backup_dir"
