# AGENTS.md — Hướng dẫn và Quy tắc phối hợp trong dự án SmartKYC

## 1. Phân vai và Trách nhiệm
- **Hương (Đầu mối Flutter theo baseline)**: Đảm bảo giao diện tuân thủ UI Kit Navy/Blue Gray, giữ screen ID thống nhất và bảo toàn hợp đồng API trong `packages/api_client`.
- **Vũ (Backend / DB / Hạ tầng)**: Quản lý API .NET, bảo đảm xác thực cookie Same-Origin, kiểm tra quyền và xử lý version/run concurrency.
- **Nhi (AI / Dữ liệu)**: Giám sát ý nghĩa bằng chứng AI, độ chính xác mô hình, đảm bảo không nhầm lẫn cosine similarity với xác suất danh tính.

## 2. Quy tắc cho các trợ lý tự động và lập trình viên
1. **Không khởi tạo lại dự án**: Tuyệt đối không xóa repo, không thay đổi cấu trúc sang React/Expo, không bypass logic bảo mật bằng cờ phía client.
2. **Không commit bí mật (Secrets)**: Không commit file `.env`, mật khẩu, token thật, private key, hoặc tệp media có dữ liệu cá nhân thật (PII).
3. **Phân tách phiên giữa 2 nền tảng**:
   - Mobile: Bearer token + Secure Storage.
   - Web Admin: HttpOnly Cookie + Dynamic CSRF token trong RAM.
4. **Không tự suy đoán hoặc sửa đổi State Machine**:
   - Các trạng thái KYC hợp lệ: `DRAFT`, `QUEUED`, `PROCESSING`, `NEEDS_REVIEW`, `NEEDS_RESUBMISSION`, `APPROVED`, `REJECTED`, `ERROR`.
   - Trạng thái chưa biết phải gán `UNKNOWN` và ở chế độ an toàn, không được tự động gán `APPROVED`.

