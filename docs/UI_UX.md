# UI/UX – SoQuyDongHo v1

## 1. Nguyên tắc thiết kế
- Mobile-first; thao tác chính dùng được bằng một tay.
- Ngôn ngữ gần gũi: Thu tiền, Chi tiền, Sổ quỹ, Quỹ, Chi họ, Thành viên.
- Màu xanh biểu thị thu/tăng; đỏ biểu thị chi/giảm; vàng kim chỉ dùng làm điểm nhấn.
- Không dùng màu sắc làm tín hiệu duy nhất; luôn có nhãn và biểu tượng.
- Ưu tiên chữ rõ, số tiền lớn, nút bấm cao tối thiểu khoảng 44 px.
- Không đưa thông tin tài chính lên màn hình khóa hoặc thông báo đẩy chi tiết.

## 2. Điều hướng chính trên điện thoại
Thanh điều hướng dưới:
1. Tổng quan
2. Sổ quỹ
3. Thành viên
4. Báo cáo
5. Khác

Nút hành động nổi hoặc nút rõ ràng trên Tổng quan: `+ Thu tiền`, `− Chi tiền`.

## 3. Màn hình
### 3.1 Đăng nhập
- Số điện thoại/email.
- Gửi OTP, nhập OTP.
- Điều khoản sử dụng và chính sách riêng tư.
- Không yêu cầu người dùng cung cấp thông tin cá nhân không cần thiết.

### 3.2 Tạo hoặc tham gia dòng họ
- Tạo dòng họ: tên dòng họ, tên hiển thị, mô tả tùy chọn.
- Tham gia bằng liên kết/mã mời.
- Nếu tài khoản tham gia nhiều dòng họ, có màn hình chuyển dòng họ rõ ràng.

### 3.3 Tổng quan
- Tên dòng họ và dòng họ đang chọn.
- Số dư hiện tại.
- Tổng thu, tổng chi trong kỳ đang chọn.
- Thẻ số dư theo từng quỹ.
- Giao dịch gần đây.
- Nút Thu tiền / Chi tiền.
- Thông báo giao dịch chờ duyệt.

### 3.4 Ghi nhận thu
Trường: quỹ, ví nhận, số tiền, người nộp (tìm hoặc thêm), danh mục, ngày nhận, phương thức, nội dung, campaign (nếu có), ảnh chứng từ.
Nút: Lưu nháp / Gửi xác nhận / Xác nhận (tùy quyền).
Hiển thị xem trước trước khi gửi.

### 3.5 Ghi nhận chi
Trường: quỹ, ví chi, số tiền, danh mục, người nhận, người đề nghị, ngày chi, nội dung, chứng từ.
Nếu cần duyệt: nút `Gửi duyệt`; hiển thị người duyệt và trạng thái.
Không cho người dùng nhầm lẫn giữa đề nghị chi và khoản đã chi.

### 3.6 Sổ quỹ
- Danh sách dạng dòng, ngày, nội dung, người nộp/nhận, thu, chi, trạng thái.
- Bộ lọc: thời gian, quỹ, ví, chi họ, danh mục, loại giao dịch, trạng thái.
- Tìm kiếm nội dung và mã giao dịch.
- Chạm giao dịch để xem chi tiết, chứng từ, người tạo/duyệt/xác nhận và lịch sử điều chỉnh.

### 3.7 Thành viên
- Danh sách thành viên, vai trò, chi họ.
- Mời thành viên.
- Quản lý chi họ/hộ gia đình.
- Hồ sơ người đóng góp không có tài khoản được phân biệt rõ với thành viên đăng nhập.

### 3.8 Quỹ và ví
- Tạo/sửa tên quỹ khi chưa có ràng buộc giao dịch.
- Xem số dư, ví liên quan.
- Chuyển nội bộ có bước xác nhận nguồn, đích, số tiền và cảnh báo không phải thu/chi ngoại sinh.

### 3.9 Báo cáo
- Thu, chi, số dư theo tháng/quý/năm.
- Theo quỹ, danh mục, chi họ.
- Đối chiếu số dư từng ví.
- Xuất Excel/PDF với bộ lọc và thời điểm xuất.

### 3.10 Duyệt và nhật ký
- Hàng chờ duyệt, thông tin người đề nghị, số tiền, chứng từ.
- Nút duyệt/từ chối kèm lý do.
- Nhật ký kiểm toán chỉ đọc.

### 3.11 Bàn giao thủ quỹ
- Chọn ngày bàn giao.
- Số dư hệ thống theo từng ví.
- Số tiền thực đếm/đối chiếu.
- Chênh lệch và lý do.
- Danh sách chứng từ, giao dịch chờ xử lý.
- Hai bên xác nhận và xuất biên bản.

## 4. Thành phần giao diện dùng chung
- Bộ chọn dòng họ.
- Bộ chọn khoảng thời gian.
- Bộ định dạng tiền VND.
- Trạng thái giao dịch có nhãn chữ.
- Hộp thoại xác nhận cho hành động tài chính không thể đảo ngược.
- Trạng thái tải, lỗi mạng, gửi thành công, gửi lại an toàn.

## 5. Accessibility
- Tương phản chữ/nền đủ đọc.
- Có nhãn cho trường nhập.
- Hỗ trợ bàn phím và trình đọc màn hình.
- Không chỉ dùng màu để phân biệt thu và chi.
