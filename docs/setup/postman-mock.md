# Chạy mock API bằng Postman

Dùng để làm giao diện (TV4) hoặc thử luồng gọi API trước khi backend xong. Mock trả **đúng các example trong `docs/openapi.yaml`**, toàn bộ là dữ liệu giả, khớp với bộ seed (`seed/README.md`).

Tra cứu theo tài liệu Postman v12 và đã chạy thử trên Postman desktop ngày 24/12/2026. Giao diện Postman đổi thường xuyên: nếu không thấy đúng nút như mô tả, chụp màn hình gửi nhóm trưởng, đừng đoán.

## 0. Trước khi bắt đầu

- **Mỗi người dùng tài khoản Postman riêng.** Từ tháng 3/2026, gói Free chỉ cho 1 người dùng và không tạo được team. Vì vậy không chia sẻ chung một workspace: mỗi người tự import file spec từ repo. Spec trong repo là bản chính.
- Lấy `docs/openapi.yaml` mới nhất từ nhánh `main` (`git pull`). Nếu PR thêm example chưa được merge, lấy file trên nhánh `docs/openapi-examples`.
- Dùng Postman desktop hoặc bản web đều được, cần đăng nhập.

## 1. Import spec thành collection

1. Sidebar: bấm biểu tượng **Options** (dấu ba chấm) → **Import**.
2. Chọn **files** → chọn `docs/openapi.yaml`.
3. Chọn **Postman Collection** (không chọn loại có chữ "Specification").
4. Bấm **View Import Settings** → **Folder organization**: đổi `Paths` thành **`Tags`**, để các request được gom theo nhóm Identity, Risk, Transfer, Report, Appeal, Admin. Các mục khác giữ mặc định.
5. Bấm **Import** → ở thông báo dưới chân màn hình, bấm **Go to Collection**.

Kiểm tra: ở thanh bên trái, mở **COLLECTIONS → Risk Scoring API → Identity**. Bấm mũi tên cạnh request **Thông tin người dùng đang đăng nhập (UC06)**, rồi chọn example **Thông tin người dùng**. Body phải có `"user_id": "demo-user-01"`. Nếu thấy `<string>`, báo nhóm trưởng. Nếu cây thư mục chỉ hiện một phần, thu gọn collection rồi mở lại.

## 2. Tạo mock server

1. Sidebar: bấm dấu **+** ở trên cùng (cạnh ô lọc) → **Mock Server** → **Classic Mock Server**.
   - Không chọn **Mock (BETA)**, và không dùng nút **Create** trong mục **MOCKS**. Hai chỗ đó tạo mock dạng code, chạy ở `localhost` và sinh file JavaScript, không phải loại trả example của collection.
2. Form **Create classic mock**:
   - **Select a collection to mock:** **An existing collection**
   - **Mock server name:** `risk-scoring-mock-<tên-bạn>`
   - **Collection:** **Risk Scoring API**
   - **Environment:** No Environment; **Simulate a fixed network delay:** No delay
   - **Save the mock server URL as a new environment variable:** không tích
   - **Make mock server private:** **không tích** (lý do ở mục 5)
3. Bấm **Create Mock Server**. Trang của mock hiện dòng **Public** và URL dạng `https://<mã>.mock.pstmn.io`. Bấm biểu tượng copy cạnh URL.
4. Quay lại tab **Collections** → bấm vào tên **Risk Scoring API** → tab **Variables** → dòng `baseUrl`: dán URL mock vào cột **Value** → `Ctrl+S`.

## 3. Gọi thử

| Request | Kết quả mong đợi |
|---|---|
| `GET /v1/me` | `demo-user-01`, `role: USER` |
| `GET /v1/accounts/me` | ACC-0001, VCB, số dư 50.000.000 |
| `POST /v1/risk-check` | `RED`, `score: 60`, tên che `DEMO V*** E` |
| `POST /v1/transfers` | 200 `COMPLETED` (mặc định) |
| `POST /v1/transfers` + header `x-mock-response-code: 202` | 202 `ON_HOLD`, có `hold_expires_at` |

