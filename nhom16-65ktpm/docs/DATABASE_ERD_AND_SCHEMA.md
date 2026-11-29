# 🗄️ Thiết Kế Cơ Sở Dữ Liệu SQLite & Sơ Đồ Thực Thể Liên Kết (ERD)

> **Dự án:** GoodDeeds Fund — Ứng Dụng Quản Lý Thử Thách Việc Tốt & Quỹ Từ Thiện  
> **Nhóm thực hiện:** Nhóm 16 — Lớp 65KTPM  
> **Sinh viên phụ trách:** Lê Anh Tuấn (MSSV: 2151060296 — `@atunnee`)  
> **Hệ quản trị CSDL cục bộ:** SQLite (`gooddeeds_fund.db`, Schema Version `3`)  
> **Tương thích đa nền tảng:** Android / iOS (`sqflite`), Windows / Linux / macOS (`sqflite_common_ffi`), Chrome Web (`sqflite_common_ffi_web` + IndexedDB)

---

## 1. Sơ Đồ Thực Thể Liên Kết (ERD)

```mermaid
erDiagram
    USERS {
        TEXT id PK "Mã định danh tài khoản"
        TEXT name "Họ và tên thành viên"
        TEXT studentId UK "Mã số sinh viên (duy nhất)"
        TEXT email UK "Email đăng nhập (duy nhất)"
        TEXT role "Phân quyền: admin | member"
        TEXT avatar "Đường dẫn ảnh đại diện"
        TEXT password "Mật khẩu đăng nhập"
    }

    CHALLENGES {
        TEXT id PK "Mã thử thách (vd: ch_01)"
        TEXT title "Tên thử thách việc tốt"
        TEXT description "Mô tả thể lệ & yêu cầu"
        REAL rewardAmount "Mức tiền tài trợ (VNĐ, >= 1000)"
        TEXT category "Danh mục: Kỷ luật, Cộng đồng, Học tập, Sức khỏe"
        TEXT icon "Tên biểu tượng hiển thị"
        INTEGER isActive "Trạng thái kích hoạt (1: mở, 0: đóng)"
    }

    PROOFS {
        TEXT id PK "Mã minh chứng"
        TEXT challengeId FK "Khóa ngoại -> challenges(id)"
        TEXT challengeTitle "Tên thử thách (lưu nhanh lịch sử)"
        TEXT memberName "Tên thành viên nộp minh chứng"
        TEXT imagePath "Đường dẫn ảnh minh chứng cục bộ"
        TEXT ocrExtractedText "Văn bản trích xuất từ AI OCR"
        TEXT detectedTime "Mốc giờ đồng hồ AI nhận diện"
        TEXT submittedAt "Thời điểm nộp (ISO-8601)"
        TEXT status "Trạng thái: pending | approved | rejected"
        REAL rewardAmount "Số tiền thưởng cam kết (VNĐ)"
        TEXT note "Ghi chú của thành viên"
        TEXT adminFeedback "Phản hồi / Lý do từ chối của Admin"
    }

    FUND_TRANSACTIONS {
        TEXT id PK "Mã giao dịch Sổ Quỹ"
        TEXT proofId FK "Khóa ngoại -> proofs(id) (NULL nếu Chi/Tài trợ trực tiếp)"
        TEXT type "Loại giao dịch: thu | chi"
        REAL amount "Số tiền biến động (VNĐ, > 0)"
        TEXT title "Tiêu đề khoản Thu / Mục đích Chi"
        TEXT category "Danh mục phục vụ lọc & biểu đồ"
        TEXT proofImagePath "Ảnh minh chứng hoặc ảnh sao kê/uỷ nhiệm chi"
        TEXT note "Diễn giải chi tiết & mã tham chiếu CK"
        TEXT recipientOrSponsor "Nhà tài trợ (Thu) hoặc Đơn vị thụ hưởng (Chi)"
        TEXT createdAt "Thời điểm ghi sổ (ISO-8601)"
    }

    CHALLENGES ||--o{ PROOFS : "có nhiều minh chứng"
    PROOFS |o--o| FUND_TRANSACTIONS : "duyệt Approved sinh tối đa 1 khoản Thu"
    USERS ||--o{ PROOFS : "nộp / phê duyệt"
```

