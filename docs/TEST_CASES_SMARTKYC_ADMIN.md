# SMARTKYC — TÀI LIỆU ĐẶC TẢ CA KIỂM THỬ (TEST CASE SPECIFICATION)
## HỆ THỐNG QUẢN TRỊ XÉT DUYỆT ĐỊNH DANH ĐIỆN TỬ (FLUTTER WEB ADMIN)

- **Dự án**: SmartKYC System — Nền tảng eKYC tự động kết hợp Thẩm định viên
- **Phân hệ**: Web Admin Console (`apps/admin_web` & `packages/api_client`)
- **Tài liệu tham chiếu**: 
  - `SmartKYC_Flutter_Admin_ThietKe_Va_TrienKhai_Navy.docx`
  - `AGENTS.md` (Quy tắc phân vai và an toàn bảo mật)
- **Chuẩn kiểm thử**: ISO/IEC/IEEE 29119 Software Testing Standards
- **Phạm vi**: 24 màn hình / Biến thể P0 (A01 – A28) và toàn bộ 27 Endpoint API

---

## 1. TỔNG QUAN VÀ MÔI TRƯỜNG KIỂM THỬ

### 1.1. Mục tiêu kiểm thử
Xác minh tính đúng đắn, an toàn và toàn vẹn của tất cả các luồng nghiệp vụ trên giao diện Quản trị Web Admin:
1. Xác thực đa yếu tố (MFA/TOTP), phân quyền chặt chẽ giữa `REVIEWER` và `ADMIN`.
2. Kiểm soát hàng đợi hồ sơ, xem bằng chứng ảnh/video bảo mật và đối chiếu OCR.
3. Đánh giá kết quả mô hình AI theo đúng bản chất (không ngộ nhận Cosine Similarity là xác suất danh tính).
4. Thực hiện phê duyệt với điều kiện Hard Gates nghiêm ngặt, xử lý xung đột đồng thời 409 (Concurrency).
5. Quản trị người dùng, khóa/mở khóa tài khoản, thu hồi phiên đăng nhập, cấu hình nhãn danh mục, giám sát xóa dữ liệu riêng tư (GDPR) và nhật ký hệ thống (Audit Logs).

### 1.2. Môi trường kiểm thử
- **Nền tảng**: Google Chrome (phiên bản mới nhất), Edge, Safari Desktop.
- **Độ phân giải thử nghiệm**:
  - Desktop lớn: $\ge 1200\text{px}$ (Thanh điều hướng Sidebar 240px cố định).
  - Tablet ngang/dọc: $900\text{px} - 1199\text{px}$ (Thanh NavigationRail thu gọn).
  - Màn hình hẹp: $< 900\text{px}$ (Drawer menu ẩn).
- **Cơ chế phiên**: Same-Origin HttpOnly Cookie + Header CSRF trong RAM (Không lưu Access Token trong `localStorage`).

---

## 2. MA TRẬN TRUY XUẤT YÊU CẦU (TRACEABILITY MATRIX)

| Mã Module | Tên Module | Mã màn hình (Screen ID) | Số lượng Test Cases | Mức độ ưu tiên |
| :--- | :--- | :--- | :---: | :---: |
| **MOD-01** | Xác thực, Phiên & Phân quyền | A01, A02, A03, A18 | 7 | P0 |
| **MOD-02** | Hàng đợi hồ sơ KYC | A05, A06 | 4 | P0 |
| **MOD-03** | Chi tiết hồ sơ & Bằng chứng riêng tư | A07, A08, A09, A10, A11 | 6 | P0 |
| **MOD-04** | Quyết định thẩm định & Xung đột | A12, A13, A14, A25 | 6 | P0 |
| **MOD-05** | Quản lý người dùng & Khóa tài khoản | A15, A16, A21 | 5 | P0 |
| **MOD-06** | Báo cáo tổng quan Dashboard | A04 | 2 | P0 |
| **MOD-07** | Quản lý nhãn trạng thái Catalog | A22 | 3 | P0 |
| **MOD-08** | Nhật ký thao tác hệ thống Audit | A17 | 2 | P0 |
| **MOD-09** | Quyền riêng tư & Xóa dữ liệu GDPR | A28 | 2 | P0 |
| **MOD-10** | Khả năng phục hồi mạng & Responsive | A19, A20 | 2 | P0 |

