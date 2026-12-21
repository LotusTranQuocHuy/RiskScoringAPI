Repo đã Public từ tuần 2, nên cả nhóm phải giữ repo sạch ngay từ giờ. Rà soát lần lượt, tick từng mục, và làm lại một lần nữa trước hạn nộp:

- [ ] Quét lịch sử commit tìm khóa hoặc mật khẩu lỡ để lại, ví dụ `git log --all -p | grep -iE "AKIA|ASIA|secret_access_key|password"`; có gì thì đổi khóa đó ngay rồi mới tiếp tục
- [ ] Không còn file `.env`, `*.pem`, `*accessKeys*.csv` hay cấu hình chứa thông tin nhạy cảm trong repo (`git ls-files | grep -iE "\.env|\.pem|credentials|accessKeys"`)
- [ ] Dữ liệu trong `seed/` hoàn toàn là dữ liệu giả
- [ ] Vai trò AWS của GitHub Actions (OIDC) vẫn chỉ tin cậy đúng repo này và nhánh `main` (xem `docs/setup/github-oidc.md`)
- [ ] Ruleset `protect-main` vẫn **Active**, Bypass list trống, vẫn yêu cầu 1 approval
- [ ] Secret scanning và Push protection vẫn bật (Settings → Code security)
- [ ] Workflow không dùng `pull_request_target` và không in khóa, token ra log
- [ ] Rà README và tài liệu: bỏ ghi chú nội bộ, thông tin cá nhân; điền tên và vai trò thành viên
- [ ] Gửi link repo cho giảng viên và ghi vào bài nộp
