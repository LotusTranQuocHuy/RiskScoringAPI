# Dữ liệu mẫu (seed)

Tài khoản mô phỏng (kể cả tài khoản "lừa đảo" nạp sẵn), báo cáo đã duyệt và người dùng demo. **Toàn bộ là dữ liệu giả**, không dùng dữ liệu thật của ai. **Chỉ nạp vào dev, không bao giờ nạp vào prod.**

Trạng thái: **kế hoạch tuần 2**. Đã có dữ liệu trong `data/`, chưa có script nạp. Chỗ ghi **[Cần hỏi]** là thiết kế chưa rõ. Giá trị ghi **(tạm)** chỉ để chạy demo, chưa phải quy tắc đã duyệt.

## 1. Quy ước cho dữ liệu giả

| Thứ | Quy ước | Ví dụ |
|---|---|---|
| Số tài khoản | 10 chữ số, bắt đầu bằng `9999000` | `9999000101` |
| Mã ngân hàng | Mã ngắn của ngân hàng Việt Nam: `VCB`, `BIDV`, `CTG`, `TCB`, `MB`, `ACB` **(danh sách tạm)**. Số `9999000xxx` không bảo đảm chắc chắn không trùng tài khoản thật, nên tên và mô tả luôn ghi rõ là giả | `VCB` |
| Tên | Họ `DEMO`, che theo dạng `NGUYEN V*** A` | `DEMO V*** E` |
| Email | Tên miền `example.com` (dành riêng cho ví dụ, không nhận được thư) | `demo-user-01@example.com` |
| Mã UUID | Bắt đầu bằng `5eed0000-` để nhìn là biết bản ghi seed | `5eed0000-0000-4000-8000-000000000101` |
| Tiền, thời gian | Số nguyên theo đồng; ISO 8601 UTC | `2000000`, `2026-12-05T02:00:00Z` |
| Mô tả | Mở đầu bằng "Du lieu gia:" | |

Không ghi vào repo: khóa HMAC, giá trị `account_hash`, mật khẩu, email thật, ID tài khoản AWS.

## 2. File và bảng đích

| File (trong `data/`) | Bảng (`risk-scoring-dev-...`) | Khóa | Ghi chú |
|---|---|---|---|
| `users.json` | (Cognito, tuần 3) | | 3 người đăng nhập được: `demo-user-01`, `demo-user-02` (USER), `demo-admin-01` (ADMIN). Các mã `seed-owner-*`, `seed-reporter-*` chỉ là mã giả, không đăng nhập được |
| `accounts.json` | Accounts | `account_id`; GSI ByOwner `owner_user_id`, ByNumber `account_number` | Có thêm thuộc tính `bank_code` (S, không phải khóa; quyết định 24/12, cần cập nhật Bảng 19 trong báo cáo). Loader tính thêm `account_hash`, `created_at` |
| `transfers.json` | Transfers | `transfer_id` + `sk` = `META` / `DEBIT` / `CREDIT` | Mỗi lệnh ghi 3 dòng; `sender_account_id` chỉ ở dòng META (GSI BySender) |
| `reports.json` | Reports | `account_hash` + `reporter_id`; GSI Queue, ByReporter, ById | Chỉ dòng PENDING có `queue_pk = PENDING`. Dòng đã duyệt thì loader ghi thêm 1 dòng **AuditLogs** (`target = REPORT#<report_id>`) |
| (tính từ `reports.json`) | RiskProfiles | `account_hash` | `verified_report_count` = số báo cáo APPROVED (giống worker), không gõ tay |
| `appeals.json` | Appeals | `account_hash` + `sk` = `<created_at>#<appeal_id>`; GSI Queue, ById | Khiếu nại PENDING có `queue_pk` |
| `usage.json` | UsageCounters | `pk` + `sk` | `ACC#<hash>` / `HR#<yyyymmddhh>` (TTL 3 ngày) cho tín hiệu đột biến; `STAT#<yyyymmdd>` / `LEVEL` (TTL 90 ngày) cho thống kê |
| (không nạp) | Idempotency | | Chỉ sinh ra lúc chạy |

Trong file, mọi chỗ cần `account_hash` đều tham chiếu bằng `account_ref` (ví dụ `ACC-0101`), còn người dùng bằng `owner` / `reporter` (mã giả). Loader đổi sang giá trị thật lúc nạp. Thời gian tương đối (`days_ago`, `hours_ago`) cũng được loader quy ra giờ thật, vì trung bình 30 ngày và cửa sổ 24 giờ phải tính từ lúc nạp.