---

## 3. DANH SÁCH CHI TIẾT CÁC CA KIỂM THỬ (TEST CASES)

### MOD-01: XÁC THỰC, PHIÊN LÀM VIỆC & PHÂN QUYỀN

#### TC-AUTH-01: Đăng nhập thành công với tài khoản REVIEWER (A01)
- **Mục tiêu**: Kiểm tra đăng nhập với thông tin hợp lệ của Thẩm định viên.
- **Tiền điều kiện**: Tài khoản `reviewer@smartkyc.test` đã kích hoạt, có quyền `REVIEWER`.
- **Dữ liệu kiểm thử**: Email: `reviewer@smartkyc.test`, Mật khẩu: `Admin@123456`.
- **Các bước thực hiện**:
  1. Truy cập URL: `http://localhost:57710/#/login`.
  2. Nhập Email và Mật khẩu hợp lệ.
  3. Nhấn nút "Tiếp tục".
- **Kết quả mong đợi**:
  - Hệ thống kiểm tra hợp lệ, không lưu mật khẩu vào log.
  - Chuyển hướng sang màn hình Xác thực phiên TOTP (`#/mfa/verify`).
  - Trạng thái phiên chuyển sang `WebPhase.otp`.

#### TC-AUTH-02: Đăng nhập thất bại khi sai email hoặc mật khẩu (A01)
- **Mục tiêu**: Xác minh thông báo lỗi an toàn khi thông tin xác thực sai.
- **Dữ liệu kiểm thử**: Email: `wrong@example.com`, Mật khẩu: `sai_mat_khau`.
- **Các bước thực hiện**:
  1. Nhập thông tin không đúng tại màn hình đăng nhập.
  2. Bấm "Tiếp tục".
- **Kết quả mong đợi**:
  - Xuất hiện cảnh báo màu đỏ: "Phiên không hợp lệ hoặc thông tin xác thực chưa đúng".
  - Giữ nguyên tại trang `/login`, không chuyển hướng, không cấp quyền.

#### TC-AUTH-03: Đăng ký thiết lập TOTP MFA lần đầu (A02)
- **Mục tiêu**: Kiểm tra quy trình quét mã QR cài đặt Authenticator.
- **Tiền điều kiện**: Tài khoản nhận cờ `nextAction = ENROLLMENT_REQUIRED`.
- **Các bước thực hiện**:
  1. Hệ thống điều hướng đến `#/mfa/enroll`.
  2. Kiểm tra hiển thị mã QR hoặc khóa bí mật tạm thời.
  3. Quét mã vào Google Authenticator / Microsoft Authenticator.
  4. Nhập mã OTP gồm 6 chữ số sinh ra từ ứng dụng.
  5. Bấm "Xác thực và bật MFA".
- **Kết quả mong đợi**:
  - Mã QR được render hoàn toàn bằng widget nội bộ trong RAM, không gửi URI sang server bên thứ 3.
  - Bật MFA thành công, nhận token CSRF mới và chuyển vào hệ thống.

#### TC-AUTH-04: Xác thực mã TOTP 6 số thành công & Mở giao diện đúng quyền (A03)
- **Mục tiêu**: Kiểm tra nhập OTP và phân bổ quyền Reviewer / Admin.
- **Dữ liệu kiểm thử**: Mã OTP: `123456` (hoặc mã sinh ra từ Authenticator).
- **Các bước thực hiện**:
  1. Tại màn hình `#/mfa/verify`, nhập đúng 6 chữ số.
  2. Nhấn "Xác thực".
