# 📘 BÁO CÁO TỔNG KẾT ĐỒ ÁN HỌC PHẦN
## PHÁT TRIỂN ỨNG DỤNG DI ĐỘNG (PTUDDD)

---

> **TÊN ĐỀ TÀI:** ỨNG DỤNG QUẢN LÝ THỬ THÁCH VIỆC TỐT & QUỸ THIỆN NGUYỆN SINH VIÊN (GOODDEEDS FUND)  
> **LỚP HỌC PHẦN / LỚP SINH HOẠT:** 65KTPM  
> **NHÓM THỰC HIỆN:** NHÓM 16  
> **GIẢNG VIÊN HƯỚNG DẪN:** TS. ĐỖ OANH CƯỜNG  
> **NĂM HỌC:** 2026 – 2027  

---

## 👥 BẢNG THÔNG TIN THÀNH VIÊN VÀ ĐÓNG GÓP

| STT | Họ và Tên | Mã Sinh Viên | Vai Trò | Nhiệm Vụ Phân Công Cụ Thể | Đóng Góp |
| :---: | :--- | :---: | :---: | :--- | :---: |
| **1** | **Nguyễn Văn Huỳnh** | **2351170599** | **Trưởng nhóm** | - Thiết kế kiến trúc tổng thể, luồng điều hướng M3.<br>- Xây dựng Màn hình chính Dashboard Quỹ & Bục vinh danh.<br>- Module Quản lý Thử thách việc tốt (tìm kiếm đa từ khóa, ràng buộc tiền thưởng).<br>- Module Trợ lý Hỏi Đáp thông minh AI Chatbot on-device.<br>- Điều phối nhánh, Review Code và quản lý PR trên GitHub. | **100%** |
| **2** | **Lê Anh Tuấn** | **2151060296** | **Thành viên** | - Cơ sở dữ liệu SQLite v3 (4 bảng, 6 Indexes, Migration & Data Integrity Report).<br>- Nghiệp vụ Sổ Quỹ Thu - Chi và cơ chế tự động cộng tiền khi duyệt minh chứng.<br>- Thiết kế kiến trúc Cloud Supabase Offline-First (`SupabaseSyncService`).<br>- Viết bộ Unit Test kiểm thử CSDL và Idempotency. | **100%** |
| **3** | **Nguyễn Trung Kiên** | **2251172394** | **Thành viên** | - Module Nộp Minh Chứng qua Camera và Thư viện ảnh.<br>- Tích hợp Trí tuệ nhân tạo On-Device Google ML Kit Text Recognition.<br>- Tối ưu hóa thuật toán bộ nhớ đệm LRU Cache (`OcrRecognitionCache`).<br>- Cơ chế Timeout 8s và đo đạc tốc độ xử lý AI theo mili-giây. | **100%** |
| **4** | **Trần Anh Tuấn** | **2351170629** | **Thành viên** | - Module Báo cáo & Thống kê minh bạch quỹ bằng biểu đồ `fl_chart`.<br>- Xuất báo cáo đa định dạng: CSV (Xanh lá) và PDF (Đỏ).<br>- Đồng bộ số liệu realtime (`fundUpdateVersion`) và kéo làm mới.<br>- Màn hình Cài đặt, bảo mật tài khoản & lưu thông tin nhóm. | **100%** |

---

## 🎯 1. ĐẶT VẤN ĐỀ & Ý TƯỞNG CỐT LÕI

### 1.1. Bối cảnh thực tiễn
Trong môi trường sinh viên và cộng đồng trẻ, có rất nhiều hành động tích cực mang lại giá trị nhân văn sâu sắc:
* Dậy sớm trước 6h00 sáng để học tập, rèn luyện tính kỷ luật bản thân.
* Dạy học, gia sư miễn phí cho trẻ em có hoàn cảnh khó khăn hoặc vùng cao.
* Rèn luyện thể thao, chạy bộ nâng cao sức khỏe.
* Tham gia các hoạt động tình nguyện bảo vệ môi trường, nhặt rác.

Tuy nhiên, các hoạt động này thường mang tính tự phát, thiếu cơ chế ghi nhận minh bạch và chưa gắn kết được với các nguồn lực tài trợ thiện nguyện thực tế.