## 3. Kịch bản rủi ro (điểm dự kiến theo trọng số hiện tại của QĐ02)

Người gửi: `demo-user-01`, tài khoản ACC-0001. Lịch sử: 3 lệnh 500.000 đ cho ACC-0002, nên trung bình 30 ngày là 500.000 đ (ngưỡng "lớn hơn 3 lần" là 1.500.000 đ).

| # | Người nhận | Dữ liệu nạp sẵn | Cách gọi | Tín hiệu | Điểm | Mức |
|---|---|---|---|---|---|---|
| 1 | ACC-0002 VCB `9999000002` | 0 báo cáo | Chuyển 300.000, người nhận cũ | không có | 0 | Xanh |
| 2 | ACC-0003 BIDV `9999000003` | 0 báo cáo | Chuyển 200.000, lần đầu | FIRST_TIME_RECIPIENT +10 | 10 | Xanh |
| 3 | ACC-0042 TCB `9999000042` | 1 APPROVED, 1 PENDING | Đối tác gọi, không có `sender_context` | VERIFIED_REPORTS_LOW +25 | 25, `partial` | Xanh |
| 4 | ACC-0042 | như trên | Chuyển 200.000, lần đầu | +25, +10 | 35 | Vàng |
| 5 | ACC-0003 | 0 báo cáo | Chuyển 2.000.000, lần đầu, nội dung "dat coc" | AMOUNT_ABOVE_AVERAGE +15, FIRST_TIME_RECIPIENT +10, SUSPICIOUS_NOTE +10 | 35 | Vàng |
| 6 | ACC-0101 MB `9999000101` | 3 APPROVED, 1 REJECTED | Đối tác gọi, không có `sender_context` | VERIFIED_REPORTS_HIGH +50 | 50, `partial` | Vàng |
| 7 | ACC-0101 | như trên | Chuyển 500.000, lần đầu | +50, +10 | 60 (ngay ngưỡng) | Đỏ → ON_HOLD |
| 8 | ACC-0102 ACB `9999000102` | 4 APPROVED + 6 lượt kiểm tra trong 6 giờ qua | Đối tác gọi, không có `sender_context` | +50, LOOKUP_SPIKE +15 | 65, `partial` | Đỏ |

Báo cáo PENDING (ACC-0042) và REJECTED (ACC-0101) không được tính vào điểm (QĐ03, QĐ04). Kịch bản khác:

- **UC05, UC09:** `demo-user-02` là chủ ACC-0042, đã có 1 khiếu nại PENDING. Nếu admin chấp nhận, báo cáo APPROVED chuyển sang REMOVED và kịch bản 3, 4 về 0 hoặc 10 điểm.
- **UC03 (409 ALREADY_REPORTED):** `demo-user-01` đã báo cáo ACC-0042 (PENDING), báo cáo lại sẽ bị từ chối.
- **`/v1/reports/mine` của `demo-user-01`:** 1 PENDING (ACC-0042), 1 APPROVED (ACC-0101).
- **UC08:** 3 ngày thống kê mẫu trong `usage.json`.

Lưu ý khi demo:
- Mỗi lần kiểm tra lại cộng vào bộ đếm của tài khoản nhận. Kiểm tra một tài khoản quá 5 lần trong 24 giờ thì tự nó có LOOKUP_SPIKE, và điểm tăng 15.
- Chuyển xong cho ACC-0003 thì ACC-0003 không còn là người nhận lần đầu; trung bình 30 ngày cũng đổi. Muốn chạy lại thì nạp lại.
- Tài khoản dùng tối đa 20 lượt kiểm tra và 10 tài khoản nhận khác nhau mỗi ngày (QĐ06).

## 4. account_hash và khóa HMAC

**Nhóm trưởng tạm chốt (24/12), TV1 xác nhận khi code:** `account_hash` = HMAC-SHA256(khóa, chuỗi đã chuẩn hóa). Khóa ở SSM `/risk-scoring/dev/hmac-key` (SecureString).

