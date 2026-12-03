# Tính năng hiện có

| Tính năng | Đã triển khai |
| --- | --- |
| Giao diện Xfce | Panel dưới với Whisker, Docklike, Clock và tray. Bốn workspace, theme Lavanda và Miserable-Chrome, icon Numix, font Overpass và hình nền theo màn hình đang kết nối. |
| Tìm ứng dụng và quản lý cửa sổ | Chạm Super mở Whisker, Ctrl+Space mở danh sách ứng dụng Rofi, Ctrl+Tab mở Overview bằng Skippy. Cortile có phím Ctrl+Alt+Shift+T để bật/tắt tiling và khởi động với tiling tắt. |
| Sidebar và System Stats | Sidebar tự neo theo panel, có lịch, thời tiết, điều khiển trình phát MPRIS và thao tác nhanh. System Stats hiển thị CPU, RAM, swap, tiến trình và dung lượng filesystem chứa thư mục Data đã cấu hình. |
| Âm lượng và chụp màn hình | Plugin PulseAudio tùy chỉnh chuyển các stream đang phát sang đầu ra mới và cho phép gọi Flameshot khi menu âm lượng đang mở. Print, Shift+Print và Alt+Print gọi trình chụp của repo. |
| Màn hình thật và ảo | Tray và Ctrl+Alt+M/P dùng XRandR để xem trạng thái và chuyển cổng đã cấu hình. Tạo đầu ra ảo NVIDIA/EDID là bước cài riêng. |
| Bộ gõ và tích hợp desktop | Cấu hình Fcitx5/Lotus, ứng dụng mặc định, bookmark GTK, thao tác mở terminal trong Thunar và autostart cho ứng dụng có sẵn. Lotus cần cài thêm. |
| Chia sẻ tệp trong mạng LAN | Mã hiện có của bước cài package trên CachyOS khai báo LocalSend và lưu quy tắc UFW cho TCP/UDP 53317. Lượt rà soát này xác nhận luồng trong mã, chưa kiểm tra truyền tệp giữa hai thiết bị. |
| Cài lại và khôi phục | Apply sao lưu file sắp ghi, hỗ trợ dry-run và rollback, giữ TOML cá nhân và một số cấu hình đã có. Quy trình snapshot hệ thống dùng Btrfs/Snapper trên CachyOS. |

## Tùy chọn cài riêng

- [Khôi phục cấu hình phần cứng](restore.md) gồm NVIDIA/EDID, PulseAudio/Bluetooth, WirePlumber, DAC USB và dịch vụ Lotus.
- [Mở GNOME Keyring bằng TPM 2.0](keyring-tpm.md) là tích hợp tùy chọn sau khi đăng nhập LightDM.
- Hình nền và avatar màn hình đăng nhập dùng GTK greeter chuẩn và AccountsService. Lệnh dưới đây dùng cho máy đã cài LightDM và `lightdm-gtk-greeter`.

  ```bash
  sudo bash scripts/install_greeter_appearance.sh "$USER" /duong/dan/hinh-nen.png /duong/dan/avatar.png
  ```

  Thay hai đường dẫn bằng ảnh thật. Script lưu các file cũ và thông tin avatar trước khi áp dụng. Thay đổi có hiệu lực ở lần mở greeter tiếp theo.

Các kết quả chạy trên máy nguồn được ghi trong [nhật ký kiểm chứng](validation.md). Các giá trị có thể sửa nằm trong [hướng dẫn tùy chỉnh](settings.md).
