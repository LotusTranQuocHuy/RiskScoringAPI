# Mã Lambda

Mỗi hàm Lambda một thư mục con, đặt tên theo chức năng, khớp với 5 hàm trong sơ đồ kiến trúc (Hình 1):

| Thư mục | Chức năng | Use case |
|---|---|---|
| `risk_check/` | POST /v1/risk-check | UC01 |
| `transfer/` | Chuyển tiền, xác nhận lệnh, xem lệnh, tài khoản | UC02 |
| `admin/` | Duyệt báo cáo, xử lý khiếu nại, API key, thống kê | UC04, UC07, UC08, UC09 |
| `report_appeal/` | Xin URL tải ảnh, gửi báo cáo, gửi khiếu nại, xem báo cáo/khiếu nại của mình | UC03, UC05 |
| `score_risk_worker/` | Đọc SQS và tính lại hồ sơ rủi ro | UC04, UC09 |
| `hello/` | GET /hello, chỉ để kiểm tra pipeline (tuần 2), xóa khi có API thật | |
| `shared/` | Mã dùng chung: băm HMAC, quy tắc chấm điểm, truy cập DynamoDB | |

Ngôn ngữ: **Node.js**.