### Giải thích các mối quan hệ chính:
1. **`CHALLENGES` (1) — (N) `PROOFS`**: Một thử thách việc tốt có thể nhận nhiều minh chứng hoàn thành từ các thành viên khác nhau. Ràng buộc khóa ngoại `FOREIGN KEY (challengeId) REFERENCES challenges(id)`.
2. **`PROOFS` (0..1) — (0..1) `FUND_TRANSACTIONS`**: Khi một minh chứng ở trạng thái `pending` được Admin phê duyệt (`approved`), hệ thống tự động sinh **duy nhất 1** giao dịch loại `thu` gắn `proofId` tương ứng. Các khoản tài trợ mở quỹ trực tiếp hoặc phiếu chi giải ngân (`chi`) có `proofId = NULL`.
3. **`USERS` — `PROOFS`**: Tài khoản có vai trò `member` nộp minh chứng; tài khoản có vai trò `admin` thực hiện kiểm duyệt (`approveProofAndCreditFund` / `rejectProof`) và lập phiếu chi giải ngân.

---

## 2. Thuyết Minh Chi Tiết Cấu Trúc 4 Bảng Dữ Liệu SQLite

### 2.1. Bảng `users` (Quản lý tài khoản & phân quyền)
Lưu trữ thông tin đăng nhập và phân quyền của các thành viên trong nhóm (được khởi tạo sẵn 4 tài khoản mẫu của Nhóm 16 hỗ trợ đăng nhập thường và Quick Login 1-chạm).

| Tên cột | Kiểu dữ liệu | Khóa / Ràng buộc | Mô tả chi tiết |
| :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | Mã định danh duy nhất của tài khoản (vd: `u_huynh`, `u_latuan`). |
| `name` | `TEXT` | `NOT NULL` | Họ và tên đầy đủ của thành viên hiển thị trên giao diện. |
| `studentId` | `TEXT` | `NOT NULL, UNIQUE` | Mã số sinh viên (dùng để đăng nhập và đối soát thành viên). |
| `email` | `TEXT` | `NOT NULL, UNIQUE` | Địa chỉ email duy nhất dùng để đăng nhập. |
| `role` | `TEXT` | `NOT NULL` | Vai trò phân quyền: `admin` (Quản trị / Thủ quỹ) hoặc `member` (Thành viên). |
| `avatar` | `TEXT` | Nullable | Đường dẫn ảnh đại diện (tùy chọn). |
| `password` | `TEXT` | `NOT NULL` | Mật khẩu đăng nhập cục bộ (hỗ trợ đổi mật khẩu trong `SettingsScreen`). |

---

### 2.2. Bảng `challenges` (Danh mục thử thách việc tốt)
Lưu trữ danh sách các thử thách rèn luyện bản thân và hoạt động cộng đồng kèm mức tiền tài trợ quy đổi vào quỹ từ thiện.

| Tên cột | Kiểu dữ liệu | Khóa / Ràng buộc | Mô tả chi tiết |
| :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | Mã định danh thử thách (vd: `ch_01`, `ch_02`). |
| `title` | `TEXT` | `NOT NULL` | Tên ngắn gọn của thử thách việc tốt. |
| `description` | `TEXT` | `NOT NULL` | Mô tả chi tiết thể lệ, quy tắc hợp lệ và cách chụp minh chứng. |
| `rewardAmount` | `REAL` | `NOT NULL` | Mức tiền tài trợ cộng vào quỹ khi hoàn thành (VNĐ, tối thiểu `1.000đ`). |
| `category` | `TEXT` | `NOT NULL` | Nhóm danh mục (`Kỷ luật`, `Cộng đồng`, `Học tập`, `Sức khỏe`) dùng cho bộ lọc và biểu đồ tròn. |
| `icon` | `TEXT` | `NOT NULL` | Mã biểu tượng Material hiển thị trên thẻ thử thách. |
| `isActive` | `INTEGER` | `NOT NULL DEFAULT 1` | Trạng thái hoạt động (`1`: đang mở nhận minh chứng, `0`: tạm đóng). |

