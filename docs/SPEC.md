# Đặc tả sản phẩm – SoQuyDongHo v1

## 1. Mục tiêu
Cung cấp công cụ miễn phí, dễ dùng để ban quản trị dòng họ ghi chép, kiểm soát và công khai minh bạch các khoản thu–chi. Giảm phụ thuộc vào sổ giấy và bảng tính rời rạc; hỗ trợ bàn giao thủ quỹ rõ ràng.

## 2. Mô hình vận hành
- Nền tảng là hệ thống nhiều tổ chức (multi-tenant).
- Mỗi dòng họ (`clan`) là một không gian dữ liệu độc lập.
- Dòng họ tự đăng ký, tạo hồ sơ và chỉ định người quản trị đầu tiên.
- Thành viên có thể tham gia nhiều dòng họ bằng các membership độc lập.
- Quản trị nền tảng chỉ xử lý vận hành kỹ thuật, hỗ trợ và an toàn hệ thống; không mặc định xem nội dung tài chính của từng dòng họ.
- Không có trang sổ quỹ công khai cho người không phải thành viên.

## 3. Đối tượng và vai trò
| Vai trò | Quyền chính |
|---|---|
| Platform Admin | Quản lý nền tảng, trạng thái tenant, hỗ trợ kỹ thuật; truy cập nghiệp vụ chỉ theo quy trình hỗ trợ được ghi log |
| Clan Admin | Cấu hình dòng họ, mời người, phân quyền, quản lý danh mục/quỹ |
| Clan Head | Xem báo cáo, duyệt khoản chi theo hạn mức, xem toàn bộ sổ |
| Treasurer | Tạo thu/chi, quản lý ví, đính kèm chứng từ, lập báo cáo |
| Branch Head | Xem dữ liệu được cấp, xác nhận đóng góp/đề nghị chi thuộc chi họ |
| Member | Xem sổ và báo cáo nội bộ; gửi xác nhận/đề nghị nếu được bật |

Một người có thể có nhiều vai trò trong các dòng họ khác nhau. Không gán quyền toàn hệ thống chỉ vì người dùng là quản trị ở một dòng họ.

## 4. Phạm vi chức năng v1
### 4.1 Tài khoản và dòng họ
- Đăng ký/đăng nhập bằng email hoặc số điện thoại OTP.
- Tạo dòng họ: tên, tên hiển thị, mô tả, logo tùy chọn.
- Tham gia bằng mã/link mời có hạn dùng.
- Rời dòng họ; chuyển quyền quản trị; khóa thành viên.
- Không cho xóa dòng họ đã phát sinh giao dịch nếu chưa có quy trình lưu trữ/đóng sổ.

### 4.2 Cấu trúc thành viên
- Quản lý chi họ, hộ gia đình và thành viên.
- Cho phép hồ sơ người đóng góp chưa có tài khoản đăng nhập.
- Phân biệt `person` (người được ghi nhận trong sổ) và `user` (tài khoản đăng nhập).
- Hạn chế thông tin cá nhân; không bắt buộc ngày sinh, địa chỉ, số điện thoại.

### 4.3 Quỹ và ví
- Một dòng họ có nhiều quỹ: xây dựng nhà thờ, hương khói, khuyến học, hoạt động, từ thiện, dự phòng…
- Mỗi quỹ có thể có một hoặc nhiều ví/tài khoản: tiền mặt, tài khoản ngân hàng.
- Số dư đầu kỳ được nhập khi khởi tạo và phải có biên bản/xác nhận.
- Chuyển nội bộ giữa ví hoặc quỹ được ghi nhận riêng.

### 4.4 Thu
- Ghi nhận khoản thu: đóng góp, công đức, ủng hộ, thu lãi, khoản thu khác.
- Thông tin: số tiền, ngày, quỹ, ví nhận, người nộp (nếu biết), nội dung, phương thức, chứng từ.
- Trạng thái: nháp, chờ xác nhận, đã xác nhận, đã đảo.
- Có thể ghi nhận cam kết đóng góp/campaign và theo dõi đã đóng, còn thiếu, đóng một phần, đóng vượt.

