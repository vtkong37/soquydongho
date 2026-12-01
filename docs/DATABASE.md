# Thiết kế cơ sở dữ liệu – SoQuyDongHo v1

## 1. Quy ước
- PostgreSQL; khóa chính UUID.
- Tất cả bảng nghiệp vụ có `clan_id` để cô lập tenant.
- Tiền dùng `BIGINT` theo VND; không dùng `FLOAT`, `REAL`, `DOUBLE`.
- Thời gian lưu `TIMESTAMPTZ` theo UTC; hiển thị theo múi giờ Asia/Ho_Chi_Minh.
- Dùng `created_at`, `updated_at`; giao dịch tài chính còn có `occurred_at`.
- Không xóa cứng dữ liệu tài chính đã xác nhận.
- Mọi truy vấn và khóa ngoại cần bảo đảm bản ghi liên quan thuộc cùng `clan_id`.

## 2. Bảng chính
### users
Tài khoản đăng nhập toàn nền tảng: `id`, `email`, `phone_e164`, `display_name`, `status`, `created_at`.

### clans
Dòng họ: `id`, `name`, `slug`, `description`, `logo_object_key`, `created_by`, `status`, `created_at`.

### memberships
Quan hệ user–clan: `id`, `clan_id`, `user_id`, `role`, `branch_id`, `status`, `joined_at`, `invited_by`. Unique `(clan_id,user_id)`.

### invitations
Mã mời: `id`, `clan_id`, `token_hash`, `role`, `expires_at`, `max_uses`, `used_count`, `created_by`, `revoked_at`. Chỉ lưu hash token.

### branches
Chi họ: `id`, `clan_id`, `name`, `parent_branch_id`, `status`.

### households
Hộ gia đình: `id`, `clan_id`, `branch_id`, `display_name`, `note`.

### persons
Người được ghi nhận trong sổ: `id`, `clan_id`, `household_id`, `display_name`, `note`, `is_active`. Không yêu cầu thông tin nhạy cảm.

### funds
Quỹ: `id`, `clan_id`, `name`, `description`, `status`.

### wallets
Nơi giữ tiền: `id`, `clan_id`, `fund_id`, `name`, `wallet_type` (`CASH`,`BANK`,`OTHER`), `bank_label`, `masked_account`, `status`. Không lưu mật khẩu ngân hàng, mã OTP hay thông tin đăng nhập ngân hàng.

### categories
Danh mục thu/chi: `id`, `clan_id`, `direction` (`INCOME`,`EXPENSE`), `name`, `is_system`, `status`.

### campaigns
Đợt vận động: `id`, `clan_id`, `fund_id`, `name`, `target_amount`, `starts_at`, `ends_at`, `status`.

### pledges
Cam kết đóng góp: `id`, `clan_id`, `campaign_id`, `person_id`, `pledged_amount`, `note`, `created_at`.

### transactions
Sổ cái giao dịch: `id`, `clan_id`, `fund_id`, `wallet_id`, `category_id`, `person_id`, `campaign_id`, `transaction_code`, `direction`, `amount`, `status`, `description`, `counterparty_name`, `payment_method`, `occurred_at`, `created_by`, `submitted_at`, `confirmed_by`, `confirmed_at`, `reversal_of_id`, `idempotency_key`, `created_at`.
- `direction`: `INCOME` hoặc `EXPENSE`.
- `amount` luôn dương; chiều được xác định bằng `direction`.
- `status`: `DRAFT`,`PENDING`,`CONFIRMED`,`REVERSED`,`REJECTED`.
- `reversal_of_id` tham chiếu giao dịch bị đảo.
- Unique `(clan_id,idempotency_key)` khi key khác null.
- Giao dịch đảo phải tham chiếu giao dịch gốc; giao dịch gốc không bị xóa.

