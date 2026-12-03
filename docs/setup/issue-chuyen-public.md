Trước hạn nộp bài, chuyển repo từ Private sang Public. Làm lần lượt, tick từng mục:

- [ ] Quét lịch sử commit tìm khóa hoặc mật khẩu lỡ để lại, ví dụ `git log -p | grep -iE "AKIA|secret|password|api[_-]?key"`; có gì thì đổi khóa đó ngay rồi mới tiếp tục
- [ ] Không còn file `.env`, `*.pem` hay cấu hình chứa thông tin nhạy cảm trong repo (`git ls-files | grep -iE "\.env|\.pem|credentials"`)
- [ ] Dữ liệu trong `seed/` hoàn toàn là dữ liệu giả
- [ ] Vai trò AWS của GitHub Actions (OIDC) chỉ tin cậy đúng repo này và nhánh `main`
- [ ] Rà README và tài liệu: bỏ ghi chú nội bộ, thông tin cá nhân; điền tên và vai trò thành viên
- [ ] Settings → Code security: bật **Secret scanning** và **Push protection**
- [ ] Settings → General → Danger Zone → **Change visibility → Make public**
- [ ] Gửi link repo cho giảng viên và ghi vào bài nộp