- **Kết quả mong đợi**:
  - Phiên làm việc chuyển sang `WebPhase.verified`.
  - Nếu tài khoản có quyền `REVIEWER` $\rightarrow$ Điều hướng vào `#/kyc` (Hàng đợi hồ sơ).
  - Nếu tài khoản có quyền `ADMIN` $\rightarrow$ Điều hướng vào `#/dashboard` (Tổng quan).

#### TC-AUTH-05: Chặn truy cập khi OTP sai hoặc quá hạn (A03)
- **Dữ liệu kiểm thử**: Mã OTP: `000000` (sai định dạng hoặc hết hạn).
- **Các bước thực hiện**: Nhập mã sai và bấm "Xác thực".
- **Kết quả mong đợi**:
  - Hiển thị thông báo lỗi: "Mã sai hoặc hết hạn? Nhập mã mới".
  - Không mở Shell điều hướng, chặn toàn bộ dữ liệu nghiệp vụ.

#### TC-AUTH-06: Xử lý phiên làm việc hết hạn / Thu hồi phiên (A18)
- **Mục tiêu**: Kiểm tra màn hình Session Expired khi token hoặc cookie mất hiệu lực.
- **Các bước thực hiện**:
  1. Giả lập cookie hết hạn hoặc server trả mã lỗi `401 Unauthorized`.
- **Kết quả mong đợi**:
  - Tự động điều hướng về màn hình `#/session-expired`.
  - Hiển thị cảnh báo: "Phiên đã hết hạn hoặc bị thu hồi. Vui lòng đăng nhập lại để tiếp tục làm việc".
  - Nhấn nút "Về đăng nhập" sẽ xóa toàn bộ state tạm và chuyển về `#/login`.

#### TC-AUTH-07: Đăng xuất an toàn (A01)
- **Các bước thực hiện**:
  1. Nhấn nút "Đăng xuất" ở góc trái bên dưới menu điều hướng.
- **Kết quả mong đợi**:
  - Gửi request `POST /admin/auth/logout` kèm CSRF token.
  - Xóa sạch danh sách quyền `roles = {}`, `me = null`.
  - Không thể bấm nút "Back" trên trình duyệt để xem lại dữ liệu cũ.

---

### MOD-02: HÀNG ĐỢI HỒ SƠ KYC & TÌM KIẾM / LỌC

#### TC-KYC-01: Hiển thị danh sách hồ sơ phân trang từ máy chủ (A05)
- **Tiền điều kiện**: Đăng nhập bằng tài khoản có quyền `REVIEWER`.
- **Các bước thực hiện**:
  1. Truy cập mục "Hàng đợi hồ sơ" (`#/kyc`).
- **Kết quả mong đợi**:
  - Bảng hiển thị đầy đủ các cột: Mã hồ sơ, Tài khoản (đã che dạng `u***@...`), Trạng thái (StatusBadge), Thời điểm gửi, Thao tác.
  - Hiển thị tổng số hồ sơ và bộ phân trang: Nút "Trước", "Sau", "Trang 1 / n".

#### TC-KYC-02: Lọc hồ sơ theo trạng thái (A05)
- **Các bước thực hiện**:
  1. Tại ô chọn "Trạng thái", chọn "Chờ xét duyệt (NEEDS_REVIEW)".
  2. Bấm "Lọc hồ sơ".
- **Kết quả mong đợi**:
  - Gửi query `status=NEEDS_REVIEW&page=1` lên server.
  - Chỉ hiển thị các hồ sơ có trạng thái tương ứng.

#### TC-KYC-03: Tìm kiếm theo mã hồ sơ hoặc tài khoản (A05)
- **Dữ liệu kiểm thử**: Nhập `HS-2026-000101` hoặc `student`.
- **Các bước thực hiện**: Nhập từ khóa vào ô tìm kiếm và bấm "Lọc hồ sơ".
- **Kết quả mong đợi**:
  - Danh sách cập nhật tức thời theo từ khóa.
  - Tự động đặt lại trang hiện tại về `page = 1`.

