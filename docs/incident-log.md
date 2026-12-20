# Nhật ký sự cố

Mỗi lần gặp lỗi kỹ thuật, thêm một dòng (mục 23.2 của tài liệu workshop). Đây là bằng chứng nhóm tự làm và hiểu hệ thống.

| Ngày | Người | Sự cố | Nguyên nhân | Cách xử lý | Bài học |
|---|---|---|---|---|---|
| 20/12/2026 | tran-quoc-huy | `aws login` hỏi có ghi đè profile bằng phiên `root` không | Trình duyệt mặc định đang đăng nhập bằng root | Trả lời `n`, đăng nhập lại bằng IAM user | Không để root đăng nhập sẵn trên trình duyệt mặc định |
| 20/12/2026 | tran-quoc-huy | `sam validate` báo `UnicodeDecodeError: 'charmap' codec` trên Windows | Chú thích tiếng Việt có dấu trong `samconfig.toml`; SAM CLI trên Windows đọc file này bằng bảng mã cp1252 | Đổi chú thích sang tiếng Anh không dấu | `samconfig.toml` chỉ dùng ký tự ASCII (`template.yaml` đọc bằng UTF-8 nên không bị) |
| 20/12/2026 | tran-quoc-huy | `sam validate --lint` báo E3030 `'PAY_PER_REQUEST0' is not one of ...` | Lỡ gõ thêm ký tự vào `template.yaml` dòng 84 | Sửa lại `PAY_PER_REQUEST` | Luôn chạy `sam validate --lint` trước khi deploy |