- **Chuẩn hóa:** bỏ mọi khoảng trắng trong số tài khoản, ghép mã ngân hàng viết hoa vào trước. Dạng **(tạm)**: `<BANK_CODE>:<số tài khoản>`, ví dụ `MB:9999000101`. Ký tự ngăn cách phải giống hệt nhau ở Lambda và script.
- **Khóa:** giải mã 64 ký tự hex thành 32 byte rồi mới dùng làm khóa HMAC (chốt 24/12). Script dừng nếu giá trị không đúng 64 ký tự hex.

Kế hoạch nạp:
1. **Ai chạy:** TV5, trên máy mình, sau khi `aws login --profile risk-scoring`. Không chạy trong GitHub Actions (role deploy không được đọc khóa).
2. **Công cụ:** script Node `scripts/seed-dev.mjs` (viết sau). Script **gọi lại đúng hàm băm trong `src/shared/`** mà Lambda dùng, không viết hàm băm thứ hai, để hash khi nạp khớp hash khi tra.
3. **Đọc khóa:** `GetParameter` với `WithDecryption`, giữ trong bộ nhớ của tiến trình. Không in ra màn hình, không ghi ra file, không truyền qua tham số dòng lệnh hay biến môi trường. Nhật ký chỉ in số bản ghi đã ghi.
4. **Vì sao không lưu hash vào repo:** hash phụ thuộc khóa của từng môi trường (dev khác prod, đổi khóa thì đổi hash), và không cần công khai cặp "số tài khoản – hash".
5. **Chặn nhầm môi trường:** script chỉ nhận `--env dev`, kiểm tra tên bảng bắt đầu bằng `risk-scoring-dev-` và tên tham số là `/risk-scoring/dev/...`. Có chế độ `--dry-run` để đếm bản ghi mà không ghi.
6. **Ghi:** `PutItem` ghi đè bản ghi seed có cùng khóa; không xóa dữ liệu khác.

## 5. Cần hỏi nhóm

Đã chốt (24/12, nhóm trưởng): `account_hash` là HMAC của số tài khoản (giả định); chuẩn hóa = bỏ khoảng trắng + ghép mã ngân hàng; mã ngân hàng dùng mã thật của các ngân hàng Việt Nam; che tên dạng `V***`; trung bình 30 ngày chỉ tính lệnh COMPLETED; khóa HMAC dùng 32 byte giải mã từ hex; bảng Accounts có thêm thuộc tính `bank_code` (không đổi khóa, không sửa template). GSI `ByNumber` giữ nguyên; code Query theo `account_number` rồi lọc theo `bank_code`. Số tài khoản che trong phản hồi API (`account_number_masked`) giữ 4 số cuối, ví dụ `******0102`. Ví dụ trong `openapi.yaml` dùng `user_id` dạng `demo-user-01` cho dễ đọc; giá trị thật là UUID của Cognito. Các giá trị (tạm) bên dưới dùng cho seed cho đến khi có câu trả lời.

| # | Câu hỏi | Hỏi ai | Giá trị tạm trong seed |
|---|---|---|---|
| 1 | Ký tự ngăn cách khi ghép mã ngân hàng và số tài khoản | TV1 | `<BANK_CODE>:<số>` |
| 2 | Ghép 6 mã lý do với 6 tín hiệu (suy luận từ tên mã) | TV1 | Như bảng ở mục 3 |
| 3 | Ngưỡng LOOKUP_SPIKE (báo cáo ghi "ví dụ [5]") | TV1 | ≥ 5 lượt trong 24 giờ |
| 4 | Danh sách từ khóa SUSPICIOUS_NOTE; có so khớp sau khi bỏ dấu không | TV1 | `dat coc`, `dau tu`, `nhan thuong`, `dong phi` |
| 5 | Danh sách mã ngân hàng app chấp nhận | Nhóm | `VCB`, `BIDV`, `CTG`, `TCB`, `MB`, `ACB` |
| 6 | `reporter_id` giả (không có user Cognito) có chấp nhận ở dev không | TV3 | `seed-reporter-01` đến `04` |
| 7 | Tạo user Cognito bằng tay hay bằng script; email nhận OTP của 3 user demo (không ghi email thật vào repo) | TV5, tuần 3 | Email `example.com` |
| 8 | Ảnh bằng chứng của báo cáo seed: tải ảnh giả lên `EvidenceBucket` dev để màn hình admin xem được | TV5, bổ sung sau | Khóa ảnh dạng `rep/<report_id>/1.png`, chưa tải ảnh |