### 4.5 Chi
- Ghi nhận đề nghị chi: quỹ, ví, danh mục, số tiền, người nhận, người đề nghị, nội dung, chứng từ.
- Có thể yêu cầu duyệt trước khi chi.
- Người tạo đề nghị không tự duyệt chính đề nghị đó khi chế độ hai người kiểm soát được bật.
- Chi chờ duyệt không làm giảm số dư thực tế.
- Khi đã chi và xác nhận, giao dịch mới ảnh hưởng số dư.

### 4.6 Sổ quỹ và báo cáo
- Sổ giao dịch theo thời gian, quỹ, ví, chi họ, loại thu/chi, trạng thái.
- Báo cáo tổng thu, tổng chi, số dư đầu kỳ/cuối kỳ.
- Báo cáo theo quỹ, danh mục, chi họ, tháng/quý/năm.
- Xuất PDF và Excel; file xuất có thời điểm tạo, bộ lọc, tên dòng họ.
- Thành viên xem báo cáo theo chính sách công khai nội bộ.

### 4.7 Kiểm soát và bàn giao
- Nhật ký thao tác: ai tạo, ai duyệt, ai xác nhận, ai đảo giao dịch.
- Giao dịch đã xác nhận không được xóa hoặc sửa trực tiếp.
- Bàn giao thủ quỹ: chốt ngày, số dư theo từng ví, đối chiếu tiền mặt/ngân hàng, danh sách chứng từ và biên bản.
- Khóa kỳ kế toán; mở lại kỳ cần quyền đặc biệt và lý do.

## 5. Ngoài phạm vi v1
- Phả hệ, gia phả và sơ đồ quan hệ huyết thống.
- Quản lý ngày giỗ, lịch lễ, thông báo sự kiện.
- Mạng xã hội, chat, diễn đàn.
- AI tự phân loại chứng từ hoặc tự ghi sổ.
- Thanh toán trực tuyến, kết nối ngân hàng tự động.
- Quản lý xây dựng công trình chi tiết.
Các mục này chỉ xem xét sau khi v1 ổn định.

## 6. Yêu cầu phi chức năng
- Mobile-first, dùng tốt trên iPhone/Android và desktop.
- Giao diện tiếng Việt, định dạng tiền `1.000.000 ₫`.
- Tải trang chính mục tiêu dưới 3 giây trên mạng di động phổ thông.
- Giao dịch ghi sổ phải có tính nguyên tử; chống gửi trùng bằng idempotency key.
- Mã hóa dữ liệu khi truyền và mã hóa bản sao lưu.
- Phân quyền ở cả API và cơ sở dữ liệu; không chỉ ẩn nút trên giao diện.
- Sao lưu tự động, kiểm tra khôi phục định kỳ.
- Có chính sách lưu trữ, xuất dữ liệu và đóng tài khoản.

## 7. Mô hình miễn phí
- Không thu phí thành viên sử dụng các chức năng cốt lõi.
- Không bán dữ liệu thành viên/dòng họ.
- Không dùng dữ liệu sổ quỹ để quảng cáo.
- Chi phí máy chủ, lưu trữ chứng từ, SMS OTP và sao lưu cần có ngân sách; có thể nhận tài trợ tự nguyện minh bạch.
- Đặt hạn mức hợp lý cho dung lượng tệp và gửi OTP để kiểm soát chi phí, không làm sai lệch sổ quỹ.

## 8. Tiêu chí nghiệm thu v1
- Một người tạo được dòng họ, mời thành viên và phân quyền.
- Dòng họ A không đọc/ghi được dữ liệu dòng họ B.
- Thu/chi xác nhận cập nhật số dư chính xác.
- Giao dịch chờ duyệt không ảnh hưởng số dư.
- Chuyển nội bộ không làm thay đổi tổng tài sản.
- Có thể lọc, xem chi tiết và xuất sổ quỹ.
- Có lịch sử kiểm toán và quy trình đảo giao dịch.
- Bàn giao thủ quỹ đối chiếu được số dư từng ví.
