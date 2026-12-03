# Mã Lambda

Mỗi hàm Lambda một thư mục con, đặt tên theo chức năng:

| Thư mục | Chức năng | Use case |
|---|---|---|
| `risk_check/` | POST /v1/risk-check | UC01 |
| `transfers/` | Chuyển tiền, xác nhận lệnh, xem lệnh, tài khoản | UC02 |
| `reports/` | Gửi báo cáo, xin URL tải ảnh | UC03 |
| `admin/` | Duyệt báo cáo, xử lý khiếu nại, API key, thống kê | UC04, UC07, UC08, UC09 |
| `appeals/` | Gửi khiếu nại | UC05 |
| `worker/` | Đọc SQS và tính lại hồ sơ rủi ro | UC04, UC09 |
| `shared/` | Mã dùng chung: băm HMAC, quy tắc chấm điểm, truy cập DynamoDB | |

Ngôn ngữ (Python hay Node.js): _nhóm chưa chốt, ghi vào đây khi đã chọn_.
