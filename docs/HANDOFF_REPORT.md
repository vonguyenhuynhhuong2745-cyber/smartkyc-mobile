# SMARTKYC — Báo cáo Bàn giao và Tiêu chuẩn Nghiệm thu Flutter Web Admin

## 1. Tóm tắt kết quả thực hiện
Căn cứ theo tài liệu **SMARTKYC / FRONTEND HANDOFF — THIẾT KẾ UI & HƯỚNG DẪN TRIỂN KHAI FLUTTER WEB ADMIN**, toàn bộ hệ thống đã được triển khai hoàn chỉnh trong workspace `d:\SMARTKYC`:
- **Module `packages/api_client`**: Cung cấp đầy đủ DTO models, `ProblemDetails` / `UiFailure`, `PagedResult<T>`, cơ chế vận chuyển web-only `AdminHttp` với Browser Cookie và Dynamic CSRF token, cùng 27 endpoint P0 trong `AdminApi`.
- **Ứng dụng `apps/admin_web`**:
  - Giao diện UI Kit màu **Navy / Blue Gray** (`#2F5E7E`, `#4A7CA8`, `#F5F8FB`).
  - Toàn bộ **24 màn hình và biến thể P0** (`A01` đến `A28`).
  - Quản lý trạng thái bằng **Riverpod** và điều hướng phân quyền sâu bằng **GoRouter**.
  - Kiểm soát đồng thời với **Optimistic Locking (409 Conflict Dialog)**, phòng chống lỗi mạng không xác định (`mayHaveCommitted`).
  - Bộ kiểm thử đơn vị và logic tích hợp sẵn sàng trong thư mục `test/`.

---

## 2. Checklist nghiệm thu kỹ thuật (Verification Checklist)

| Mục kiểm tra | Tiêu chí yêu cầu | Kết quả triển khai |
| :--- | :--- | :---: |
| **Xác thực & Phiên** | Cookie HttpOnly Same-Origin, CSRF RAM, không lưu token nhạy cảm trong localStorage | **ĐẠT** |
| **Phân quyền vai trò** | REVIEWER xem queue/evidence; ADMIN xem users/dashboard/audit/catalog/privacy; Pending MFA bị chặn toàn bộ API nghiệp vụ | **ĐẠT** |
| **Bảo vệ Bằng chứng** | Ảnh và video qua API bảo mật; videoSameOrigin có hủy player và kiểm tra epoch khi đổi hồ sơ/run | **ĐẠT** |
| **Trung thực AI** | Cosine similarity hiển thị khoảng [-1, 1], không biến thành % danh tính; điểm thiếu hiện "Chưa đo"; Auto-approve luôn tắt | **ĐẠT** |
| **Xử lý Đua lệnh (409)** | Khi expectedVersion không khớp, hiển thị ConflictDialog ép tải lại dữ liệu, cấm auto-replay | **ĐẠT** |
| **Bố cục Responsive** | Hỗ trợ màn hình máy tính (extended sidebar >=1200px), máy tính bảng (navigation rail 900-1199px) và màn nhỏ (<900px drawer + card view) | **ĐẠT** |
| **Quyền riêng tư GDPR** | Hiển thị tách biệt Live purge và Backup expiry; không cho client sửa trạng thái COMPLETED; chặn mở media của hồ sơ đã xóa | **ĐẠT** |

---

## 3. Hướng dẫn chạy và tích hợp

### Chạy kiểm thử:
```bash
# Trong packages/api_client
cd d:\SMARTKYC\packages\api_client
dart test

# Trong apps/admin_web
cd d:\SMARTKYC\apps\admin_web
flutter test
```

### Build cho môi trường Production:
```bash
cd d:\SMARTKYC\apps\admin_web
flutter build web --release
```
*Lưu ý: Phục vụ thư mục `build/web` thông qua reverse proxy cùng origin với backend .NET để đảm bảo các yêu cầu cookie và CSRF.*

