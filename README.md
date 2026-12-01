# SoQuyDongHo

**Sổ Quỹ Dòng Họ** – ứng dụng quản lý thu chi minh bạch cho các dòng họ Việt Nam.

## MVP đã dựng
- Đăng nhập email bằng magic link/OTP qua Supabase Auth.
- Tạo dòng họ đầu tiên và chọn dòng họ đang quản lý.
- Khởi tạo quỹ chung, ví tiền mặt và danh mục thu/chi mặc định.
- Ghi nhận giao dịch thu/chi đã xác nhận.
- Xem tổng quan và sổ giao dịch.
- Responsive, có PWA manifest.

## Công nghệ
- Next.js 15 App Router + React 19 + TypeScript.
- Supabase Auth + PostgreSQL + Row Level Security.
- Tailwind CSS + lucide-react.

## Chạy local
1. Cài Node.js 20 LTS hoặc mới hơn.
2. Tạo project Supabase tại https://supabase.com.
3. Trong Supabase SQL Editor, chạy lần lượt:
   - `database/migrations/001_initial_schema.sql`
   - `database/migrations/002_mvp_rls_and_defaults.sql`
4. Bật Email provider trong Supabase Authentication; cấu hình Site URL và Redirect URL là địa chỉ local/deployment, ví dụ `http://localhost:3000/auth/callback`.
5. Sao chép `.env.example` thành `.env.local`, điền Project URL và anon/publishable key từ Supabase.
6. Cài và chạy:

```bash
npm install
npm run dev
```

Mở http://localhost:3000.

## Biến môi trường
- `NEXT_PUBLIC_SUPABASE_URL`: Supabase Project URL.
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`: Supabase anon/publishable key.

Không đưa service-role key vào biến `NEXT_PUBLIC_*`, không commit file `.env.local`.

## Các bước triển khai
- Kết nối repository với Vercel hoặc nền tảng Node.js tương thích.
- Khai báo hai biến môi trường Supabase trong phần Environment Variables.
- Cấu hình URL callback trong Supabase Auth.
- Chạy migrations trên project Supabase production sau khi kiểm tra.
- Thực hiện test phân tách tenant và kiểm thử giao dịch trước khi nhập dữ liệu thật.

## Giới hạn MVP hiện tại – cần hoàn thiện trước production
- Giao dịch MVP được xác nhận ngay khi lưu; chưa có quy trình duyệt chi.
- Chưa có chứng từ đính kèm, chuyển quỹ, bàn giao, xuất Excel/PDF.
- Chưa có RPC/trigger posting nguyên tử và kiểm tra số dư khi nhiều người ghi đồng thời.
- Chưa có đầy đủ luồng mời thành viên và quản lý vai trò.
- Dashboard hiện chỉ tổng hợp một nhóm giao dịch gần nhất; không dùng thay báo cáo sổ cái chính thức.
- RLS migration là nền tảng ban đầu, cần rà soát bảo mật, test mọi policy và bổ sung audit bất biến trước khi dùng tiền thật.

## Tài liệu
- `docs/SPEC.md`: yêu cầu sản phẩm.
- `docs/DATABASE.md`: mô hình dữ liệu.
- `docs/BUSINESS_RULES.md`: quy tắc nghiệp vụ.
- `docs/UI_UX.md`: thiết kế giao diện.
- `docs/TEST_CASES.md`: kiểm thử.
- `database/migrations/`: schema và chính sách truy cập.

**Trạng thái:** MVP scaffold trong nhánh `feature/mvp-app`; chưa cấu hình Supabase và chưa triển khai public.