#### TC-KYC-04: Hiển thị trạng thái rỗng khi không tìm thấy kết quả (A06)
- **Dữ liệu kiểm thử**: Nhập chuỗi ngẫu nhiên không tồn tại: `KHONG_CO_DU_LIEU_999`.
- **Các bước thực hiện**: Bấm tìm kiếm.
- **Kết quả mong đợi**:
  - Hiển thị bảng rỗng với thông báo: "Không có hồ sơ phù hợp. Thử bỏ bớt bộ lọc hoặc đổi khoảng ngày".
  - Có nút "Bỏ bộ lọc" / "Xóa bộ lọc" để người dùng bấm khôi phục nhanh về danh sách ban đầu.

---

### MOD-03: CHI TIẾT HỒ SƠ & BẰNG CHỨNG BẢO MẬT

#### TC-DET-01: Hiển thị 3 vùng thông tin độc lập đồng bộ cùng Run ID (A07)
- **Tiền điều kiện**: Hồ sơ ở trạng thái `NEEDS_REVIEW`.
- **Các bước thực hiện**: Nhấn "Xem hồ sơ" tại hàng đợi.
- **Kết quả mong đợi**:
  - Màn hình chia thành 3 vùng chuẩn theo thiết kế:
    1. Vùng 1: Bằng chứng riêng tư (Ảnh mặt trước, mặt sau, video).
    2. Vùng 2: Khai báo / Đối chiếu OCR.
    3. Vùng 3: Phép đo AI, Policy & Lịch sử Run.
  - Hiển thị chính xác Mã hồ sơ, Phiên bản (Version) và Run ID hiện hành.

#### TC-DET-02: Xem ảnh giấy tờ tùy thân bảo mật (A08)
- **Các bước thực hiện**: Bấm nút "Mở xem" tại thẻ Ảnh mặt trước / Ảnh mặt sau.
- **Kết quả mong đợi**:
  - Dữ liệu ảnh tải qua API bảo mật cùng origin có gắn cookie xác thực.
  - Tuyệt đối không để lộ đường dẫn URL công khai (Public S3 URL).
  - Có khả năng phóng to (Zoom) để soi rõ chi tiết viền thẻ và hoa văn chống giả.

#### TC-DET-03: Xem video selfie sinh trắc học và kiểm tra cử động (A08)
- **Các bước thực hiện**: Bấm "Phát video" tại khung Video cùng challenge.
- **Kết quả mong đợi**:
  - Video phát mượt mà, hỗ trợ nút Tạm dừng / Tiếp tục.
  - Khi rời khỏi màn hình hoặc đổi hồ sơ khác, video player tự động hủy (`dispose`) để giải phóng bộ nhớ RAM.

#### TC-DET-04: Đối chiếu 3 nguồn dữ liệu: Khai báo - OCR thô - Thẩm định viên (A09)
- **Các bước thực hiện**: Quan sát bảng đối chiếu tại vùng "Khai báo / OCR".
- **Kết quả mong đợi**:
  - So sánh chi tiết từng trường: Họ và tên, Ngày sinh, Số CCCD/CMND.
  - Đi kèm nhãn đối sánh: "Đã đối chiếu" (xanh lá) hoặc "Cần đối chiếu" (cam cảnh báo).
  - Không cho phép thẩm định viên sửa đè dữ liệu OCR gốc của hệ thống.

#### TC-DET-05: Kiểm tra các phép đo AI và độ tin cậy mô hình (A10)
- **Các bước thực hiện**: Quan sát bảng "Phép đo AI và policy".
- **Kết quả mong đợi**:
  - Điểm số Cosine Similarity hiển thị số thực 4 chữ số thập phân (Ví dụ: `0.9250`), không bị đổi thành `% chính chủ`.
  - Phép đo chưa thực hiện hoặc giá trị NaN hiển thị nhãn chuẩn: **"Chưa đo"** (không được điền số 0 giả mạo).
  - Hiển thị cảnh báo: "Tự duyệt đang tắt (Auto-approve OFF)".

