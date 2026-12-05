# Hướng dẫn Codex cho Miserable Xfce

- `home/` là cây cấu hình dùng chung. Khi sửa tuỳ chọn cá nhân, đối chiếu `home/.config/eww/settings.toml`, script đọc giá trị và `docs/settings.md`.
- Với bộ cài, xem điểm vào ở `scripts/installer.sh` và kiểm tra cài lại, lưu cấu hình cá nhân, backup và rollback theo phần thay đổi. Với build, đối chiếu `config/sources.lock.json`, `patches/` và `vendor/`.
- Dùng môi trường cô lập để kiểm thử. Chỉ chạy cài đặt hệ thống hoặc thao tác trên phiên Xfce thật khi người dùng yêu cầu thao tác đó.

## Phối hợp agent

Agent chính xác định các tiêu chí nghiệm thu từ yêu cầu người dùng, thực hiện thay đổi và tích hợp kết quả. Xử lý trực tiếp các chỉnh sửa nhỏ, ít rủi ro.

Khi người dùng yêu cầu multi-agent hoặc thay đổi đáng kể tới bộ cài, rollback, phiên X11 hay khả năng tương thích giữa các distro, hãy giao phần rà soát và kiểm thử độc lập cho subagent sau khi diff sẵn sàng. Dùng tối đa hai subagent đồng thời. Giao cho mỗi agent yêu cầu gốc, phạm vi file, tiêu chí cần kiểm tra và trạng thái diff.

- `xfce_reviewer` rà diff so với yêu cầu và tìm hồi quy; báo lỗi với đường dẫn, dòng và tình huống phát sinh.
- `xfce_verifier` chạy kiểm thử cô lập theo `$miserable-xfce-verify`; báo lệnh, kết quả và các kiểm tra bị bỏ qua. Khi thiếu skill, dùng `python -m unittest discover -s tests -v` và xem `docs/xubuntu.md` nếu cần kiểm thử X11 hoặc distro.

Khi phiên làm việc thiếu vai trò tuỳ chỉnh, giao cùng phạm vi cho các subagent có sẵn. Agent chính đợi các báo cáo, đối chiếu phát hiện với diff, xử lý lỗi xác nhận được và chạy lại kiểm tra liên quan sau mỗi bản sửa. Đối chiếu từng tiêu chí nghiệm thu với kết quả cuối cùng và ghi rõ phần còn thiếu bằng chứng.
