# Quy ước đặt tên tài nguyên AWS

`<env>` là `dev` hoặc `prod`. Tiền tố chung: `risk-scoring-<env>`.

| Tài nguyên | Mẫu | Ví dụ |
|---|---|---|
| Stack CloudFormation | `risk-scoring-<env>` | `risk-scoring-dev` |
| Lambda | `risk-scoring-<env>-<chức-năng>` | `risk-scoring-dev-risk-check` |
| API Gateway | `risk-scoring-<env>-api` | `risk-scoring-dev-api` |
| Bảng DynamoDB | `risk-scoring-<env>-<TênBảng>` | `risk-scoring-dev-Accounts` |
| Chỉ mục (GSI) | đúng tên trong thiết kế | `ByOwner` |
| Hàng đợi SQS | `risk-scoring-<env>-score-queue`, `...-score-dlq` | `risk-scoring-dev-score-dlq` |
| Bucket S3 | `risk-scoring-<env>-<web\|evidence>-<account-id>-<region>` | `risk-scoring-dev-web-111122223333-ap-southeast-1` |
| Tham số SSM | `/risk-scoring/<env>/<tên>` | `/risk-scoring/dev/hmac-key` |
| Vai trò deploy của GitHub | `risk-scoring-github-deploy-<env>` | `risk-scoring-github-deploy-dev` |
| Permissions boundary của Lambda | `risk-scoring-<env>-lambda-boundary` | `risk-scoring-dev-lambda-boundary` |
| IAM group | `risk-scoring-admins`, `risk-scoring-developers` | |
| IAM user | họ tên đầy đủ, không dấu, viết thường: `<họ>-<đệm>-<tên>` | `tran-quoc-huy` |
| Budget | `risk-scoring-monthly` | |

## Tag

Mọi tài nguyên gắn `Project=risk-scoring` và `Environment=<env>`.

## Quy tắc

- Không tạo tay tài nguyên của ứng dụng trên console; khai báo trong `template.yaml`. Ngoại lệ: tham số SSM chứa khóa HMAC, vai trò OIDC, IAM user, Budget, policy permissions boundary của Lambda (nằm ngoài stack để role deploy không sửa được; sửa bản JSON trong `docs/setup/iam/` trước rồi mới sửa trên IAM).
- Code không viết cứng tên tài nguyên; đọc từ biến môi trường do template truyền vào.
- Thư mục mã dùng gạch dưới (`src/risk_check/`), tên Lambda dùng gạch ngang (`risk-check`).
- Đổi tên bảng hay bucket sau khi tạo sẽ làm CloudFormation thay tài nguyên mới; hỏi nhóm trước.
