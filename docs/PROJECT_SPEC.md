# SMARTKYC — Đặc tả kỹ thuật và kiến trúc Web Admin

## 1. Mục tiêu và Phạm vi P0 (24 Màn / Biến thể)
Dự án bao phủ toàn bộ 24 màn hình và biến thể trạng thái P0 được mô tả trong tài liệu thiết kế:
1. `A01_login`: Đăng nhập quản trị (/login)
2. `A02_enroll`: Đăng ký TOTP với QR nội bộ (/mfa/enroll)
3. `A03_otp`: Xác minh TOTP (/mfa/verify)
4. `A04_dashboard`: Tổng quan chỉ số vận hành (/dashboard)
5. `A05_list`: Hàng đợi hồ sơ (/kyc)
6. `A06_empty`: Hàng đợi rỗng khi không có kết quả (/kyc empty)
7. `A07_detail`: Chi tiết hồ sơ tổng quan (/kyc/:id)
8. `A08_media`: Bằng chứng ảnh/video riêng tư (/kyc/:id?tab=media)
9. `A09_ocr`: Đối chiếu 3 nguồn: Khai báo, OCR Raw, OCR Normalized (/kyc/:id?tab=ocr)
10. `A10_policy`: Phép đo AI, Cosine Similarity [-1,1], Hard gates (/kyc/:id?tab=ai)
11. `A11_timeline`: Dòng thời gian lịch sử trạng thái (/kyc/:id?tab=timeline)
12. `A12_decision`: Hộp thoại ra quyết định duyệt/từ chối/nộp lại
13. `A13_conflict`: Xử lý xung đột phiên bản 409 Conflict
14. `A14_retry`: Chạy lại lỗi xử lý kỹ thuật (F33 Technical Retry)
15. `A15_users`: Danh sách quản lý tài khoản (/users)
16. `A16_lock`: Hộp thoại xác nhận khóa/mở khóa tài khoản
17. `A17_audit`: Bảng nhật ký kiểm toán hệ thống chỉ đọc (/audit)
18. `A18_expired`: Màn hình thông báo phiên hết hạn (/session-expired)
19. `A19_responsive`: Bố cục tablet và mobile responsive
20. `A20_network_error`: Xử lý mất kết nối và lỗi mạng trực tiếp
21. `A21_user_detail`: Chi tiết thông tin và sửa trường allowlist (/users/:id)
22. `A22_status_catalog`: Quản trị danh mục nhãn trạng thái (/catalog/status-labels)
23. `A25_jobs`: Thông tin Run hiện hành và điều kiện sẵn sàng (/kyc/:id?tab=run)
24. `A28_privacy`: Theo dõi tiến độ xóa dữ liệu người dùng (/privacy)

## 2. API Contract (27 Endpoint P0)
Tất cả endpoint có tiền tố `/api/v1`:
- Auth: `GET /admin/auth/csrf`, `POST /admin/auth/login`, `POST /admin/auth/mfa/setup`, `POST /admin/auth/mfa/enable`, `POST /admin/auth/mfa/verify`, `GET /admin/auth/me`, `POST /admin/auth/logout`.
- KYC Queue & Detail: `GET /admin/kyc`, `GET /admin/kyc/{id}`, `GET /admin/kyc/{id}/media/{mediaId}`.
- Review: `POST /admin/kyc/{id}/decision`, `POST /admin/kyc/{id}/retry`.
- Users: `GET /admin/users`, `GET /admin/users/{id}`, `PATCH /admin/users/{id}`, `POST /admin/users/{id}/lock`, `POST /admin/users/{id}/revoke-sessions`, `POST /admin/users/{id}/deletion-requests`.
- Dashboard: `GET /admin/dashboard`.
- Audit: `GET /admin/audit-logs`.
- Privacy: `GET /admin/privacy/deletion-requests`, `GET /admin/privacy/deletion-requests/{id}`.
- Catalog: `GET /admin/catalogs/status-labels`, `POST /admin/catalogs/status-labels`, `PATCH /admin/catalogs/status-labels/{id}`, `DELETE /admin/catalogs/status-labels/{id}`.
- Email Retry: `POST /admin/email-deliveries/{id}/retry`.