Bấm vào **request** (không phải example bên dưới nó) rồi bấm **Send**. Header thử nghiệm như `x-mock-response-code` thì thêm ở tab **Headers** nhưng **đừng lưu** request, nếu không request đó sẽ luôn trả mã ấy. Header `Idempotency-Key` có giá trị `stringstring` do Postman tự điền: mock không kiểm tra, nhưng khi gọi API thật phải dùng một chuỗi duy nhất cho mỗi lần chuyển (ví dụ UUID).
| `GET /v1/reports/mine` | 2 báo cáo: PENDING và APPROVED |

Header cần biết khi gọi mock:
- Không có header nào: Postman chọn example khớp nhất. Nếu có cả example 200 và 202, nó trả 200.
- `x-mock-response-code: <mã>`: bắt trả đúng mã đó, ví dụ `202`, `409`, `429`.
- `x-mock-response-name: <tên example>`: bắt trả một example theo tên. Tên example xem trong sidebar, dưới từng request.

Mock không kiểm tra token, không tính điểm, không lưu dữ liệu. Nó chỉ trả lại example. Logic thật nằm ở backend.

## 4. Chuyển sang API thật

1. Lấy URL gốc của API dev: console CloudFormation → stack `risk-scoring-dev` → tab **Outputs** → `ApiBaseUrl` (dạng `https://<id>.execute-api.ap-southeast-1.amazonaws.com/dev`).
2. Đổi biến `baseUrl` của collection sang URL đó. Đường dẫn của request (`/v1/...`) giữ nguyên.
3. Đến tuần 3 mới có Cognito. Khi đó thêm token vào tab **Authorization** của collection (Bearer Token). Tuần 2 API thật mới chỉ có `GET /hello`.
4. Frontend (TV4): đặt URL gốc trong biến môi trường của Vite, ví dụ `VITE_API_BASE_URL`, ở file `frontend/.env.local`. `.gitignore` đã chặn `.env.*`. Đổi mock sang API thật chỉ là đổi biến này, không sửa code.

## 5. Bảo mật (repo là PUBLIC)

- **Không đưa Postman API key vào bất cứ đâu trong repo**: code, `.env` được commit, file collection xuất ra, ảnh chụp màn hình. Key này mở được toàn bộ tài khoản Postman của bạn.
- **Vì sao dùng mock công khai:** mock riêng (private) bắt gửi Postman API key trong header `x-api-key`. Frontend chạy trên trình duyệt sẽ làm lộ key đó. Hơn nữa, API của nhóm cũng dùng chính header `x-api-key` cho key đối tác, nên hai thứ sẽ đụng nhau. Mock chỉ chứa dữ liệu giả, nên để công khai là chấp nhận được. Đổi lại, ai có URL mock cũng gọi được: đừng dán URL mock vào issue hay chat công khai.
- **Không commit file collection hay environment xuất từ Postman.** Cần collection thì import lại từ `openapi.yaml`.
- **Token Cognito và API key đối tác thật** (từ tuần 3) chỉ lưu trên máy mình, trong biến của Postman, không chia sẻ. Không đặt token thật vào example hay collection gửi người khác.
- Không thêm dữ liệu thật (số tài khoản, tên, email người thật) vào example. Theo quy ước trong `seed/README.md`.

## 6. Khi spec thay đổi

Mock không tự cập nhật. Khi `openapi.yaml` đổi: xóa collection cũ, import lại (bước 1), rồi sửa mock trỏ vào collection mới (**Edit Configuration** của mock), hoặc tạo mock mới.

## Nguồn

- Import spec: https://learning.postman.com/docs/design-apis/specifications/import-a-specification
- Tạo mock từ collection: https://learning.postman.com/docs/design-apis/mock-apis/mock-servers/from-a-collection
- Cách mock chọn example: https://learning.postman.com/docs/design-apis/mock-apis/matching-algorithm
- Gói Postman 2026: https://learning.postman.com/docs/billing/about-plans
- Tùy chọn import OpenAPI (mặc định `Schema`): https://github.com/postmanlabs/openapi-to-postman/blob/develop/OPTIONS.md
