---
name: miserable-xfce-verify
description: Chọn và chạy kiểm thử cô lập trong Miserable Xfce khi thay đổi bộ cài, rollback, cấu hình Eww/Xfce, asset, build, panel hoặc phiên X11.
---

# Kiểm chứng Miserable Xfce

Từ gốc repo, xem diff và chọn phép kiểm tra theo hành vi cần chứng minh.

| Thay đổi | Phép kiểm tra |
| --- | --- |
| Apply, cài lại, rollback, TOML cá nhân hoặc cấu hình theo máy | Chạy `python -m unittest discover -s tests -v` với Python 3.11+. Bộ thử tạo home tạm, kiểm tra file có sẵn, symlink, rollback và các tuỳ chọn thiết bị. |
| XFConf, launcher, theme, widget hoặc helper | Dùng cùng bộ thử để kiểm tra XML, launcher, cú pháp Bash, tham chiếu asset và các hành vi được mô phỏng. Test live apply cần `dbus-run-session` và `xfconf-query` để chạy với D-Bus cô lập. |
| Build, tương thích distro, panel/plugin hoặc hành vi X11 | Khi cần xác minh lúc chạy và Docker khả dụng, chạy `docker compose run --build --rm cachyos` hoặc `docker compose run --build --rm xubuntu`. Chạy cả hai khi thay đổi ảnh hưởng cả hai distro. Đọc log và ảnh tại `.build/docker-check/<distro>/evidence/`. |

Để xem trước cấu hình được triển khai, dùng một home tạm mới.

```bash
staging=$(mktemp -d /tmp/miserable-xfce.XXXXXXXX)
python -B scripts/apply.py --target "$staging" --dry-run
```

Để kiểm tra cây file tạo ra, chạy lại lệnh trên với cùng target và bỏ `--dry-run`. Thêm `--include-built` khi cần xác minh thành phần đã build.

Xem `docs/setup.md` cho luồng CachyOS thật và `docs/xubuntu.md` cho phạm vi Docker. Dùng home tạm và Xvfb cho kiểm tra thường lệ. Chỉ chạy cài đặt hệ thống, đổi cấu hình phiên thật hoặc thử thiết bị thật khi người dùng yêu cầu thao tác đó.

Ghi lệnh, kết quả và phép thử bị bỏ qua, kể cả trường hợp thiếu runtime. Bằng chứng trong Xvfb áp dụng cho phiên thử ảo. Đăng nhập LightDM, thứ tự autostart và thiết bị thật cần bằng chứng từ máy đích.