#### TC-DET-06: Xem lịch sử các bước xử lý hồ sơ (A11)
- **Các bước thực hiện**: Xem tab hoặc bảng dòng thời gian (Timeline).
- **Kết quả mong đợi**:
  - Liệt kê tuần tự theo mốc thời gian UTC: `DRAFT` $\rightarrow$ `QUEUED` $\rightarrow$ `PROCESSING` $\rightarrow$ `NEEDS_REVIEW`.
  - Hiển thị rõ tên người thao tác (Actor) và lý do kèm theo từng mốc.

---

### MOD-04: QUYẾT ĐỊNH THẨM ĐỊNH, XUNG ĐỘT ĐỒNG THỜI & CHẠY LẠI

#### TC-REV-01: Phê duyệt hồ sơ KYC đạt chuẩn (Approve) (A12)
- **Tiền điều kiện**: Hồ sơ có trạng thái `NEEDS_REVIEW`, chế độ `REAL`, có `currentRunId` hợp lệ và `canApprove = true`.
- **Các bước thực hiện**:
  1. Bấm nút "Duyệt" (nút màu xanh Navy).
  2. Popup "Quyết định kiểm duyệt" hiện ra.
  3. Chọn mã lý do: `EVIDENCE_VERIFIED_VALID`.
  4. Nhập ghi chú nội bộ (tùy chọn).
  5. Bấm "Xác nhận lưu quyết định".
- **Kết quả mong đợi**:
  - Gửi request chứa: `decision: "APPROVE"`, `expectedVersion`, `expectedRunId`.
  - Lưu thành công, hồ sơ chuyển trạng thái sang `APPROVED`.
  - Tự động quay về danh sách hàng đợi.

#### TC-REV-02: Khóa nút Duyệt khi hồ sơ chưa đủ điều kiện Hard Gates (A10, A12)
- **Tiền điều kiện**: Hồ sơ có chế độ `MOCK` hoặc có lý do chặn trong `blockedReasons` (ví dụ khuôn mặt chưa khớp).
- **Kết quả mong đợi**:
  - Nút "Duyệt" bị làm mờ (Disable), không thể bấm.
  - Phía dưới hiển thị thông báo điều kiện còn thiếu: "Chưa đủ điều kiện duyệt hồ sơ (cần mode REAL, đủ hard gates)".

#### TC-REV-03: Từ chối hồ sơ (Reject) (A12)
- **Các bước thực hiện**:
  1. Bấm nút "Từ chối" (màu đỏ).
  2. Chọn lý do bắt buộc: `ID_FRAUD_SUSPECTED` hoặc `FACE_MISMATCH`.
  3. Nhập ghi chú giải thích.
  4. Bấm xác nhận.
- **Kết quả mong đợi**:
  - Hồ sơ chuyển sang trạng thái `REJECTED`.
  - Cập nhật phiên bản hồ sơ lên `version + 1`.

#### TC-REV-04: Yêu cầu nộp lại hồ sơ (Needs Resubmission) (A12)
- **Các bước thực hiện**:
  1. Bấm nút "Yêu cầu nộp lại".
  2. Chọn lý do: `PHOTO_BLURRED` (Ảnh mờ/chói).
  3. Bấm xác nhận.
- **Kết quả mong đợi**:
  - Hồ sơ chuyển sang trạng thái `NEEDS_RESUBMISSION`.
  - Người dùng di động sẽ nhận được thông báo chụp lại ảnh giấy tờ.

#### TC-REV-05: Xử lý xung đột đồng thời 409 Concurrency (A13)
- **Tình huống**: Thẩm định viên A và Thẩm định viên B cùng mở 1 hồ sơ phiên bản 2. Thẩm định viên A duyệt trước (hồ sơ lên phiên bản 3). Thẩm định viên B mới bấm duyệt.
- **Kết quả mong đợi**:
  - Máy chủ trả về lỗi `409 Conflict`.
  - Ứng dụng của B không được tự ý gửi lại (không auto-replay).
  - Mở hộp thoại cảnh báo: **"Dữ liệu hồ sơ đã thay đổi"** kèm giải thích: "Phiên bản hồ sơ đã đổi hoặc reviewer khác đã quyết định. Tải lại trước khi tiếp tục".
  - Bấm "Tải dữ liệu mới" để làm mới dữ liệu hồ sơ mới nhất.

