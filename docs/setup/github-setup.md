# Thiết lập GitHub cho nhóm trưởng

Làm một lần, theo thứ tự.

## 1. Tạo repo trống

GitHub → New repository: tên `RiskScoringAPI`, **Private**, **không** tick Add README, .gitignore hay license (bộ khung đã có sẵn các file này).

## 2. Đẩy bộ khung lên

Trong thư mục `RiskScoringAPI` (bộ khung này). Thư mục `_github/` chứa mẫu pull request và mẫu issue; đổi nó thành `.github/` (GitHub chỉ nhận tên này; công cụ tạo bộ khung không ghi trực tiếp vào thư mục `.github` được):

```bash
mkdir -p .github && cp -r _github/. .github/ && rm -r _github
git init -b main
git add .
git commit -m "chore: initial project skeleton"
git remote add origin https://github.com/<tên-bạn>/RiskScoringAPI.git
git push -u origin main
```

## 3. Mời thành viên

Settings → Collaborators → Add people, quyền **Write** cho 4 bạn.

## 4. Bảo vệ nhánh `main`

Settings → Branches → Add branch protection rule, tên nhánh `main`:

- Require a pull request before merging, 1 approval
- Do not allow force pushes
- Sau khi có pipeline: Require status checks to pass

**Lưu ý:** với repo Private, tính năng này chỉ có ở gói trả phí (Pro, Team). Nếu tài khoản của bạn là Free, thì: (a) đăng ký **GitHub Student Developer Pack** (miễn phí cho sinh viên, có GitHub Pro), hoặc (b) tạm thời cả nhóm tự giữ quy ước "không đẩy thẳng lên `main`", hoặc (c) để repo Public ngay từ đầu (Public có tính năng này miễn phí).

## 5. Nhãn, Milestone và việc nhắc chuyển Public

Cách nhanh, bằng GitHub CLI (`gh auth login` một lần):

```bash
bash scripts/setup-github.sh <tên-bạn>/RiskScoringAPI
```

Script tạo 12 Milestone (Tuần 1 đến Tuần 12), vài nhãn (`backend`, `frontend`, `docs`, `bug`) và một Issue "Chuyển repo sang Public" gắn vào Milestone **Tuần 12**, nội dung lấy từ `docs/setup/issue-chuyen-public.md`.

Nếu không dùng `gh`: tạo tay các Milestone ở tab Issues → Milestones, rồi tạo Issue với nội dung trong file trên và chọn Milestone Tuần 12.

## 6. Bật quét bí mật

Settings → Code security: bật Dependabot alerts. **Secret scanning** và **Push protection** là miễn phí cho repo Public; với repo Private có thể cần gói trả phí, nên trước khi chuyển Public hãy tự quét như mục đầu của Issue ở bước 5.
