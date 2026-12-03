# SMARTKYC — Các điểm cần chốt và quyết định còn mở (Open Questions & CR-UI)

Bảng ghi nhận các điểm kỹ thuật cần trao đổi thêm với nhóm Backend (Vũ) và AI (Nhi) theo mục 12 của tài liệu bàn giao:

| Mã | Nội dung | Hiện trạng | Hướng xử lý tại Flutter Web Admin |
| :--- | :--- | :--- | :--- |
| **CR-UI01** | Projection danh sách Media trong ApplicationDetail | Schema `AdminEvidence` chưa liệt kê rõ danh sách media ID | Đã cấu hình fallback lấy ID `front`, `back`, `video` theo chuẩn hợp đồng |
| **CR-UI02** | DTO PagedResult.items và User detail | `PagedResult.items` là Object động | Đã xây dựng typed DTO mapping an toàn, không sinh dữ liệu giả khi rỗng |
| **CR-UI03** | Timeline và Run lịch sử | Schema timeline hiện chưa có actor chi tiết | Đã giữ đúng cấu trúc dữ liệu thực từ server, hiển thị múi giờ UTC rõ ràng |
| **CR-UI04** | Nguồn DocumentProfile | Chưa có API client-config public | Giữ threshold và policy do .NET API kiểm tra, không hardcode số bí mật ở client |
| **CR-UI05** | Header CSRF động vs X-CSRF-TOKEN | `CsrfReceipt.headerName` trả về linh hoạt | `AdminHttp` tự động lấy tên header từ server trả về (`_csrf.name`) |
| **CR-UI06** | Concurrency trong Danh mục Catalog | Version trong `CatalogWrite` | Bắt buộc truyền `expectedVersion` để bảo vệ chống ghi đè đồng thời |
| **Q07/Q08** | Quyền hạn Dashboard | Phân định giữa ADMIN và REVIEWER | Mặc định cấp cho vai trò ADMIN; REVIEWER theo dõi qua Hàng đợi hồ sơ |
| **Q09** | Tiến trình Privacy/Purge | Thời hạn lưu trữ backup | Hiển thị tách biệt thời điểm Live purge và Backup expiry, không cho client tự đánh dấu completed |

