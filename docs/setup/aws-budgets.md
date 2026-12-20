# AWS Budgets

Làm sau [tạo tài khoản và IAM](aws-account.md), bằng IAM user nhóm admins (cần bước "Activate IAM Access").

## Tạo ngân sách

1. **Billing and Cost Management** → **Budgets and Planning** → **Budgets** → **Create budget**.
2. **Customize (advanced)** → **Cost budget** → Next.
3. Tên `risk-scoring-monthly`; Period **Monthly** (không chọn Daily: ngân sách ngày không có cảnh báo dự báo); **Recurring budget**, không đặt ngày kết thúc; **Fixed**; số tiền **20** USD.
4. **Budget scope**: giữ **All AWS services**; **Advanced options** → **Aggregate costs by: Unblended costs**.
   Tài khoản không có credit nên không cần lọc. Nếu sau này nhận credit: **Edit** → **Filter specific AWS cost dimensions** → Dimension **Charge type** → **Exclude** → tick `Credit`, `Refund`; nếu không loại trừ, credit bù vào chi phí và cảnh báo sẽ im lặng.
5. **Tags**: `Project=risk-scoring`.
6. **Add an alert threshold**, tạo 3 mức:

| Ngưỡng | Trigger | Ý nghĩa |
|---|---|---|
| 25% (5 USD) | Actual | Cảnh báo sớm |
| 100% (20 USD) | Actual | Đã chạm trần |
| 100% | Forecasted | Dự báo sẽ vượt; AWS cần khoảng 5 tuần dữ liệu mới bắt đầu dự báo |

7. Mỗi mức nhập email người nhận (tối đa 10, cách nhau bằng dấu phẩy). Next → không gắn Action → **Create budget**.

## Thêm người nhận và xác minh email

Từ 30/9/2026, email mới phải được xác minh mới nhận cảnh báo. Mở budget → **Edit** → thêm email vào cả 3 mức → **Save**; rồi ở mục **Email verification** tick các email → **Send verifications**. Mỗi người bấm link trong thư AWS gửi.

## Kiểm tra cấu hình bằng dòng lệnh

```bash
aws budgets describe-budget --account-id <số-tài-khoản> --budget-name risk-scoring-monthly \
  --profile risk-scoring --region us-east-1 --no-cli-pager
```

Budgets là dịch vụ toàn cục, đặt ở us-east-1. `"End": "2087-..."` nghĩa là không có ngày kết thúc.

## Lưu ý

- Budgets **chỉ cảnh báo, không tự tắt** tài nguyên. Mỗi mức Actual chỉ gửi **một lần mỗi tháng**, lúc vừa chạm ngưỡng.
- Số liệu cập nhật tối đa khoảng 3 lần một ngày, nên cảnh báo có thể trễ. Biểu đồ của ngân sách đầu tiên có thể trống tới 24 giờ.
- Ngân sách tính **cả tài khoản**, kể cả tài nguyên từ các bài lab trước.
- Hai ngân sách đầu tiên miễn phí.

## Khi nhận cảnh báo

1. Mở **Cost Explorer**, khoảng **Month to date**, nhóm theo **Service** để tìm dịch vụ tốn tiền.
2. Báo cả nhóm, tắt hoặc xóa thứ gây phí.
3. Tránh từ đầu: không tạo NAT Gateway, không đặt Lambda trong VPC, WAF chỉ bật gần ngày demo.
