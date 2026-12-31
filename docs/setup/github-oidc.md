# Deploy tự động lên dev bằng GitHub Actions (OIDC)

## Với thành viên: bạn cần biết gì

- Merge PR vào `main` thì GitHub tự deploy stack `risk-scoring-dev`. **Không cần chạy `sam deploy` tay** cho dev.
- Xem kết quả ở tab **Actions**, workflow **Deploy dev**. Xanh là deploy xong và `GET /hello` còn trả 200.
- Deploy đỏ: mở log, tìm dòng lỗi đầu tiên rồi báo nhóm trưởng. Nếu lỗi là `AccessDenied`, lỗi ghi rõ thiếu quyền gì; **chỉ nhóm trưởng sửa quyền** (xem bên dưới).
- Mỗi lần chỉ một deploy chạy, các lần sau xếp hàng.
- Deploy **prod không tự động**. Tuần 2 chưa deploy prod.
- Repo Public, log ai cũng đọc được: **không `echo` hay in biến, khóa, token** trong workflow.

## Cách hoạt động (một đoạn)

GitHub cấp cho mỗi lần chạy một token ngắn hạn (OIDC). AWS chỉ đổi token đó lấy quyền khi token khớp điều kiện trong trust policy: đúng repo này, đúng nhánh `main`, đúng audience `sts.amazonaws.com`. Không có access key nào lưu trong GitHub. PR hay nhánh khác không lấy được quyền.

## Thành phần

| Thứ | Ở đâu |
|---|---|
| Workflow | `.github/workflows/deploy-dev.yml` |
| IAM role | `risk-scoring-github-deploy-dev` |
| Trust policy | `docs/setup/iam/github-deploy-dev-trust.json` |
| Permission policy | `docs/setup/iam/github-deploy-dev-policy.json` (đổi `ACCOUNT_ID` thành ID tài khoản AWS khi dùng) |
| OIDC provider | `token.actions.githubusercontent.com` (IAM → Identity providers) |
| ARN role | GitHub → Settings → Secrets and variables → Actions → **Variables** → `AWS_DEPLOY_ROLE_ARN_DEV` |

## Lưu ý về `sub` trong trust policy

Repo này dùng subject bất biến, nên `sub` có dạng `repo:<owner>@<owner-id>/<repo>@<repo-id>:ref:refs/heads/main`, **không** phải dạng `repo:owner/repo:...` thường thấy trên mạng. Kiểm tra bằng:

```bash
gh api repos/LotusTranQuocHuy/RiskScoringAPI/actions/oidc/customization/sub
```

Đổi tên repo không ảnh hưởng (ID giữ nguyên); xóa rồi tạo lại repo hoặc chuyển sang chủ khác thì ID đổi, phải sửa trust policy. Dùng `Environment` trong workflow cũng làm `sub` đổi (hiện không dùng).

## Khi workflow báo không assume được role

1. Actions → Deploy dev → **Run workflow** (nhánh `main`), tick `print_oidc_claims`: workflow in `sub` thật (không in token).
2. So `sub` với trust policy. Sai ở đâu sửa ở đó (chỉ nhóm trưởng).
3. Ghi một dòng vào `docs/incident-log.md`.

## Thêm quyền cho role (chỉ nhóm trưởng)

Role chỉ có quyền tối thiểu cho stack hiện tại. Khi template thêm loại tài nguyên mới, deploy sẽ `AccessDenied`:

1. Đọc tên action bị từ chối trong log.
2. Sửa `github-deploy-dev-policy.json` trong repo (qua PR) và cập nhật policy trên IAM (Policies → `risk-scoring-github-deploy-dev-policy` → Edit → JSON).
3. Chỉ thêm đúng action và tài nguyên `risk-scoring-dev-*` cần; ghi `docs/incident-log.md`.

## Bảo vệ repo Public (đã bật)

- Ruleset `protect-main`: bắt buộc PR, 1 approval, hủy approval khi có commit mới, chặn force push và xóa nhánh.
- Actions → General: fork PR cần duyệt tay mới chạy workflow; `GITHUB_TOKEN` mặc định chỉ đọc.
- Secret scanning và Push protection bật.
- Workflow **không bao giờ dùng `pull_request_target`**, và chỉ chạy khi push vào `main`.

## Permissions boundary cho role Lambda

Role Lambda do SAM sinh có trần quyền `risk-scoring-dev-lambda-boundary` (bản JSON trong `docs/setup/iam/`, policy tạo tay, ngoài stack). Role deploy chỉ được tạo, sửa, xóa role khi role đó gắn đúng trần này, và bị cấm gỡ trần, sửa hoặc xóa policy trần, sửa trust policy của role.

- Template phải giữ `Globals.Function.PermissionsBoundary`. Hàm khai `Role:` riêng thì không được SAM gắn trần.
- Deploy xanh không có nghĩa hàm đủ quyền: hàm dùng quyền vượt trần sẽ `AccessDenied` lúc chạy, xem CloudWatch Logs.
- Đổi trust policy của role Lambda cần admin làm tay.

### Kiểm tra bằng IAM Policy Simulator (31/12/2026)

Chạy `aws iam simulate-principal-policy` với role `risk-scoring-github-deploy-dev`, tài nguyên giả `role/risk-scoring-dev-test` (chỉ mô phỏng, không tạo gì):

| Thử | Kết quả |
|---|---|
| `CreateRole`, `PutRolePolicy` không có trần | `implicitDeny` |
| `CreateRole`, `PutRolePolicy`, `DeleteRole` có trần | `allowed` |
| `PutRolePermissionsBoundary` với trần khác (`AdministratorAccess`) | `implicitDeny` |
| `DeleteRolePermissionsBoundary`, `CreatePolicyVersion` trên policy trần, `UpdateAssumeRolePolicy` | `explicitDeny` |

## Rủi ro còn lại

Ai merge được code vào `main` vẫn có thể tạo một role mới `risk-scoring-dev-*` có gắn trần nhưng trust cho người ngoài, vì IAM không đọc nội dung trust policy. Người ngoài khi đó có quyền trong phạm vi trần, gồm đọc tham số SSM của dev. Giảm thiểu bằng review PR: xem kỹ mọi thay đổi IAM trong template.