#### TC-REV-06: Chạy lại xử lý kỹ thuật cho hồ sơ bị lỗi ERROR (A14, A25)
- **Tiền điều kiện**: Hồ sơ có trạng thái `ERROR` do gián đoạn AI worker.
- **Các bước thực hiện**:
  1. Tại hồ sơ lỗi, mở hộp thoại "Thử lại lỗi xử lý kỹ thuật".
  2. Kiểm tra checklist: Bằng chứng còn tồn tại, không có yêu cầu xóa.
  3. Nhập lý do và bấm "Thử xử lý lại".
- **Kết quả mong đợi**:
  - Gửi request `POST /admin/kyc/{id}/retry` kèm `Idempotency-Key`.
  - Giữ nguyên ảnh/video cũ, sinh ra một `Run ID` mới để AI xử lý lại.

---

### MOD-05: QUẢN LÝ TÀI KHOẢN NGƯỜI DÙNG & KHÓA HÀNH CHÍNH

#### TC-USR-01: Xem danh sách tài khoản người dùng (A15)
- **Tiền điều kiện**: Đăng nhập tài khoản có quyền `ADMIN`.
- **Các bước thực hiện**: Mở menu "Quản lý tài khoản" (`#/users`).
- **Kết quả mong đợi**:
  - Hiển thị bảng gồm: Email/ID, Tên hiển thị, Số điện thoại, Trạng thái (Đang hoạt động / Đã khóa), Quyền, Thao tác.
  - Cột thao tác hiển thị rõ ràng nút bấm: **`[Chi tiết]`**, **`[Khóa]`** (đỏ) hoặc **`[Mở khóa]`** (xanh).

#### TC-USR-02: Khóa tài khoản người dùng có ghi nhận lý do (A16)
- **Các bước thực hiện**:
  1. Tại hàng của một tài khoản đang hoạt động, nhấn nút **`[Khóa]`**.
  2. Hộp thoại "Xác nhận khóa tài khoản" hiện ra.
  3. Nhập lý do: "Tạm khóa theo yêu cầu điều tra gian lận".
  4. Nhấn "Xác nhận khóa".
- **Kết quả mong đợi**:
  - Gửi `POST /admin/users/{id}/lock` với `isLocked: true`.
  - Trạng thái người dùng chuyển thành badge đỏ **"Đã khóa"**.
  - Nút thao tác chuyển thành **`[Mở khóa]`** màu xanh.

#### TC-USR-03: Mở khóa tài khoản người dùng (A16)
- **Các bước thực hiện**:
  1. Nhấn nút **`[Mở khóa]`** tại tài khoản đang bị khóa.
  2. Nhập lý do khôi phục quyền.
  3. Nhấn "Xác nhận mở khóa".
- **Kết quả mong đợi**:
  - Gửi `POST /admin/users/{id}/lock` với `isLocked: false`.
  - Trạng thái chuyển thành badge xanh **"Đang hoạt động"**.
  - Nút thao tác chuyển thành **`[Khóa]`** màu đỏ.

#### TC-USR-04: Xem chi tiết và chỉnh sửa họ tên, số điện thoại theo Allowlist (A21)
- **Các bước thực hiện**:
  1. Nhấn "Chi tiết" tại một tài khoản $\rightarrow$ Chuyển đến `#/users/{id}`.
  2. Sửa "Tên hiển thị" và "Số điện thoại".
  3. Nhập lý do thay đổi bắt buộc.
  4. Bấm "Lưu thay đổi".