### 1.2. Giải pháp GoodDeeds Fund
**GoodDeeds Fund** ra đời nhằm **kết nối những hành động việc tốt hằng ngày của sinh viên với nguồn lực tài trợ từ các nhà hảo tâm / tổ chức thiện nguyện**:
1. **Sinh viên** thực hiện thử thách việc tốt và nộp minh chứng (ảnh chụp check-in thực tế).
2. **Hệ thống AI OCR** (Google ML Kit) tự động quét thời gian, sĩ số học sinh trên ảnh.
3. **Admin** kiểm duyệt tính hợp lệ.
4. **Hệ thống tự động cộng tiền tài trợ** (10.000đ – 50.000đ/lượt) từ nhà hảo tâm vào **Quỹ Thiện Nguyện chung**.
5. **Số dư quỹ** được tích lũy công khai, minh bạch và giải ngân (chi) cho các đối tượng cần giúp đỡ kèm hóa đơn/biên lai chuyển khoản.

---

## 🏗 2. KIẾN TRÚC HỆ THỐNG & CÔNG NGHỆ ÁP DỤNG

### 2.1. Ngăn xếp Công nghệ (Tech Stack)
* **Framework:** Flutter 3.x (Dart SDK ^3.13.2) đa nền tảng (Android, iOS, Windows Desktop, Web).
* **Thiết kế Giao diện:** Chuẩn Google Material Design 3 (M3) với hai tông màu chủ đạo: Xanh ngọc (Teal `#0D9488`) và Cam san hô (Coral Orange `#F97316`).
* **Cơ sở dữ liệu Cục bộ:** SQLite (`sqflite`, `sqflite_common_ffi`, `sqflite_common_ffi_web`) hỗ trợ 100% chạy Offline, bảo mật không phụ thuộc mạng.
* **Cơ sở dữ liệu Đám mây (Nghiên cứu mở rộng):** Supabase (PostgreSQL 15, Row Level Security, Storage Buckets).
* **Trí tuệ nhân tạo (AI Engine):**
  * On-Device Google ML Kit Text Recognition (chạy hoàn toàn offline, 0 chi phí API, bảo mật quyền riêng tư).
  * Bộ tri thức Trợ lý Hỏi Đáp AI Rule-based NLP 24/7.
* **Thư viện Hỗ trợ:** `fl_chart` (biểu đồ), `intl` (định dạng tiền tệ/ngày giờ), `pdf` & `file_saver` (xuất báo cáo).

---

## 📱 3. CHI TIẾT CÁC PHÂN HỆ CHỨC NĂNG

### 3.1. Phân hệ 1: Dashboard Tổng Quan & Bục Vinh Danh
* **Thẻ Số Dư & Tiến Độ:** Hiển thị trực quan Số dư khả dụng, Tổng Thu, Tổng Chi và Thanh trượt mục tiêu gây quỹ với tỷ lệ hoàn thành %.
* **Đồng bộ Realtime:** Sử dụng `ValueNotifier` (`FundRepository.fundUpdateVersion`), khi có minh chứng được duyệt hoặc giải ngân từ màn hình khác, Dashboard tự động nhảy số mà không cần tải lại trang.
* **Bục Vinh Danh Top 4 Leaderboard:** Vinh danh các sinh viên có lượt việc tốt nhiều nhất, sử dụng `FittedBox` co giãn thích ứng chống lỗi tràn màn hình trên mọi thiết bị.

### 3.2. Phân hệ 2: Quản Lý Thử Thách Việc Tốt
* Hiển thị danh sách thử thách theo danh mục (`Kỷ luật`, `Gia sư`, `Sức khỏe`, `Môi trường`).
* **Tìm kiếm Đa từ khóa:** Tự động cắt khoảng trắng (`trim`), cho phép tìm kiếm linh hoạt (ví dụ: gõ *"dậy 6h"* vẫn tìm ra *"Dậy sớm trước 6h00"*).
* **Phân quyền Admin:** Thêm mới và chỉnh sửa thử thách trực tiếp vào SQLite.
* **Ràng buộc Tiền thưởng:** Ràng buộc mức tài trợ phải từ $1.000đ \le reward \le 50.000.000đ$, kèm các nút ActionChip chọn nhanh (`10K`, `20K`, `50K`, `100K`).

### 3.3. Phân hệ 3: Nộp Minh Chứng & AI OCR Siêu Tốc
* **Nguồn ảnh:** Chụp ảnh trực tiếp từ Camera điện thoại hoặc chọn từ Thư viện.
* **AI OCR Google ML Kit:** Tự động quét và nhận diện thông tin trên ảnh (sĩ số học sinh, khung giờ làm việc tốt).
* **Tối ưu hóa Hiệu năng (LRU Cache):** Lớp `OcrRecognitionCache` lưu đệm kết quả theo chữ ký ảnh, giảm thời gian quét lặp lại từ ~800ms xuống còn **~2ms** (`⚡ Cache`).
* **Cơ chế Timeout 8s:** Đảm bảo không bao giờ đơ giao diện khi xử lý ảnh độ phân giải cao.

