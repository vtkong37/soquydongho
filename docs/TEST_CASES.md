# Kịch bản kiểm thử – SoQuyDongHo v1

| ID | Kịch bản | Kết quả mong đợi |
|---|---|---|
| TC-001 | Tạo dòng họ mới | Tạo tenant và người tạo thành Clan Admin |
| TC-002 | Một người tham gia hai dòng họ | Chuyển đổi dòng họ; dữ liệu không trộn |
| TC-003 | Mời thành viên bằng link hết hạn | Không thể tham gia; báo link hết hạn |
| TC-004 | Thành viên thường gọi API tạo chi | Server từ chối nếu không có quyền |
| TC-005 | Thu 100.000.000 VND và xác nhận | Số dư ví tăng đúng 100.000.000 |
| TC-006 | Chi 20.000.000 VND và xác nhận | Số dư ví giảm đúng 20.000.000 |
| TC-007 | Chi 10.000.000 ở trạng thái PENDING | Số dư không đổi |
| TC-008 | Từ chối đề nghị chi | Không ảnh hưởng số dư |
| TC-009 | Đảo giao dịch thu đã xác nhận | Có bút toán đảo; lịch sử gốc còn nguyên |
| TC-010 | Chuyển 30.000.000 giữa hai ví | Ví nguồn giảm, ví đích tăng; tổng tài sản không đổi |
| TC-011 | Chuyển nội bộ giữa hai quỹ | Báo cáo tổng dòng họ không tính thành thu/chi |
| TC-012 | Gửi lại request cùng idempotency key | Chỉ có một giao dịch |
| TC-013 | Hai khoản chi đồng thời vượt số dư | Chỉ giao dịch hợp lệ được xác nhận; không âm ngoài chính sách |
| TC-014 | Người tạo tự duyệt chi | Bị chặn khi bật kiểm soát hai người |
| TC-015 | User dòng họ A truy cập ID dòng họ B | API trả 403/404; không lộ dữ liệu |
| TC-016 | Đổi clan_id trong payload | Bị bỏ qua hoặc từ chối; tenant lấy từ phiên |
| TC-017 | Tải chứng từ của dòng họ khác | Bị từ chối; object storage private |
| TC-018 | Báo cáo năm so với sổ giao dịch | Tổng số khớp tuyệt đối |
| TC-019 | Khóa kỳ kế toán rồi ghi giao dịch ngày cũ | Bị chặn hoặc yêu cầu mở kỳ có audit |
| TC-020 | Bàn giao thủ quỹ | Có số dư theo ví, chênh lệch, chứng từ và xác nhận |
| TC-021 | Mạng mất sau khi bấm xác nhận | UI hiển thị trạng thái chưa rõ; retry an toàn |
| TC-022 | Xuất PDF/Excel | Đúng bộ lọc, đúng tổng, không lộ dữ liệu ngoài quyền |
| TC-023 | Khôi phục bản sao lưu | Dữ liệu khôi phục đối chiếu được với thời điểm backup |
| TC-024 | Thành viên rời dòng họ | Mất quyền truy cập ngay; lịch sử giao dịch vẫn giữ |

## Kiểm thử bổ sung trước production
- Kiểm thử RLS cho tất cả bảng tenant.
- Kiểm thử tải khi nhiều người cùng xác nhận giao dịch.
- Kiểm thử file độc hại, MIME giả, kích thước vượt giới hạn.
- Kiểm thử brute-force OTP, rate limit và khóa tạm thời.
- Kiểm thử log không chứa OTP, token, số tài khoản đầy đủ.
- Kiểm thử responsive trên iPhone Safari, Android Chrome và desktop.
- Kiểm thử backup/restore định kỳ và diễn tập sự cố.