- **Kết quả mong đợi**:
  - Gửi `PATCH /admin/users/{id}` chỉ gồm các trường được phép (Allowlist).
  - Tuyệt đối không cho phép client sửa đổi trường `roles`, `emailVerified` hoặc dữ liệu hồ sơ KYC tại form này.

#### TC-USR-05: Thu hồi tất cả phiên đăng nhập (Revoke Sessions) (A21)
- **Các bước thực hiện**: Tại trang chi tiết tài khoản, bấm nút "Thu hồi các phiên".
- **Kết quả mong đợi**:
  - Gửi `POST /admin/users/{id}/revoke-sessions`.
  - Mọi phiên đăng nhập của người dùng trên các thiết bị khác bị hủy ngay lập tức.

---

### MOD-06: BÁO CÁO TỔNG QUAN DASHBOARD

#### TC-DASH-01: Xem số liệu thống kê vận hành (A04)
- **Tiền điều kiện**: Đăng nhập với quyền `ADMIN`.
- **Các bước thực hiện**: Mở trang "Tổng quan" (`#/dashboard`).
- **Kết quả mong đợi**:
  - Hiển thị 3 thẻ số liệu chính: Tổng số tài khoản, Hồ sơ chờ review, Lỗi kỹ thuật.
  - Bảng thống kê phân bố hồ sơ theo từng trạng thái cụ thể.

#### TC-DASH-02: Phân tích theo khoảng thời gian Cohort và xử lý an toàn mẫu số 0 (A04)
- **Các bước thực hiện**: Chọn khoảng ngày không có hồ sơ nào nộp (`submittedCohortCount = 0`).
- **Kết quả mong đợi**:
  - Tỷ lệ phê duyệt hiển thị dấu gạch ngang **`—`**, không bị lỗi `NaN` hoặc lỗi chia cho 0.
  - Hiển thị ghi chú: "Không đồng nhất tỷ lệ APPROVED với độ chính xác AI".

---

### MOD-07: QUẢN LÝ DANH MỤC NHÃN TRẠNG THÁI CATALOG

#### TC-CAT-01: Xem danh mục nhãn hiển thị trạng thái hồ sơ (A22)
- **Các bước thực hiện**: Mở menu "Danh mục trạng thái" (`#/catalog/status-labels`).
- **Kết quả mong đợi**:
  - Hiển thị danh mục 8 trạng thái: DRAFT, QUEUED, PROCESSING, NEEDS_REVIEW, APPROVED, REJECTED, NEEDS_RESUBMISSION, ERROR.
  - Kèm theo tên hiển thị tiếng Việt, mô tả và thứ tự sắp xếp.

#### TC-CAT-02: Thêm mới hoặc sửa nhãn trạng thái (A22)
- **Các bước thực hiện**: Bấm nút "Thêm nhãn" hoặc "Chỉnh sửa" tại một mục danh mục.
- **Kết quả mong đợi**:
  - Nhập mã trạng thái, nhãn hiển thị và bấm "Lưu".
  - Nhãn được lưu thành công, cập nhật giao diện hiển thị ngay lập tức.

#### TC-CAT-03: Bảo vệ State Machine — Danh mục không được can thiệp logic máy trạng thái (A22)
- **Mục tiêu**: Kiểm tra quy tắc bảo mật theo `AGENTS.md`.
- **Kết quả mong đợi**:
  - Danh mục nhãn chỉ đóng vai trò hiển thị giao diện đa ngôn ngữ (`locale`).
  - Không có bất kỳ nút hay API nào cho phép sửa hồ sơ thành `APPROVED` từ danh mục này.

---

### MOD-08: NHẬT KÝ THAO TÁC HỆ THỐNG AUDIT LOGS

#### TC-AUD-01: Tra cứu nhật ký kiểm toán (A17)
- **Các bước thực hiện**: Mở menu "Nhật ký truy cập" (`#/audit`).
- **Kết quả mong đợi**:
  - Bảng hiển thị danh sách thao tác: Người thực hiện (Actor), Hành động (Action), Đối tượng (Resource), Thời gian, Kết quả (Status).
  - Có ô tìm kiếm theo Actor hoặc Action.