### transfers
Chuyển nội bộ: `id`, `clan_id`, `from_wallet_id`, `to_wallet_id`, `from_fund_id`, `to_fund_id`, `amount`, `status`, `description`, `created_by`, `confirmed_by`, `confirmed_at`, `idempotency_key`. Không ghi thành thu/chi ngoại sinh. Khi xác nhận phải tạo hai bút toán nội bộ liên kết hoặc được phản ánh bằng ledger entries.

### approvals
Duyệt: `id`, `clan_id`, `transaction_id`, `approver_user_id`, `decision` (`APPROVED`,`REJECTED`), `note`, `decided_at`.

### attachments
Chứng từ: `id`, `clan_id`, `transaction_id`, `object_key`, `file_name`, `mime_type`, `size_bytes`, `uploaded_by`, `created_at`. File private; chỉ truy cập qua URL ký có hạn.

### accounting_periods
Kỳ kế toán: `id`, `clan_id`, `name`, `starts_on`, `ends_on`, `status`, `closed_by`, `closed_at`, `reopened_by`, `reopened_at`, `reopen_reason`.

### opening_balances
Số dư đầu kỳ/khởi tạo: `id`, `clan_id`, `wallet_id`, `amount`, `effective_at`, `approved_by`, `evidence_attachment_id`. Không nhập số dư bằng giao dịch thu giả.

### audit_logs
Nhật ký bất biến ở tầng ứng dụng: `id`, `clan_id`, `actor_user_id`, `action`, `entity_type`, `entity_id`, `before_data`, `after_data`, `reason`, `created_at`, `request_id`, `ip_hash`. Quyền ứng dụng không được update/delete log.

## 3. Cách tính số dư
Số dư ví tại thời điểm T:
`opening_balance + confirmed_income - confirmed_expense + confirmed_internal_in - confirmed_internal_out`.
Tổng tài sản dòng họ = tổng số dư các ví. Chuyển nội bộ chỉ dịch chuyển giữa ví/quỹ, không đổi tổng tài sản.

Số dư quỹ = tổng số dư các ví thuộc quỹ. Báo cáo thu/chi hoạt động loại trừ chuyển nội bộ và giao dịch đảo; báo cáo kiểm toán vẫn hiển thị giao dịch gốc và bút toán đảo.

## 4. Ràng buộc quan trọng
- `amount > 0`.
- `fund_id`, `wallet_id`, `category_id`, `person_id` phải thuộc cùng `clan_id`.
- Không cho chuyển cùng một ví; ví đích và ví nguồn phải hoạt động.
- Không xác nhận chi nếu số dư khả dụng không đủ, trừ khi dòng họ bật chính sách cho phép âm.
- Không duyệt giao dịch do chính mình tạo nếu bật kiểm soát hai người.
- Không cho sửa `amount`, `direction`, `wallet_id` của giao dịch đã xác nhận.
- Mọi thao tác xác nhận phải chạy trong database transaction và khóa số dư liên quan để tránh chi vượt số dư đồng thời.
- Không tin `clan_id` do client gửi; lấy từ membership đã xác thực ở server.

## 5. Bảo mật tenant
- Bật PostgreSQL Row Level Security trên mọi bảng tenant.
- Thiết lập tenant context trong mỗi request từ phiên đăng nhập đã xác thực.
- Composite foreign keys gồm `(clan_id,id)` hoặc ràng buộc tương đương để ngăn liên kết chéo tenant.
- Kiểm thử API trực tiếp, không chỉ giao diện.
- Tài khoản dịch vụ không được bypass RLS trong luồng ứng dụng thông thường.
- File chứng từ dùng bucket private và kiểm tra quyền trước khi phát URL.

## 6. Lưu ý triển khai
Lược đồ SQL ban đầu trong `database/migrations/001_initial_schema.sql` là bộ khung có thể chạy để bắt đầu phát triển. Trước production cần bổ sung migration, policy RLS đầy đủ, kiểm thử concurrency, retention, backup và rà soát bảo mật độc lập.
