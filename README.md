# Risk Scoring API

Hệ thống chấm điểm rủi ro lừa đảo của tài khoản nhận **trước khi** người dùng chuyển tiền: trả về mức **Xanh / Vàng / Đỏ** kèm lý do dễ hiểu. Dự án gồm một app ngân hàng mô phỏng, cổng báo cáo cộng đồng (có kiểm duyệt và khiếu nại) và backend serverless trên AWS.

> Dự án học phần AWS, nhóm 5 người, thực hiện trong 12 tuần.

## Kiến trúc

![Hình 1. Kiến trúc tổng quan của hệ thống](docs/diagrams/architecture.drawio.png)

_Hình 1. Kiến trúc tổng quan. File `.drawio.png` mở được bằng draw.io để sửa._

Thành phần chính: API Gateway (Cognito authorizer, API key + Usage Plan), Lambda, DynamoDB, SQS + DLQ, S3 (presigned URL), KMS/SSM, CloudWatch. Hạ tầng khai báo bằng AWS SAM, deploy tự động bằng GitHub Actions (OIDC).

## Cấu trúc thư mục

```
.
├─ template.yaml        # khai báo hạ tầng SAM (thêm ở tuần 2)
├─ docs/
│  ├─ openapi.yaml      # API contract, bản chính; sửa file này trước khi sửa code
│  ├─ diagrams/         # sơ đồ (file .drawio.png sửa lại được bằng draw.io)
│  └─ setup/            # hướng dẫn thiết lập GitHub
├─ src/                 # mã Lambda, mỗi hàm một thư mục
├─ frontend/            # app ngân hàng mô phỏng và trang admin
├─ seed/                # dữ liệu mẫu (toàn bộ là dữ liệu giả)
├─ tests/
├─ scripts/
└─ .github/             # mẫu PR, mẫu issue, workflow
```

## Cách chạy và deploy

_Cập nhật khi pipeline "hello world" chạy được (tuần 1–2): cài AWS CLI, SAM CLI, Git, Node.js hoặc Python; `sam build`; `sam deploy`._

## Quy ước làm việc

- Không đẩy thẳng lên `main`. Mỗi việc một nhánh: `feature/<tên>-<việc>`, `fix/<việc>`, `docs/<việc>`; sau đó mở Pull Request và nhờ ít nhất 1 người xem.
- Tin nhắn commit bắt đầu bằng loại việc: `feat:`, `fix:`, `docs:`, `chore:`, `test:`. Ví dụ `feat: add risk-check lambda`.
- Pull Request nhỏ, mỗi PR một việc. Đổi API thì sửa `docs/openapi.yaml` trong cùng PR.
- Công việc quản lý bằng Issues và Projects; mỗi tuần một Milestone.

## Bảo mật

- **Không bao giờ commit** khóa AWS, API key, mật khẩu hay file `.env`. Lỡ commit thì coi như đã lộ và phải đổi khóa ngay; xóa file sau đó không xóa được lịch sử.
- Pipeline dùng OIDC, không lưu khóa dài hạn trong GitHub.
- Dữ liệu trong `seed/` chỉ là dữ liệu giả.

## Tài liệu

- Sơ đồ: kiến trúc, use case, sequence UC01/UC02/UC04, quan hệ bảng DynamoDB trong [`docs/diagrams/`](docs/diagrams/).
- API contract: [`docs/openapi.yaml`](docs/openapi.yaml) (mở bằng Swagger Editor hoặc nhập vào Postman).
- Báo cáo thiết kế: lưu ngoài repo cho đến khi hoàn thiện.

## Nhóm

| Thành viên | Vai trò |
|---|---|
| _Tên_ | _Nhóm trưởng_ |
| _Tên_ | _Backend_ |
| _Tên_ | _Backend_ |
| _Tên_ | _Frontend (app ngân hàng mô phỏng)_ |
| _Tên_ | _Frontend (cổng báo cáo, trang admin)_ |
