# Thiết lập GitHub cho nhóm trưởng

Làm một lần, theo thứ tự.

## 1. Tạo repo trống

GitHub → New repository: tên `RiskScoringAPI`, **Public** (nhóm đã chọn Public từ tuần 2; xem `docs/setup/github-oidc.md` về việc bảo vệ repo Public), **không** tick Add README, .gitignore hay license (bộ khung đã có sẵn các file này).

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

Settings → Rules → Rulesets → New branch ruleset, tên `protect-main`, Enforcement **Active**, target nhánh mặc định (`main`), danh sách Bypass để trống:

- Restrict deletions
- Block force pushes
- Require a pull request before merging: 1 approval, bật Dismiss stale pull request approvals
- Sau khi có pipeline: Require status checks to pass

Repo Public dùng Rulesets miễn phí.

## 5. Nhãn, Milestone và việc rà soát repo Public

Cách nhanh, bằng GitHub CLI (`gh auth login` một lần):

```bash
bash scripts/setup-github.sh <tên-bạn>/RiskScoringAPI
```

Script tạo 12 Milestone (Tuần 1 đến Tuần 12), vài nhãn (`backend`, `frontend`, `docs`, `bug`) và một Issue "Rà soát an toàn repo Public trước hạn nộp" gắn vào Milestone **Tuần 12**, nội dung lấy từ `docs/setup/issue-chuyen-public.md`.

Nếu không dùng `gh`: tạo tay các Milestone ở tab Issues → Milestones, rồi tạo Issue với nội dung trong file trên và chọn Milestone Tuần 12.

## 6. Bật quét bí mật

Settings → Code security: bật Dependabot alerts, **Secret scanning** và **Push protection** (miễn phí cho repo Public). Vì repo đã Public, nên làm ngay mục quét lịch sử commit trong Issue ở bước 5, không đợi tuần 12.