---

### 2.3. Bảng `proofs` (Minh chứng hoàn thành thử thách)
Lưu trữ toàn bộ minh chứng ảnh do thành viên gửi lên, kết quả trích xuất văn bản/giờ đồng hồ từ AI OCR (ML Kit) và trạng thái kiểm duyệt của Admin.

| Tên cột | Kiểu dữ liệu | Khóa / Ràng buộc | Mô tả chi tiết |
| :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | Mã định danh duy nhất của minh chứng. |
| `challengeId` | `TEXT` | `NOT NULL, FK -> challenges(id)` | Liên kết tới thử thách mà thành viên thực hiện. |
| `challengeTitle` | `TEXT` | `NOT NULL` | Lưu tên thử thách tại thời điểm nộp để hiển thị lịch sử nhanh. |
| `memberName` | `TEXT` | `NOT NULL` | Tên thành viên nộp minh chứng (phục vụ bảng vinh danh Leaderboard). |
| `imagePath` | `TEXT` | `NOT NULL` | Đường dẫn tệp ảnh minh chứng lưu trong bộ nhớ cục bộ (`proof_images/`). |
| `ocrExtractedText` | `TEXT` | Nullable | Toàn bộ văn bản AI OCR đọc được từ ảnh check-in. |
| `detectedTime` | `TEXT` | Nullable | Mốc giờ đồng hồ được `OcrTimeExtractor` bóc tách (vd: `05:30 AM`). |
| `submittedAt` | `TEXT` | `NOT NULL` | Thời điểm nộp minh chứng theo chuẩn ISO-8601. |
| `status` | `TEXT` | `NOT NULL` | Trạng thái kiểm duyệt: `pending` (chờ duyệt), `approved` (đã duyệt), `rejected` (từ chối). |
| `rewardAmount` | `REAL` | `NOT NULL` | Mức tiền thưởng ghi nhận tại thời điểm nộp minh chứng. |
| `note` | `TEXT` | Nullable | Ghi chú bổ sung của thành viên. |
| `adminFeedback` | `TEXT` | Nullable | Nhận xét của Admin khi duyệt hoặc lý do cụ thể khi từ chối. |

---

### 2.4. Bảng `fund_transactions` (Sổ Quỹ Thu - Chi minh bạch)
Bảng kế toán trung tâm lưu trữ toàn bộ lịch sử biến động dòng tiền (cả nguồn **Thu** tự động từ minh chứng được duyệt lẫn nguồn **Chi** giải ngân từ thiện).

