# SmartKYC — Flutter Web Admin Console

Phân hệ quản trị web (Web Admin) dành cho hệ thống định danh điện tử **SmartKYC**. Dự án được xây dựng theo kiến trúc đa tầng (Layered Feature-First Architecture), sử dụng Flutter Web, Riverpod 2.x/3.x, GoRouter, và bộ thư viện Dio với cơ chế xác thực Same-Origin Cookie + CSRF động.

---

## 1. Cấu trúc thư mục

```
d:\SMARTKYC\
├── apps/
│   └── admin_web/                  # Ứng dụng Flutter Web Admin
│       ├── lib/
│       │   ├── app/                # Bootstrap, Routing, Session State
│       │   ├── core/               # Theme tokens, Problem mapping, UI components
│       │   └── features/           # Các feature module theo domain
│       │       ├── auth/           # Login, TOTP Enrollment, Verification, Expired
│       │       ├── shell/          # AdminShell responsive, NavigationRail/Drawer
│       │       ├── kyc_queue/      # Danh sách hàng đợi & Server Pagination
│       │       ├── kyc_detail/     # Chi tiết bằng chứng, Media, OCR, Policy, Timeline
│       │       ├── review/         # Decision Controller, Conflict (409), Retry (F33)
│       │       ├── users/          # Quản lý tài khoản, Khóa/Mở khóa, Thu hồi phiên
│       │       ├── dashboard/      # Thống kê cohort vận hành (không giả lập AI accuracy)
│       │       ├── audit/          # Nhật ký thao tác hệ thống chỉ đọc
│       │       ├── catalog/        # Quản lý danh mục nhãn hiển thị trạng thái
│       │       └── privacy/        # Theo dõi tiến trình xóa dữ liệu (GDPR/Privacy)
│       └── test/                   # Ca kiểm thử unit và widget
│
├── packages/
│   └── api_client/                 # Shared API client và DTOs
│       ├── lib/
│       │   ├── dto/                # Định nghĩa schemas, receipts, problem details
│       │   └── transport/          # AdminHttp (Web-only) & AdminApi (27 endpoints P0)
│       └── test/                   # Ca kiểm thử DTO & serialization
│
└── docs/                           # Tài liệu kỹ thuật, đặc tả và checklist bàn giao
```

---

## 2. Tiêu chuẩn thiết kế & Design Tokens

Bảng màu **Navy / Blue Gray** được áp dụng đồng bộ theo đặc tả giao diện:
- **Primary / onPrimary**: `#2F5E7E` / `#FFFFFF` (Navy sang trọng, sidebar, nút hành động chính)
- **Secondary / onSecondary**: `#4A7CA8` / `#000000` (Màu nhấn phụ)
- **Background / Surface**: `#F5F8FB` / `#FFFFFF` (Nền xám xanh dịu mắt, card trắng)
- **PrimaryContainer / onPrimaryContainer**: `#E6EEF5` / `#2F5E7E` (Vùng chọn, nhãn trung tính)
- **Outline**: `#CBD8E3` (Viền card và form input)
- **Warning / Error**: `#FFF4DF` / `#A52B32` (Cảnh báo và lỗi ngữ cảnh)
- **Responsive Layout**:
  - `< 900px`: Drawer điều hướng ẩn, card layout co giãn.
  - `900px - 1199px`: NavigationRail thu gọn.
  - `≥ 1200px`: NavigationRail mở rộng (Extended Sidebar 260px).
- **Quy chuẩn tương tác**: Vùng bấm tối thiểu 48x48 logical px, bo góc 12px.

---

## 3. Ma trận quyền và vai trò (Role Matrix)

| Phân hệ / Màn hình | REVIEWER (Đã xác minh MFA) | ADMIN (Đã xác minh MFA) |
| :--- | :---: | :---: |
| Hàng đợi hồ sơ (`/kyc`) | ✅ Cho phép | ❌ Bị chặn (trừ khi có thêm vai trò REVIEWER) |
| Chi tiết bằng chứng & OCR (`/kyc/:id`) | ✅ Cho phép | ❌ Bị chặn |
| Ra quyết định duyệt/từ chối/nộp lại | ✅ Cho phép | ❌ Bị chặn |
| Tổng quan vận hành (`/dashboard`) | ❌ Bị chặn | ✅ Cho phép |
| Quản lý tài khoản (`/users`) | ❌ Bị chặn | ✅ Cho phép |
| Khóa/Mở khóa & Thu hồi phiên | ❌ Bị chặn | ✅ Cho phép |
| Nhật ký truy cập (`/audit`) | ❌ Bị chặn | ✅ Cho phép |
| Danh mục trạng thái (`/catalog/status-labels`) | ❌ Bị chặn | ✅ Cho phép |
| Quyền riêng tư (`/privacy`) | ❌ Bị chặn | ✅ Cho phép |

---

## 4. Các điểm bất biến bảo mật (Invariants)

1. **Không lưu token nhạy cảm trong `localStorage`**: Web Admin hoàn toàn vận hành bằng Same-Origin HttpOnly Cookie do trình duyệt bảo vệ và token CSRF trong bộ nhớ RAM.
2. **Không tự động Replay Mutation**: Các mã lỗi 401, 403, 409 hoặc Timeout trên POST/PATCH/DELETE không bao giờ tự động gửi lại lệnh mà bắt buộc Reviewer phải tải lại dữ liệu mới và xác nhận thủ công.
3. **Bằng chứng riêng tư (Private Media)**: Không sinh link S3 công khai hay bearer token trên URL query string. Mọi tệp ảnh/video được stream trực tiếp qua API nội bộ có xác thực cookie.
4. **Trung thực về phép đo AI**: Cosine similarity thuộc khoảng `[-1, 1]` không quy đổi thành phần trăm xác suất chính chủ. Điểm đo bị thiếu hoặc null luôn hiển thị `"Chưa đo"`, không thay thế bằng 0. Tự động duyệt (Auto-approve) luôn tắt ở giao diện.