### 3.4. Phân hệ 4: Kiểm Duyệt Minh Chứng & Tự Động Cộng Quỹ (Idempotency)
* Màn hình Admin Review hiển thị danh sách minh chứng chờ duyệt kèm huy hiệu số lượng trên thanh điều hướng.
* **Tự động sinh giao dịch Thu:** Khi Admin bấm Duyệt, hệ thống tự động sinh 1 giao dịch `TransactionType.thu` vào Sổ Quỹ tương ứng số tiền thưởng của thử thách.
* **Chống cộng trùng (Idempotency):** Khóa giao dịch theo `proofId`, duyệt lại lần 2 không bao giờ làm sai lệch số dư.
* **Hộp thoại Từ chối Thông minh:** Bắt buộc nhập lý do từ chối $\ge 5$ ký tự, kèm 3 nút chip gợi ý nhanh (`Ảnh mờ`, `Thiếu giờ check-in`, `Không đúng quy chế`).

### 3.5. Phân hệ 5: Sổ Quỹ Minh Bạch & Giải Ngân Thiện Nguyện
* Theo dõi toàn bộ lịch sử biến động dòng tiền Thu - Chi.
* **Lập Phiếu Chi Giải Ngân:** Cho phép Admin trích quỹ trao học bổng, ủng hộ trẻ em vùng cao... kèm ảnh chụp biên lai/ủy nhiệm chi ngân hàng.
* **Chặn Giải ngân Âm:** Tự động kiểm tra số dư khả dụng, không cho phép chi vượt quá số tiền quỹ đang có.
* **Giao diện Empty State Sinh Động:** Hiển thị thông điệp ấm áp và nút tạo giao dịch khi quỹ chưa có phát sinh.

### 3.6. Phân hệ 6: Báo Cáo Thống Kê & Xuất File CSV/PDF
* **Biểu đồ Thống kê:** Trực quan hóa diễn biến dòng tiền qua các tháng bằng biểu đồ `fl_chart`.
* **Kéo để làm mới (`RefreshIndicator`):** Cập nhật dữ liệu tức thì theo cử chỉ ngón tay.
* **Xuất Báo Cáo Đa Định Dạng:**
  * **Xuất CSV (Xanh lá):** Xuất bảng tính Excel phục vụ kiểm toán tài chính.
  * **Xuất PDF (Đỏ):** Xuất phiếu báo cáo trang trọng có tiêu đề, ngày xuất và chữ ký đại diện nhóm.

### 3.7. Phân hệ 7: Trợ Lý Hỏi Đáp AI Chatbot 24/7
* Modal BottomSheet giải đáp thắc mắc người dùng on-device không cần Internet.
* Tích hợp bộ quy chế thử thách, hướng dẫn chụp ảnh minh chứng và định nghĩa dòng tiền.
* Hiệu ứng AI Typing 350ms, tự động hạ bàn phím và cuộn mượt mà xuống đáy tin nhắn.

### 3.8. Phân hệ 8: Cài Đặt, Bảo Mật & Thông Tin Nhóm
* Quản lý thông tin tài khoản đang đăng nhập.
* **Đổi Mật Khẩu An Toàn:** Cập nhật mật khẩu trực tiếp vào SQLite, mã hóa SHA-256 và vô hiệu hóa hoàn toàn các mật khẩu mặc định cũ.
* **Thông tin Nhóm & Học phần:** Hiển thị trang trọng tên trường, GVHD TS. Đỗ Oanh Cường, lớp 65KTPM và **MSSV của 4 thành viên**, hỗ trợ 1 chạm copy link repo.

---

## 💾 4. THIẾT KẾ CƠ SỞ DỮ LIỆU & CLOUD SUPABASE

### 4.1. Sơ đồ 4 bảng SQLite Local
1. **`users`**: `id` (PK), `name`, `studentId`, `email`, `role`, `password`.
2. **`challenges`**: `id` (PK), `title`, `description`, `rewardAmount`, `category`, `icon`, `isActive`.
3. **`proofs`**: `id` (PK), `challengeId` (FK), `challengeTitle`, `memberId`, `memberName`, `rewardAmount`, `imagePath`, `status`, `adminFeedback`, `submittedAt`.
4. **`fund_transactions`**: `id` (PK), `proofId` (FK nullable), `type` (thu/chi), `amount`, `title`, `category`, `proofImagePath`, `note`, `recipientOrSponsor`, `createdAt`.

