import subprocess
import sys
from pathlib import Path

import gi

gi.require_version("Gtk", "3.0")
from gi.repository import GLib, Gtk


def main():
    dialog = Gtk.MessageDialog(
        title="Dọn dẹp",
        message_type=Gtk.MessageType.WARNING,
        text="Dọn Thùng rác và xóa lịch sử tệp gần đây?",
    )
    dialog.set_position(Gtk.WindowPosition.CENTER)
    dialog.format_secondary_text(
        "Các mục trong Thùng rác sẽ bị xóa vĩnh viễn. "
        "Xóa lịch sử tệp gần đây chỉ gỡ các mục khỏi danh sách."
    )
    dialog.add_button("Hủy", Gtk.ResponseType.CANCEL)
    dialog.add_button("Dọn dẹp", Gtk.ResponseType.OK)
    dialog.set_default_response(Gtk.ResponseType.CANCEL)
    response = dialog.run()
    dialog.destroy()
    if response != Gtk.ResponseType.OK:
        return 0

    failures = []
    try:
        subprocess.run(["gio", "trash", "--empty"], check=True)
    except (OSError, subprocess.CalledProcessError) as error:
        print(error, file=sys.stderr)
        failures.append("Không thể dọn hết Thùng rác.")

    try:
        (Path(GLib.get_user_data_dir()) / "recently-used.xbel").unlink(missing_ok=True)
    except OSError as error:
        print(error, file=sys.stderr)
        failures.append("Không thể xóa lịch sử tệp gần đây.")

    message = "\n".join(failures) or "Đã dọn Thùng rác và xóa lịch sử tệp gần đây."
    subprocess.run(["notify-send", "Dọn dẹp", message], check=False)
    return int(bool(failures))


if __name__ == "__main__":
    sys.exit(main())