| Tên cột | Kiểu dữ liệu | Khóa / Ràng buộc | Mô tả chi tiết |
| :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | Mã giao dịch duy nhất (vd: `tx_proof_...`, `tx_exp_...`). |
| `proofId` | `TEXT` | `FK -> proofs(id)` (Nullable) | Liên kết tới minh chứng gốc nếu là khoản Thu tự động; `NULL` nếu là khoản Chi giải ngân hoặc Tài trợ mở quỹ. |
| `type` | `TEXT` | `NOT NULL` | Loại giao dịch: `thu` (cộng quỹ) hoặc `chi` (giải ngân từ thiện). |
| `amount` | `REAL` | `NOT NULL` | Số tiền giao dịch (VNĐ, luôn lớn hơn `0`). |
| `title` | `TEXT` | `NOT NULL` | Tiêu đề khoản Thu hoặc mục đích giải ngân khoản Chi. |
| `category` | `TEXT` | `NOT NULL` | Danh mục chuẩn hóa (đồng bộ từ `challenges.category` đối với khoản Thu) phục vụ lọc và biểu đồ `fl_chart`. |
| `proofImagePath` | `TEXT` | Nullable | Đường dẫn ảnh chứng từ: ảnh minh chứng (Thu) hoặc ảnh sao kê/uỷ nhiệm chi trong `disbursement_receipts/` (Chi). |
| `note` | `TEXT` | Nullable | Diễn giải chi tiết, phản hồi Admin hoặc mã tham chiếu chuyển khoản ngân hàng. |
| `recipientOrSponsor` | `TEXT` | `NOT NULL` | Nhà tài trợ (nếu Thu) hoặc Đơn vị / Cá nhân thụ hưởng từ thiện (nếu Chi). |
| `createdAt` | `TEXT` | `NOT NULL` | Thời điểm ghi sổ kế toán theo chuẩn ISO-8601 (dùng để sắp xếp và vẽ biểu đồ dòng tiền). |

---

## 3. Tối Ưu Hóa Truy Vấn (SQLite Indexes) & Đảm Bảo Toàn Vẹn Dữ Liệu

### 3.1. 6 Chỉ mục (Indexes) triển khai từ Schema Version 3
| Tên Index | Bảng & Cột áp dụng | Tác dụng tối ưu |
| :--- | :--- | :--- |
| `idx_proofs_status` | `proofs (status)` | Tăng tốc tải danh sách minh chứng chờ duyệt (`pending`) ở `AdminReviewScreen`. |
| `idx_proofs_challenge_id` | `proofs (challengeId)` | Tăng tốc liên kết & thống kê số lượt hoàn thành theo thử thách. |
| `idx_fund_tx_type_created` | `fund_transactions (type, createdAt DESC)` | Tăng tốc lọc Thu/Chi, sắp xếp lịch sử Sổ Quỹ và tính Tổng Thu / Tổng Chi. |
| `idx_fund_tx_proof_id` | `fund_transactions (proofId)` | Tăng tốc kiểm tra chống cộng trùng tiền Thu cho cùng 1 minh chứng. |
| `idx_fund_tx_category` | `fund_transactions (category)` | Tăng tốc tổng hợp tỷ trọng đóng góp theo danh mục ở biểu đồ tròn `AnalyticsScreen`. |
| `idx_users_email` | `users (email)` | Tăng tốc truy vấn xác thực đăng nhập tài khoản. |

### 3.2. Các cơ chế bảo toàn dữ liệu tài chính (Data Integrity)
1. **Ràng buộc khóa ngoại (`PRAGMA foreign_keys = ON`)**: Kích hoạt ngay tại `onConfigure` khi mở kết nối SQLite.
2. **Giao dịch nguyên tử (`SQLite Transaction`)**: Quy trình Admin duyệt minh chứng (`approveProofAndCreditFund`) thực hiện kiểm tra trạng thái, chống cộng trùng `proofId`, cập nhật `proofs.status = 'approved'` và chèn bản ghi `thu` vào `fund_transactions` trong cùng một transaction — đảm bảo không bao giờ xảy ra tình trạng duyệt rồi nhưng chưa cộng tiền hoặc cộng tiền 2 lần.
3. **Cân đối số dư & kiểm soát chi**: Số dư quỹ được tính nhất quán theo công thức `Số dư = SUM(thu) - SUM(chi)`; màn hình `DisbursementFormScreen` chặn tuyệt đối các phiếu chi vượt quá số dư khả dụng.
4. **Sao lưu & Khôi phục JSON (`DataBackupService`)**: Hỗ trợ xuất toàn bộ 3 bảng nghiệp vụ ra tệp `.json` chuẩn hóa và khôi phục nguyên tử theo đúng thứ tự khóa ngoại (`challenges` → `proofs` → `fund_transactions`) bằng `ConflictAlgorithm.replace`.
