# Quy tắc nghiệp vụ – SoQuyDongHo v1

## 1. Trạng thái giao dịch
- `DRAFT`: bản nháp, chưa vào sổ.
- `PENDING`: đã gửi chờ duyệt/xác nhận; không ảnh hưởng số dư.
- `CONFIRMED`: đã xác nhận; ảnh hưởng số dư.
- `REJECTED`: bị từ chối; không ảnh hưởng số dư.
- `REVERSED`: giao dịch gốc đã được đảo; vẫn giữ lịch sử.

Chỉ cho phép chuyển trạng thái theo luồng hợp lệ. Không cho client tự đặt trạng thái `CONFIRMED`.

## 2. Quy tắc thu
1. Số tiền phải lớn hơn 0.
2. Chọn quỹ và ví nhận đang hoạt động.
3. Có thể gắn người nộp, campaign và chi họ.
4. Người tạo hoặc thủ quỹ có quyền xác nhận theo cấu hình.
5. Sau xác nhận, số dư ví tăng đúng một lần.

## 3. Quy tắc chi
1. Chi có thể phải duyệt theo cấu hình dòng họ.
2. Người tạo không tự duyệt khi chế độ hai người được bật.
3. Chờ duyệt không trừ số dư.
4. Khi chi thực tế được xác nhận, số dư giảm.
5. Có người nhận, nội dung và chứng từ; trường bắt buộc có thể cấu hình theo ngưỡng tiền.
6. Chi vượt hạn mức cần thêm cấp duyệt.

## 4. Sửa sai và đảo giao dịch
- Giao dịch đã xác nhận không được chỉnh sửa hoặc xóa.
- Người có quyền tạo yêu cầu đảo, nêu lý do.
- Người có quyền khác duyệt yêu cầu đảo nếu chính sách yêu cầu.
- Hệ thống tạo bút toán đối ứng, liên kết với giao dịch gốc.
- Nếu cần ghi đúng, tạo giao dịch mới có tham chiếu giao dịch bị đảo.
- Báo cáo lịch sử phải hiển thị cả giao dịch gốc và bút toán đảo.

## 5. Chuyển nội bộ
- Chuyển giữa hai ví/quỹ không phải khoản thu hoặc chi từ bên ngoài.
- Khi xác nhận, giảm ví nguồn và tăng ví đích cùng một giao dịch nguyên tử.
- Nếu hai ví khác quỹ, báo cáo từng quỹ phản ánh dòng chuyển vào/ra, nhưng báo cáo thu–chi toàn dòng họ loại trừ khoản này.
- Không cho chuyển một ví sang chính nó.

## 6. Đóng góp và cam kết
- Cam kết là nghĩa vụ theo dõi, chưa phải tiền thực thu.
- Chỉ khoản đã nhận và xác nhận mới tính vào thu.
- Đã đóng = tổng khoản thu xác nhận liên kết pledge.
- Còn thiếu = max(0, pledged_amount - paid_amount).
- Đóng vượt được ghi nhận là vượt, không tự động tạo khoản chi/hoàn tiền.

## 7. Số dư và kỳ kế toán
- Số dư đầu kỳ cần có người xác nhận và bằng chứng.
- Số dư cuối kỳ = số dư đầu kỳ + phát sinh tăng - phát sinh giảm.
- Kết chuyển kỳ không tạo thu/chi giả.
- Kỳ đã khóa không nhận giao dịch ngày thuộc kỳ đó, trừ quy trình mở lại có lý do và audit.
- Số dư hiển thị phải truy ngược được tới giao dịch nguồn.

## 8. Phân quyền và công khai
- Thành viên chỉ xem dữ liệu thuộc dòng họ mà họ đang là thành viên.
- Dòng họ chọn công khai sổ giao dịch cho tất cả thành viên; không có nghĩa là công khai với Internet.
- Không hiển thị số tài khoản đầy đủ, số điện thoại, địa chỉ cá nhân hoặc dữ liệu nhạy cảm.
- Phân quyền theo vai trò và phạm vi chi họ; quyền xem, tạo, duyệt, xác nhận, xuất báo cáo tách biệt.
- Platform support chỉ truy cập theo yêu cầu hỗ trợ được phê duyệt, giới hạn thời gian và ghi audit.

## 9. Chống lỗi kỹ thuật
- Mỗi thao tác ghi sổ gửi idempotency key duy nhất.
- Ghi transaction, ledger effects và audit trong một database transaction.
- Retry không được ghi trùng.
- Nếu mất mạng, giao diện báo rõ trạng thái; không tự thông báo thành công trước khi server xác nhận.
- Không cho sửa số dư bằng thao tác trực tiếp; mọi điều chỉnh phải là giao dịch có dấu vết.
