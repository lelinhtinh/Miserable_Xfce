# Khả năng chạy trên Xubuntu

**Xubuntu 26.04 LTS amd64, phiên X11, là ứng viên phù hợp để thử bộ desktop.** Bản này dùng Xfce 4.20 và kho Ubuntu có Docklike, Whisker, PulseAudio plugin và xcape. Với 24.04 LTS, danh mục gói chính thức hiện không liệt kê Docklike cho Noble, nên muốn giữ đúng panel cần bổ sung plugin từ nguồn tương thích. [Xubuntu 26.04](https://xubuntu.org/news/xubuntu-26-04-released/) · [Gói Xfce trên 26.04](https://packages.ubuntu.com/resolute/amd64/xfce/) · [Danh sách bản phát hành có Docklike](https://packages.ubuntu.com/search?keywords=xfce4-docklike-plugin) · [Gói xcape](https://packages.ubuntu.com/resolute/xcape)

| Phần | Đánh giá |
| --- | --- |
| Theme, fonts, hình nền, XFConf, Thunar | Có thể dựng vào home tạm bằng Python 3.11+ và dùng lại trên Xfce. Chạy trong phiên thật vẫn cần plugin, launcher và dịch vụ tương ứng. |
| Panel, widget, Overview, tiling, phím Super | Cần X11. Build Eww, Skippy và plugin âm lượng trên distro đích, lấy xcape từ gói Ubuntu. Cortile đi kèm là binary amd64. Bước build đọc thư mục thư viện của panel qua `pkg-config` và thêm liên kết cho `pulseaudio-fixed` ở đúng thư mục multiarch trên Ubuntu. [Vị trí module Ubuntu](https://packages.ubuntu.com/resolute/amd64/xfce4-pulseaudio-plugin/filelist) |
| Script Python và ứng dụng mặc định | Repo gọi cả `python` và `/usr/bin/python`, kể cả trong user service. Trên Ubuntu dùng được `python-is-python3`, `python3-gi`, `python3-xlib` và `python3-psutil`. Khi dùng `xubuntu-desktop-minimal` với `--no-install-recommends`, cài thêm `xfce4-terminal` cho lối tắt của repo. Đổi Pamac, Chrome, các app ghim và đường dẫn Data trong TOML theo máy đích. [Gói python-is-python3](https://packages.ubuntu.com/resolute/python-is-python3) |
| Bộ cài hệ thống | `--snapshot`, `--baseline` và `--packages` bị chặn ngoài CachyOS. Chúng dùng pacman và quy trình migration riêng, với snapshot Btrfs/Snapper trước bước baseline. Cần quy trình APT và sao lưu phù hợp với Xubuntu. LocalSend có bản Linux riêng để dùng trên distro đích. [LocalSend](https://localsend.org/download) |
| GPU, âm thanh, bộ gõ và TPM | Đặt `display.physical_at_login = false` khi dùng bố cục màn hình riêng. Chọn cấu hình NVIDIA/EDID, codec, DAC và Lotus theo thiết bị/phần mềm thực tế. Việc chuyển audio stack hoặc cài TPM cần kiểm tra riêng với phiên bản WirePlumber/systemd, LightDM và phần cứng đích. |

## Kiểm tra thử

Các lệnh dưới đây dựng lớp cấu hình vào một thư mục tạm riêng.

```bash
staging=$(mktemp -d /tmp/miserable-xfce.XXXXXXXX)
python3 scripts/apply.py --target "$staging" --dry-run
python3 scripts/apply.py --target "$staging"
```

Luồng apply với `--include-built` kiểm tra đủ thành phần build trước khi cài. Máy ảo Xubuntu X11 có thể dùng để kiểm tra tiếp đăng nhập LightDM và trạng thái `systemctl --user --failed` sau đăng nhập.

## Kết quả Docker ngày 03/12/2026

Đã build độc lập và áp dụng cùng bộ cấu hình trong `miserable-xfce-cachyos` và `miserable-xfce-xubuntu`. Container thứ hai dùng `ubuntu:26.04` và metapackage `xubuntu-desktop-minimal`. Cả hai chạy Xvfb ở 1280×800, dùng cùng tùy chỉnh thử cho Data, ứng dụng ghim và mạng.

| Kiểm tra | CachyOS | Xubuntu 26.04 |
| --- | --- | --- |
| Build đầy đủ và áp dụng vào `/home/desktop` | Đạt | Đạt |
| Unit test trên X11 ảo | 20/20 | 20/20 |
| Panel 46 px, bốn workspace, theme và plugin Docklike, Whisker, PulseAudio tùy chỉnh | Đạt | Đạt |
| Chạm Super, Ctrl+Space, Ctrl+Tab và mở Sidebar/System Stats | Đạt | Đạt |
| Tray hiển thị và Ctrl+Alt+Shift+T bật rồi tắt Cortile | Đạt | Đạt |
| Đổi đầu ra chuyển stream đang phát, cả ba phím Print mở Flameshot từ menu âm lượng | Đạt | Đạt |
| Cài cấu hình, ảnh nền LightDM và avatar qua AccountsService | Đạt | Đạt |

So sánh ảnh X11 cho kết quả hình nền khớp từng pixel. Vùng làm việc là 1280×754 trên cả bốn workspace. Sidebar có cùng kích thước 394×383 và System Stats có cùng kích thước 489×382, đều ở cùng tọa độ X11. Số đo trong widget và đồng hồ lấy dữ liệu lúc chạy.

Các tiến trình tương ứng với user service được khởi chạy trực tiếp trong phiên thử Xvfb. Boot, đăng nhập LightDM, thứ tự autostart qua systemd và phần cứng thật cần kiểm tra trên máy đích. Log và ảnh của lần chạy này ở `.build/docker-parity/`.

## Kiểm thử lại bằng Docker

Từ thư mục gốc của repo, dùng Docker Engine và Compose để chạy từng distro.

```bash
docker compose run --build --rm cachyos
docker compose run --build --rm xubuntu
```

Các lệnh đọc mã nguồn từ repo, build bằng công cụ của từng distro và cài cấu hình vào tài khoản thử nghiệm trong container. Bài thử chạy unit test, mở Xfce trong Xvfb, xác minh plugin và các phím tắt, rồi dùng hai đầu ra âm thanh ảo để thử chuyển luồng và mở Flameshot. Mỗi lệnh trả lỗi nếu một bước kiểm tra thất bại.

Ảnh, log và số đo cửa sổ được lưu trong `.build/docker-check/cachyos/evidence/` và `.build/docker-check/xubuntu/evidence/`. Bộ thử dùng amd64, dữ liệu lưu riêng cho mỗi distro và ảnh chụp màn hình ở 1280×800.