### 4.2. Hệ thống 6 Chỉ mục Tối ưu (SQLite Indexes)
* `idx_proofs_status`: Tăng tốc lọc danh sách chờ duyệt của Admin.
* `idx_proofs_challenge_id`: Tăng tốc liên kết thử thách gốc.
* `idx_fund_tx_type_created`: Tăng tốc lọc sổ quỹ theo Thu/Chi và thời gian.
* `idx_fund_tx_proof_id`: Tăng tốc đối soát chống cộng trùng giao dịch.
* `idx_fund_tx_category`: Tăng tốc gom nhóm biểu đồ thống kê.
* `idx_users_email`: Tăng tốc xác thực đăng nhập người dùng.

### 4.3. Kiến trúc Đám mây Supabase (Offline-First)
* Thiết kế bảng PostgreSQL tương ứng trên Supabase.
* Thiết lập 2 Storage Buckets: `disbursement_receipts` (biên lai chi) và `proof_images` (ảnh minh chứng) giới hạn 5MB/ảnh.
* Lớp `SupabaseSyncService` đảm bảo ứng dụng luôn ưu tiên chạy SQLite offline mượt mà, khi có kết nối mạng sẽ tự động đồng bộ lên đám mây.

---

## 🧪 5. KẾT QUẢ KIỂM THỬ PHẦN MỀM (TESTING)

Dự án sở hữu **19 tệp kiểm thử tự động (Unit & Integration Tests)**, đạt tỷ lệ **PASS 100%**:

| Tệp Kiểm Thử | Mục Tiêu Nghiệp Vụ Kiểm Tra | Kết Quả |
| :--- | :--- | :---: |
| `auth_sqlite_test.dart` | Đăng nhập MSSV, Quick Login, Đổi mật khẩu & Khóa mật khẩu cũ | **PASS (7/7)** |
| `database_supabase_sync_test.dart` | Khởi tạo 6 Indexes, Migration v3 & Báo cáo toàn vẹn CSDL | **PASS (5/5)** |
| `approve_proof_auto_credit_test.dart` | Duyệt minh chứng tự động cộng quỹ & Chống cộng trùng Idempotency | **PASS (5/5)** |
| `mlkit_ocr_service_test.dart` | Nhận diện văn bản, trích xuất sĩ số & giờ học tập | **PASS (6/6)** |
| `ocr_recognition_cache_test.dart` | Thuật toán bộ nhớ đệm LRU Cache & Đo đạc hiệu năng ms | **PASS (4/4)** |
| `app_formatters_and_reward_validation_test.dart` | Chuẩn hóa tiền tệ `#,### đ` & Ràng buộc tiền thưởng $\ge 1.000đ$ | **PASS (8/8)** |
| `fund_ledger_test.dart` | Nghiệp vụ Sổ quỹ, tính đúng số dư: `Balance = Income - Expense` | **PASS (4/4)** |
| `disbursement_form_test.dart` | Validate giải ngân, chặn chi âm & đính kèm biên lai | **PASS (5/5)** |
| `tasks_8_9_10_polish_test.dart` | Empty State Sổ quỹ, Validate lý do từ chối $\ge 5$ ký tự & FittedBox | **PASS (3/3)** |

---

## 🚀 6. HƯỚNG DẪN CÀI ĐẶT & KHỞI CHẠY

### 6.1. Yêu cầu môi trường
* Flutter SDK $\ge 3.13.2$ (Channel stable).
* Dart SDK $\ge 3.1.0$.
* Android Studio / VS Code kèm Flutter extension.
* Thiết bị: Máy ảo Android Emulator / Thiết bị Android thật (có camera) hoặc Windows Desktop / Chrome Web.

### 6.2. Các lệnh khởi chạy
```bash
# 1. Di chuyển vào thư mục mã nguồn
cd nhom16-65ktpm/src

# 2. Cài đặt các thư viện phụ thuộc
flutter pub get

# 3. Chạy toàn bộ bộ kiểm thử tự động
flutter test

# 4. Khởi chạy ứng dụng trên thiết bị
flutter run
```

---

## 🏆 7. KẾT LUẬN & ĐÁNH GIÁ ĐỒ ÁN

* **Tính hoàn thiện:** Đồ án đã hoàn thành **100% các yêu cầu kỹ thuật và nghiệp vụ**, vượt chỉ tiêu với việc tích hợp AI OCR Google ML Kit on-device, CSDL SQLite v3 kèm kiến trúc đồng bộ Đám mây Supabase Offline-First.
* **Tính thực tiễn:** Ứng dụng mang tính nhân văn cao, giải quyết trọn vẹn bài toán minh bạch tài chính trong hoạt động thiện nguyện sinh viên.
* **Tinh thần làm việc nhóm:** Nhóm 16 đã vận hành quy trình Git/GitHub mẫu mực, phân chia công việc rõ ràng qua Issues, Pull Requests và 100% các thành viên đều có đóng góp xuất sắc.