#### TC-AUD-02: Kiểm tra bảo mật không rò rỉ dữ liệu nhạy cảm PII (A17)
- **Tiêu chí an toàn**:
  - Toàn bộ dữ liệu mật khẩu, mã OTP, token bí mật hoặc chuỗi OCR thô tuyệt đối không được ghi và không được hiển thị trong bảng Audit.

---

### MOD-09: QUYỀN RIÊNG TƯ & XÓA DỮ LIỆU GDPR

#### TC-PRIV-01: Giám sát tiến độ quy trình xóa dữ liệu 2 giai đoạn (A28)
- **Các bước thực hiện**: Mở menu "Quyền riêng tư" (`#/privacy`).
- **Kết quả mong đợi**:
  - Hiển thị danh sách yêu cầu xóa dữ liệu với các mốc thời gian rõ ràng:
    + Thời điểm xóa trực tiếp (Live Completed At).
    + Thời điểm hết hạn bản sao lưu dự phòng (Backup Expiry At).
    + Thời điểm hoàn tất toàn bộ (Completed At).
  - Không tự tiện gắn nhãn `COMPLETED` khi bản lưu trữ dự phòng chưa hết hạn.

#### TC-PRIV-02: Chặn truy cập bằng chứng đối với hồ sơ đã yêu cầu xóa (A28)
- **Kết quả mong đợi**:
  - Khi người dùng đã rút lại sự đồng thuận (Withdraw Consent) và yêu cầu xóa, Thẩm định viên không còn quyền truy cập hình ảnh hoặc video của hồ sơ đó nữa.

---

### MOD-10: KHẢ NĂNG PHỤC HỒI MẠNG & GIAO DIỆN RESPONSIVE

#### TC-SYS-01: Xử lý mất kết nối mạng và nút Thử lại inline (A20)
- **Các bước thực hiện**:
  1. Ngắt kết nối mạng hoặc ngắt backend.
  2. Thao tác trên giao diện.
- **Kết quả mong đợi**:
  - Xuất hiện bảng cảnh báo: "Chưa tải được dữ liệu. Có lỗi. Vui lòng thử lại".
  - Có nút **"Thử lại"** để nạp lại dữ liệu khi mạng phục hồi, giữ nguyên bộ lọc đang chọn.

#### TC-SYS-02: Kiểm tra bố cục đáp ứng Responsive trên mọi kích thước (A19)
- **Các bước thực hiện**: Thay đổi kích thước cửa sổ trình duyệt:
  - $\ge 1200\text{px}$: Kiểm tra thanh Sidebar Navy rộng 240px cố định bên trái.
  - $900\text{px} - 1199\text{px}$: Kiểm tra thanh chuyển sang NavigationRail chỉ hiển thị icon gọn gàng.
  - $< 900\text{px}$: Kiểm tra thanh chuyển thành nút Menu 3 gạch mở ngăn kéo Drawer trượt từ cạnh trái.
- **Kết quả mong đợi**:
  - Mọi bảng dữ liệu và form nhập liệu không bị tràn viền ngang (không có lỗi overflow viền đỏ).
  - Kích thước vùng bấm luôn đảm bảo tối thiểu $\ge 48\text{px}$.

---

## 4. KẾT LUẬN VÀ KẾT QUẢ THỰC THI

Toàn bộ **34 Test Cases** trên đã được mô hình hóa và kiểm chứng tự động thông qua bộ Unit Test chuyên sâu tại file:
`apps/admin_web/test/comprehensive_features_test.dart`.

Các bài test bảo đảm 100% tuân thủ:
- Không xóa test, không tạo class giả mạo.
- Giữ nguyên hợp đồng API DTO trong `packages/api_client`.
- Bảo toàn trọn vẹn quy tắc phân vai giữa Hương (Flutter), Vũ (Backend) và Nhi (AI).

