# SoQuyDongHo

**Sổ quỹ dòng họ** – nền tảng quản lý thu, chi và công khai tài chính nội bộ cho các dòng họ Việt Nam.

## Tầm nhìn phiên bản 1
Mỗi dòng họ tự đăng ký, tự quản trị và sở hữu dữ liệu độc lập. Một người có thể tham gia nhiều dòng họ. Thành viên được xem sổ thu–chi trong phạm vi dòng họ theo phân quyền.

## Phạm vi v1
- Đăng ký/đăng nhập và tạo dòng họ.
- Mời thành viên, phân quyền, quản lý chi họ và hộ gia đình.
- Quản lý quỹ, tài khoản tiền mặt/ngân hàng.
- Ghi nhận thu, chi, chứng từ và quy trình duyệt chi.
- Sổ giao dịch, báo cáo, xuất Excel/PDF.
- Nhật ký kiểm toán, điều chỉnh bằng bút toán đảo.
- Ứng dụng web responsive/PWA cho iPhone, Android và máy tính.

## Nguyên tắc tài chính
1. Tiền lưu bằng số nguyên VND (`BIGINT`), không dùng số thực.
2. Chỉ giao dịch `CONFIRMED` mới ảnh hưởng số dư.
3. Không xóa/sửa âm thầm giao dịch đã xác nhận; sửa sai bằng bút toán đảo và giao dịch thay thế.
4. Chuyển tiền giữa quỹ/tài khoản là chuyển nội bộ, không tính là thu hoặc chi của toàn dòng họ.
5. Mọi truy vấn dữ liệu nghiệp vụ phải giới hạn theo `clan_id`.
6. Dữ liệu tài chính chỉ công khai cho thành viên được xác thực trong dòng họ, không lập chỉ mục công khai trên Internet.

## Cấu trúc
- `docs/SPEC.md`: yêu cầu sản phẩm.
- `docs/DATABASE.md`: mô hình dữ liệu.
- `docs/BUSINESS_RULES.md`: quy tắc nghiệp vụ.
- `docs/UI_UX.md`: cấu trúc màn hình và luồng thao tác.
- `docs/TEST_CASES.md`: kịch bản kiểm thử.
- `database/migrations/001_initial_schema.sql`: lược đồ PostgreSQL khởi đầu.

## Công nghệ đề xuất
- Frontend: Next.js + TypeScript.
- Backend: Next.js API hoặc NestJS (chốt một phương án trước khi triển khai).
- Database: PostgreSQL.
- Authentication: email/điện thoại + OTP; hỗ trợ liên kết tài khoản.
- File chứng từ: object storage riêng tư, URL ký có thời hạn.
- PWA: cài trên màn hình chính, responsive.
- Triển khai: Docker, CI, môi trường staging và production.

## Trạng thái
Đây là bộ tài liệu đặc tả nền tảng ban đầu, chưa phải ứng dụng đã triển khai. Cần review nghiệp vụ, bảo mật và pháp lý trước khi vận hành dữ liệu tài chính thật.
