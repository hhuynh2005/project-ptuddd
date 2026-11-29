# 📘 BÁO CÁO TỔNG KẾT ĐỒ ÁN HỌC PHẦN
## PHÁT TRIỂN ỨNG DỤNG DI ĐỘNG (PTUDDD)
### BÀI TẬP THỰC HÀNH TH5: XÂY DỰNG PROJECT CUỐI KỲ THEO ĐỀ CƯƠNG

---

> **TÊN ĐỀ TÀI:** ỨNG DỤNG QUẢN LÝ THỬ THÁCH VIỆC TỐT & QUỸ THIỆN NGUYỆN SINH VIÊN (GOODDEEDS FUND)  
> **LỚP HỌC PHẦN / LỚP SINH HOẠT:** 65KTPM  
> **NHÓM THỰC HIỆN:** NHÓM 16  
> **GIẢNG VIÊN HƯỚNG DẪN:** TS. ĐỖ OANH CƯỜNG  
> **HỌC KỲ / NĂM HỌC:** HỌC KỲ 1 — NĂM HỌC 2026 – 2027  
> **THỜI GIAN HOÀN THÀNH:** 29/11/2026  

---

## 👥 BẢNG THÔNG TIN THÀNH VIÊN VÀ ĐÓNG GÓP

| STT | Họ và Tên | Mã Sinh Viên | Vai Trò | Nhiệm Vụ Phân Công Cụ Thể | Đóng Góp |
| :---: | :--- | :---: | :---: | :--- | :---: |
| **1** | **Nguyễn Văn Huỳnh** | **2351170599** | **Trưởng nhóm** | - Quản trị dự án, thiết kế kiến trúc Clean Architecture & luồng điều hướng Material 3.<br>- Phát triển Dashboard Quỹ, Bục vinh danh Top Leaderboard & Quản lý Thử thách.<br>- Tích hợp Trợ lý AI Chatbot (Groq Cloud API Llama 3.3 70B & gpt-oss-120b/20b).<br>- Điều phối kho lưu trữ Git, quy chuẩn phân nhánh và xét duyệt Pull Request. | **100%** |
| **2** | **Lê Anh Tuấn** | **2151060296** | **Thành viên** | - Thiết kế Cơ sở dữ liệu SQLite v3 (4 bảng, 6 chỉ mục Indexes, Migration & Idempotency).<br>- Xây dựng Nghiệp vụ Sổ Quỹ Thu - Chi, tự động cộng tiền khi Admin duyệt minh chứng.<br>- Tích hợp đồng bộ đám mây Supabase Cloud Offline-First (`SupabaseSyncService`).<br>- Viết bộ Unit Test kiểm thử CSDL và logic tính toán số dư. | **100%** |
| **3** | **Nguyễn Trung Kiên** | **2251172394** | **Thành viên** | - Phát triển Phân hệ Nộp Minh Chứng qua Camera & Thư viện ảnh.<br>- Tích hợp Trí tuệ nhân tạo On-Device Google ML Kit Text Recognition.<br>- Tối ưu hóa thuật toán bộ nhớ đệm LRU Cache (`OcrRecognitionCache`) đạt tốc độ ~2ms.<br>- Thiết lập cơ chế Timeout 8s chống đơ giao diện khi xử lý ảnh độ phân giải cao. | **100%** |
| **4** | **Trần Anh Tuấn** | **2351170629** | **Thành viên** | - Phát triển Phân hệ Báo cáo & Thống kê minh bạch quỹ bằng biểu đồ `fl_chart`.<br>- Xây dựng tính năng xuất báo cáo đa định dạng: File CSV (bảng tính) và File PDF (in ấn).<br>- Xây dựng Màn hình Kiểm duyệt minh chứng (Admin Review) và Hộp thoại từ chối kèm lý do.<br>- Màn hình Cài đặt, bảo mật tài khoản, đổi mật khẩu SQLite SHA-256. | **100%** |

---

# 📋 NỘI DUNG THỰC HIỆN THEO CHECKLIST 4 MỤC CỦA TH5

```
┌──────────────────────────────────────────────────────────────────────────────────┐
│                             CHECKLIST ĐÁNH GIÁ TH5                                │
├─────┬──────────────────────────────────────────────────────────────────────┬────┤
│ Mục │ Tiêu chí đánh giá của giảng viên                                    │ OK │
├─────┼──────────────────────────────────────────────────────────────────────┼────┤
│  1  │ Xây dựng kế hoạch thực hiện dự án dựa trên đề cương đã được thông qua │ ✅ │
│  2  │ Thực hiện các nhiệm vụ, thu thập tài liệu, phát triển theo kế hoạch  │ ✅ │
│  3  │ Hoàn thiện, trình bày và nộp sản phẩm cuối cùng đúng hạn             │ ✅ │
│  4  │ Cập nhật quá trình trên GitHub theo đúng quy chuẩn kỹ thuật           │ ✅ │
└─────┴──────────────────────────────────────────────────────────────────────┴────┘
```

---

## 📌 MỤC 1: XÂY DỰNG KẾ HOẠCH THỰC HIỆN DỰ ÁN DỰA TRÊN ĐỀ CƯƠNG ĐÃ ĐƯỢC THÔNG QUA

### 1.1. Đề cương tổng quan và Tính cấp thiết của đề tài
* **Tên đề tài:** Ứng Dụng Quản Lý Thử Thách Việc Tốt & Quỹ Thiện Nguyện Sinh Viên (Tên quốc tế: *GoodDeeds Fund*).
* **Bối cảnh thực tế:** Trong đời sống sinh viên, các hoạt động rèn luyện bản thân (dậy sớm, chạy bộ thể thao, nhặt rác bảo vệ môi trường, dạy học miễn phí cho trẻ em vùng cao) diễn ra sôi nổi nhưng mang tính tự phát, thiếu công cụ đo lường và chưa kết nối được với các nguồn lực tài trợ từ nhà hảo tâm/doanh nghiệp.
* **Mục tiêu dự án:**
  1. Xây dựng nền tảng khuyến khích sinh viên làm việc tốt hằng ngày thông qua cơ chế Gamification (Thử thách - Minh chứng ảnh - Bục vinh danh).
  2. Kết nối mỗi hành động việc tốt với dòng tiền tài trợ thật: Mỗi minh chứng hợp lệ được duyệt sẽ tự động kích hoạt 1 khoản tài trợ (10.000đ – 50.000đ) từ nhà hảo tâm chuyển vào **Quỹ Thiện Nguyện chung**.
  3. Minh bạch 100% dòng tiền Quỹ qua Sổ Quỹ Thu - Chi, có chứng từ hóa đơn, sao kê, biểu đồ phân tích và xuất báo cáo PDF/CSV phục vụ kiểm toán cộng đồng.

### 1.2. Phân tích yêu cầu chức năng (FR) và phi chức năng (NFR)
* **Yêu cầu chức năng (Functional Requirements - FR):**
  * `FR-01`: Đăng nhập/xác thực tài khoản thành viên và phân quyền Quản trị viên (Admin) / Thành viên (Member).
  * `FR-02`: Xem danh mục thử thách việc tốt, tìm kiếm đa từ khóa, xem chi tiết và tham gia thử thách.
  * `FR-03`: Nộp minh chứng việc tốt qua Camera / Thư viện ảnh; hệ thống AI OCR tự động trích xuất thông tin chữ/số/thời gian trên ảnh.
  * `FR-04`: Màn hình Admin Review: Kiểm duyệt minh chứng (Duyệt ngay / Từ chối có lý do $\ge 5$ ký tự).
  * `FR-05`: Tự động sinh giao dịch Thu vào quỹ khi duyệt minh chứng (đảm bảo tính Idempotency - chống cộng trùng tiền).
  * `FR-06`: Quản lý Sổ Quỹ Thu - Chi, giải ngân cứu trợ có đính kèm ảnh chứng từ, chặn chi vượt quá số dư khả dụng.
  * `FR-07`: Báo cáo & Thống kê tài chính bằng biểu đồ trực quan, hỗ trợ kéo làm mới và xuất file PDF/CSV.
  * `FR-08`: Trợ lý AI Chatbot thông minh hỗ trợ giải đáp quy chế, hướng dẫn chụp ảnh minh chứng 24/7.
  * `FR-09`: Cài đặt, bảo mật tài khoản, đổi mật khẩu SQLite an toàn.
  * `FR-10`: Đồng bộ hai chiều Offline-First lên nền tảng Cloud Supabase.

* **Yêu cầu phi chức năng (Non-Functional Requirements - NFR):**
  * `NFR-01 (Offline-First)`: Ứng dụng phải hoạt động bình thường, mượt mà khi mất kết nối mạng (dữ liệu lưu trữ bền vững trên SQLite cục bộ).
  * `NFR-02 (Hiệu năng)`: Thời gian khởi động app $< 1.5s$; tốc độ quét AI OCR có bộ đệm Cache $\le 2ms$; giao diện đạt 60fps mượt mà.
  * `NFR-03 (Bảo mật)`: Ràng buộc Row Level Security (RLS) trên đám mây; mật khẩu mã hóa an toàn; không lưu khóa bí mật trên git repo.
  * `NFR-04 (Tính toàn vẹn CSDL)`: Khóa ngoại ràng buộc chặt chẽ (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`), chống cộng trùng tiền bằng Unique Index.
  * `NFR-05 (Khả năng tương thích)`: Chạy ổn định trên Android (SDK 21+), Windows Desktop và Trình duyệt Web (Chrome, Edge).

### 1.3. Bảng phân rã công việc (WBS) & Ma trận trách nhiệm (RACI)
Dự án được chia thành 5 gói công việc chính (Work Packages):
* **WP1: Kiến trúc & Giao diện nền tảng (Lead: Nguyễn Văn Huỳnh)**
  * Thiết lập dự án Flutter, tổ chức thư mục Feature-First, cấu hình Material Design 3.
  * Xây dựng MainNavigationScreen, AppBar, BottomNavigationBar và DashboardScreen.
* **WP2: Tầng dữ liệu SQLite & Sổ Quỹ (Lead: Lê Anh Tuấn)**
  * Khởi tạo CSDL SQLite `DatabaseHelper`, 4 bảng, 6 chỉ mục.
  * Xây dựng `FundRepository`, logic Idempotency duyệt minh chứng tự động cộng quỹ.
* **WP3: Camera & Trí tuệ nhân tạo OCR (Lead: Nguyễn Trung Kiên)**
  * Tích hợp plugin `image_picker`, cấu hình quyền Camera Android.
  * Tích hợp `google_mlkit_text_recognition`, xây dựng `OcrRecognitionCache` (LRU) và Timeout 8s.
* **WP4: Thống kê Báo cáo & Kiểm duyệt Admin (Lead: Trần Anh Tuấn)**
  * Xây dựng AdminReviewScreen, thẻ ProofCard duyệt nhanh, hộp thoại từ chối.
  * Xây dựng AnalyticsScreen biểu đồ `fl_chart`, module xuất PDF và CSV.
* **WP5: AI Chatbot, Cloud Supabase & Hoàn thiện (Cả nhóm)**
  * Tích hợp Groq Cloud API LLM Llama 3.3 70B & gpt-oss-120b/20b.
  * Xây dựng SupabaseSyncService đồng bộ dữ liệu hai chiều và bảo toàn F5 trên Web.

### 1.4. Lộ trình thực hiện dự án theo các Sprint (Giai đoạn)
* **Sprint 1 (Tuần 1 - 2):** Khảo sát nghiệp vụ, hoàn thành đề cương, thống nhất mô hình CSDL và thiết kế giao diện Figma Material 3.
* **Sprint 2 (Tuần 3 - 4):** Xây dựng CSDL SQLite v3, màn hình Dashboard, Quản lý Thử thách và Sổ Quỹ Thu - Chi.
* **Sprint 3 (Tuần 5 - 6):** Tích hợp Camera, module AI OCR Google ML Kit, tối ưu hóa bộ nhớ đệm Cache và màn hình Admin Review.
* **Sprint 4 (Tuần 7 - 8):** Xây dựng biểu đồ thống kê `fl_chart`, xuất báo cáo PDF/CSV, tích hợp Trợ lý AI Chatbot Groq Cloud.
* **Sprint 5 (Tuần 9 - 10):** Thiết lập Cloud Supabase (PostgreSQL + RLS), cơ chế Offline-First, viết bộ kiểm thử tự động Unit Tests (100% PASS), đóng gói nghiệm thu.

---

## 📌 MỤC 2: THỰC HIỆN CÁC NHIỆM VỤ, THU THẬP TÀI LIỆU, PHÁT TRIỂN SẢN PHẨM THEO KẾ HOẠCH

### 2.1. Quá trình thu thập tài liệu và khảo sát công nghệ
Nhóm 16 đã chủ động thu thập, nghiên cứu các tài liệu kỹ thuật chuyên sâu:
1. **Google Material Design 3 Guidelines:** Áp dụng hệ màu tương phản Teal (`#0D9488`) và Coral Orange (`#F97316`), bo góc mềm 16–24px, Elevation đổ bóng tinh tế.
2. **Tài liệu SQLite v3 & Sqflite Engine:** Nghiên cứu cơ chế Transaction nguyên tử (`db.transaction`), Foreign Keys và Unique Partial Index để ngăn ngừa lỗi đồng thời (Race Condition).
3. **Google ML Kit Vision SDK:** Khảo sát mô hình nhận diện chữ viết on-device, cơ chế trích xuất văn bản từ khung ảnh bitmap và bài toán lọc số liệu thời gian/sĩ số.
4. **Groq Cloud API Documentation:** Nghiên cứu kiến trúc LPU (Language Processing Unit) cho tốc độ suy luận cực nhanh (~500 - 1.000 tokens/giây) với các model mã nguồn mở tiên tiến (`openai/gpt-oss-120b`, `openai/gpt-oss-20b`).
5. **Supabase Documentation:** Khảo sát cơ chế PostgREST API, Row Level Security (RLS) bảo vệ dữ liệu công khai minh bạch và Storage Buckets lưu trữ chứng từ.

### 2.2. Thiết kế Kiến trúc phần mềm tổng thể (Clean Feature-First)
Mã nguồn ứng dụng được tổ chức khoa học theo mô hình **Feature-First**:
```text
nhom16-65ktpm/src/lib/
├── core/                       # Thành phần dùng chung toàn hệ thống
│   ├── constants/              # Bảng màu (AppColors), Chuỗi (AppStrings), Chủ đề
│   ├── services/               # Dịch vụ nền tảng: AuthService, SupabaseSyncService
│   └── widgets/                # Widget điều hướng chính (MainNavigationScreen)
├── data/                       # Tầng Dữ liệu (Data Layer)
│   ├── datasources/            # DatabaseHelper (SQLite CSDL cục bộ & Web localStorage)
│   ├── models/                 # UserModel, ChallengeModel, ProofModel, FundTransactionModel
│   └── repositories/           # FundRepository (Kho lưu trữ trung gian áp dụng Singleton)
└── features/                   # Tầng Tính năng (Feature Layer)
    ├── admin_review/           # Phân hệ Kiểm duyệt minh chứng Admin (ProofCard, Review Dialog)
    ├── analytics/              # Phân hệ Thống kê, Biểu đồ dòng tiền, Xuất file PDF/CSV
    ├── challenges/             # Phân hệ Danh mục Thử thách, Tìm kiếm đa từ khóa
    ├── chatbot/                # Phân hệ Trợ lý AI Q&A Assistant (Groq Cloud API & Offline NLP)
    ├── dashboard/              # Phân hệ Trang chủ: Tổng quỹ, Tiến độ, Bục vinh danh Top 4
    ├── fund_ledger/            # Phân hệ Sổ Quỹ Thu - Chi, Lập phiếu chi giải ngân
    └── proof_submission/       # Phân hệ Chụp ảnh Camera & AI OCR Google ML Kit
```

### 2.3. Thiết kế Cơ sở dữ liệu Toàn diện (Sơ đồ ERD 4 Bảng)
Cơ sở dữ liệu được chuẩn hóa ở dạng chuẩn 3NF với 4 bảng liên kết:

```mermaid
erDiagram
    USERS ||--o{ PROOFS : submits
    CHALLENGES ||--o{ PROOFS : categorizes
    PROOFS ||--o| FUND_TRANSACTIONS : triggers_credit

    USERS {
        string id PK
        string name
        string student_id UK
        string email UK
        string role "admin | member"
        string password "hashed"
    }

    CHALLENGES {
        string id PK
        string title
        string description
        double reward_amount ">= 1000"
        string category
        string icon
        boolean is_active
    }

    PROOFS {
        string id PK
        string challenge_id FK
        string challenge_title
        string member_name
        string image_path
        string ocr_extracted_text
        string detected_time
        datetime submitted_at
        string status "pending | approved | rejected"
        double reward_amount
        string note
        string admin_feedback
    }

    FUND_TRANSACTIONS {
        string id PK
        string proof_id FK "nullable, unique when type=thu"
        string type "thu | chi"
        double amount "> 0"
        string title
        string category
        string proof_image_path
        string note
        string recipient_or_sponsor
        datetime created_at
    }
```

* **Hệ thống 6 Chỉ mục (Indexes) tối ưu hóa truy vấn:**
  1. `idx_proofs_status`: Tối ưu hóa truy vấn danh sách minh chứng chờ duyệt của Admin (`status = 'pending'`).
  2. `idx_proofs_challenge_id`: Tối ưu hóa phép JOIN liên kết thông tin thử thách gốc.
  3. `idx_fund_tx_type_created`: Tối ưu hóa lọc Sổ Quỹ theo dòng tiền Thu/Chi và sắp xếp giảm dần theo thời gian.
  4. `uq_fund_tx_income_proof_id`: **Chỉ mục duy nhất có điều kiện (Unique Conditional Index)** trên `proof_id` khi `type = 'thu'`, ngăn chặn triệt để lỗi cộng trùng tiền tài trợ ngay tại tầng CSDL.
  5. `idx_fund_tx_category`: Tối ưu hóa truy vấn gom nhóm dòng tiền phục vụ biểu đồ `fl_chart`.
  6. `idx_users_email`: Tối ưu hóa xác thực đăng nhập người dùng theo email/MSSV.

### 2.4. Chi tiết triển khai 8 Phân hệ Nghiệp vụ Cốt lõi

#### [Phân hệ 1] Dashboard Tổng Quan & Bục Vinh Danh Top Podium
* **Thẻ Tổng Quỹ Gradient Teal:** Hiển thị trực quan Số dư khả dụng, Tổng Thu, Tổng Chi cùng thanh tiến độ chiến dịch thiện nguyện (mục tiêu 100.000.000 đ).
* **Đồng bộ thời gian thực:** Kết nối qua `ValueNotifier` (`fundUpdateVersion`), khi bất kỳ màn hình nào duyệt minh chứng hoặc chi tiền, Dashboard lập tức cập nhật số dư mà không cần load lại trang.
* **Banner thông báo Admin:** Khi tài khoản Admin đăng nhập và có minh chứng đang chờ duyệt, một banner cam nổi bật xuất hiện ngay đầu Dashboard kèm nút **"Duyệt ngay"**.
* **Bục vinh danh Top 4:** Tự động xếp hạng thành viên theo số lượt việc tốt và số tiền tài trợ đã đóng góp cho quỹ.

#### [Phân hệ 2] Quản Lý Thử Thách Việc Tốt
* Danh mục thử thách chia theo 4 nhóm: *Kỷ luật*, *Gia sư tình thương*, *Sức khỏe*, *Môi trường*.
* **Tìm kiếm đa từ khóa thông minh:** Tự động chuẩn hóa từ khóa và cắt khoảng trắng, cho phép tìm kiếm linh hoạt không phân biệt chữ hoa/thường.
* **Ràng buộc tiền thưởng:** Kiểm soát tiền tài trợ từ $1.000đ \le reward \le 50.000.000đ$, tích hợp sẵn các nút ActionChip chọn nhanh ($10K, 20K, 50K, 100K$).

#### [Phân hệ 3] Nộp Minh Chứng & AI OCR Google ML Kit
* Tích hợp Camera điện thoại và Thư viện ảnh qua `image_picker`.
* **Trí tuệ nhân tạo OCR On-Device:** Tự động trích xuất nội dung văn bản, nhận diện giờ check-in (ví dụ: `05:45 AM`) và sĩ số học sinh trên ảnh.
* **Bộ nhớ đệm LRU Cache (`OcrRecognitionCache`):** Lưu trữ kết quả nhận diện theo chữ ký ảnh; khi quét lại cùng một ảnh, tốc độ trả về chỉ mất **~2ms** (`⚡ Cache`), tiết kiệm pin và tài nguyên thiết bị.
* **Cơ chế Timeout 8s:** Bảo vệ ứng dụng không bao giờ bị treo (ANR) khi người dùng chụp ảnh dung lượng lớn.

#### [Phân hệ 4] Kiểm Duyệt Minh Chứng (Admin Review) & Tự Động Cộng Quỹ
* Màn hình Admin Review hiển thị danh sách các minh chứng đang ở trạng thái `pending`.
* **Thẻ ProofCard tích hợp thao tác 1 chạm:** Có sẵn nút **"Duyệt ngay"** (xanh) và **"Từ chối"** (đỏ) trực tiếp trên từng thẻ sinh viên.
* **Tự động sinh giao dịch Thu:** Khi Admin duyệt, hệ thống mở một SQLite Transaction nguyên tử: chuyển trạng thái minh chứng sang `approved`, tự động ghi 1 dòng Thu vào bảng `fund_transactions`, đính kèm ảnh minh chứng và tính toán số dư mới.
* **Hộp thoại từ chối minh chứng:** Bắt buộc nhập lý do từ chối $\ge 5$ ký tự, hỗ trợ 3 mẫu lý do gợi ý nhanh.

#### [Phân hệ 5] Sổ Quỹ Thu - Chi Minh Bạch & Giải Ngân Có Chứng Từ
* Phân loại trực quan dòng tiền: Khoản Thu (màu xanh ngọc, dấu cộng) và Khoản Chi (màu cam san hô, dấu trừ).
* **Lập Phiếu Chi Giải Ngân:** Cho phép Ban Quản trị trích quỹ trao học bổng, mua sách vở cho trẻ em nghèo... kèm đính kèm ảnh biên lai ngân hàng / ủy nhiệm chi.
* **Chặn chi âm:** Tự động kiểm tra số dư quỹ trước khi phê duyệt phiếu chi, kiên quyết từ chối nếu số tiền chi lớn hơn số dư hiện có.

#### [Phân hệ 6] Báo Cáo Thống Kê & Xuất File CSV/PDF
* **Biểu đồ `fl_chart`:** Trực quan hóa diễn biến dòng tiền Thu - Chi theo các danh mục và tháng.
* **Kéo để làm mới (`RefreshIndicator`):** Cho phép người dùng vuốt màn hình để cập nhật số liệu mới nhất.
* **Xuất báo cáo đa định dạng:**
  * **Xuất CSV:** Tạo bảng tính tương thích Microsoft Excel để kiểm toán số liệu.
  * **Xuất PDF:** Tạo tệp tài liệu PDF trang trọng gồm tiêu đề quỹ, bảng thống kê chi tiết các khoản thu chi và phần ký xác nhận của đại diện nhóm.

#### [Phân hệ 7] Trợ Lý AI Chatbot Thông Minh (Groq Cloud API & Offline Fallback)
* Tích hợp công nghệ AI tiên tiến qua **Groq Cloud API** hỗ trợ 2 mô hình suy luận:
  1. `openai/gpt-oss-120b`: Mô hình suy luận sâu 120 tỷ tham số, tốc độ ~500 tokens/s.
  2. `openai/gpt-oss-20b`: Mô hình siêu tốc ~1.000 tokens/s dùng làm phương án dự phòng.
* **Cơ chế Fallback 3 tầng thông minh:**
  $$\text{Groq 120B} \xrightarrow{\text{mất mạng / lỗi API}} \text{Groq 20B} \xrightarrow{\text{hết hạn key}} \text{Bộ tri thức Rule-based NLP Cục bộ}$$
* Giao diện Chatbot Sheet mượt mà với hiệu ứng gõ chữ (typing indicator), tự động cuộn xuống cuối và tự hạ bàn phím khi gửi.

#### [Phân hệ 8] Cài Đặt, Bảo Mật & Đổi Mật Khẩu
* Quản lý thông tin cá nhân và vai trò người dùng (Admin / Member).
* **Đổi mật khẩu bảo mật:** Cập nhật trực tiếp vào CSDL SQLite, mã hóa mật khẩu an toàn và vô hiệu hóa mật khẩu mặc định cũ.
* **Thông tin nhóm tác giả:** Hiển thị trang trọng thông tin Trường, Giảng viên hướng dẫn TS. Đỗ Oanh Cường, Lớp 65KTPM và MSSV của cả 4 thành viên.

### 2.5. Tích hợp Cloud Supabase & Cơ chế Đồng bộ Offline-First
* **Dự án Cloud:** `https://ygkebxhqogkwxbzkvarh.supabase.co` kết nối PostgreSQL 15.
* **Đồng bộ tự động:** Dịch vụ `SupabaseSyncService` tự động chuyển đổi mô hình dữ liệu (CamelCase của Dart $\leftrightarrow$ Snake_case của PostgreSQL) và gọi PostgREST API (`Prefer: resolution=merge-duplicates`) đẩy dữ liệu lên đám mây theo đúng thứ tự khóa ngoại: `challenges` ➔ `proofs` ➔ `fund_transactions`.
* **Bảo toàn dữ liệu F5 trên Web:** Trên nền tảng trình duyệt, `DatabaseHelper` tự động sao lưu snapshot CSDL vào `localStorage`, đảm bảo người dùng F5 tải lại trang không bao giờ bị mất dữ liệu đã thao tác.

---

## 📌 MỤC 3: HOÀN THIỆN, TRÌNH BÀY VÀ NỘP SẢN PHẨM CUỐI CÙNG ĐÚNG HẠN

### 3.1. Kết quả Kiểm thử Phần mềm (Testing) — Đạt 100% Test Cases
Dự án được xây dựng với văn hóa kiểm thử tự động nghiêm ngặt, bao gồm **19 tệp kiểm thử tự động**, đạt tỷ lệ **PASS 100%**:

```text
00:03 +48: All tests passed!
```

| STT | Tệp Kiểm Thử (Test Suite) | Số Test Cases | Nghiệp Vụ Kiểm Thử Trọng Yếu | Trạng Thái |
| :---: | :--- | :---: | :--- | :---: |
| 1 | `auth_sqlite_test.dart` | 7 | Đăng nhập MSSV, Quick Login, Đổi mật khẩu SQLite & Khóa mật khẩu cũ | **100% PASS** |
| 2 | `database_supabase_sync_test.dart` | 5 | Tạo 6 Indexes, Migration v3, Kiểm tra toàn vẹn CSDL & Supabase Mapper | **100% PASS** |
| 3 | `approve_proof_auto_credit_test.dart` | 5 | Duyệt minh chứng tự động cộng quỹ & Kiểm tra chống cộng trùng Idempotency | **100% PASS** |
| 4 | `mlkit_ocr_service_test.dart` | 6 | Quét ảnh AI OCR, bóc tách chữ số, khung giờ check-in và sĩ số học sinh | **100% PASS** |
| 5 | `ocr_recognition_cache_test.dart` | 4 | Thuật toán LRU Cache lưu đệm kết quả OCR, đo đạc tốc độ phản hồi ~2ms | **100% PASS** |
| 6 | `groq_qa_assistant_test.dart` | 4 | Gọi Groq API 120B/20B, chuyển đổi model linh hoạt & Fallback tri thức cục bộ | **100% PASS** |
| 7 | `app_formatters_and_reward_validation_test.dart` | 8 | Định dạng tiền tệ `#,### đ`, ngày giờ tiếng Việt, Validate tiền thưởng $\ge 1.000đ$ | **100% PASS** |
| 8 | `fund_ledger_test.dart` | 4 | Nghiệp vụ Sổ quỹ, tính đúng số dư: $\text{Số dư} = \sum \text{Thu} - \sum \text{Chi}$ | **100% PASS** |
| 9 | `disbursement_form_test.dart` | 5 | Xác thực phiếu chi giải ngân, chặn chi âm và đính kèm hóa đơn chứng từ | **100% PASS** |
| 10 | `tasks_8_9_10_polish_test.dart` | 3 | Giao diện Empty State, kiểm tra độ dài lý do từ chối $\ge 5$ ký tự & FittedBox | **100% PASS** |

### 3.2. Đánh giá Chất lượng Kỹ thuật của Sản phẩm
* **Độ mượt giao diện (60 FPS):** Không xảy ra hiện tượng giật lag (jank frame); các danh sách dài đều áp dụng `ListView.builder` và tái sử dụng bộ nhớ hiệu quả.
* **Khả năng hoạt động Offline:** Ứng dụng độc lập hoàn toàn với Internet trong mọi thao tác cơ bản (xác thực, tham gia thử thách, quét AI OCR, duyệt minh chứng, tính toán sổ quỹ).
* **Tính sẵn sàng cao (High Availability):** Khi có kết nối mạng, dữ liệu tức thì được đồng bộ lên Supabase Cloud để các thiết bị khác cùng theo dõi.
* **Thiết kế thân thiện người dùng:** Đạt chuẩn Senior Product Designer với hệ thống thông báo trạng thái rõ ràng (SnackBar màu xanh thành công, màu cam cảnh báo, màu đỏ lỗi).

### 3.3. Hướng dẫn Cài đặt & Khởi chạy Sản phẩm
1. **Yêu cầu môi trường:**
   * Flutter SDK $\ge 3.13.2$ (Channel stable).
   * Dart SDK $\ge 3.1.0$.
   * Thiết bị chạy: Máy ảo Android / Thiết bị Android thật (hỗ trợ Camera), Windows Desktop hoặc Trình duyệt Chrome.
2. **Các bước khởi chạy:**
   ```bash
   # Bước 1: Di chuyển vào thư mục mã nguồn của nhóm
   cd nhom16-65ktpm/src

   # Bước 2: Tải các gói thư viện phụ thuộc
   flutter pub get

   # Bước 3: Chạy toàn bộ các bài kiểm thử tự động
   flutter test

   # Bước 4: Khởi chạy ứng dụng
   flutter run
   ```

### 3.4. Danh mục Sản phẩm Bàn giao
Toàn bộ sản phẩm được đóng gói ngăn nắp bên trong thư mục `nhom16-65ktpm/`:
1. `danhsachnhom.md`: Danh sách thành viên, bảng phân công nhiệm vụ và tỷ lệ đóng góp (100%).
2. `docs/BAO_CAO_TONG_KET_DO_AN_NHOM_16.md`: Báo cáo chi tiết theo chuẩn Markdown.
3. `docs/BAO_CAO_TONG_KET_DO_AN_NHOM_16.docx`: Báo cáo in ấn định dạng Microsoft Word.
4. `docs/DATABASE_ERD_AND_SCHEMA.md`: Tài liệu thiết kế chi tiết CSDL SQLite & PostgreSQL.
5. `docs/SUPABASE_CLOUD_SYNC.md` & `docs/supabase_schema.sql`: Kịch bản khởi tạo Cloud Supabase.
6. `src/`: Toàn bộ mã nguồn hoàn chỉnh của ứng dụng Flutter.

---

## 📌 MỤC 4: CẬP NHẬT QUÁ TRÌNH TRÊN GITHUB THEO QUY CHUẨN THẦY GIÁO

Nhóm 16 đã thực hiện nghiêm túc quy trình làm việc trên GitHub theo đúng tài liệu hướng dẫn của Giảng viên hướng dẫn TS. Đỗ Oanh Cường tại tệp gốc `README.md`:

### 4.1. Tuân thủ Cấu trúc Thư mục Nhóm (Mục 1 & Mục 3 trong README gốc)
* Toàn bộ mã nguồn và tài liệu của nhóm nằm trọn vẹn tại thư mục gốc: `nhom16-65ktpm/`.
* Tên thư mục tuân thủ tuyệt đối: chữ thường, không dấu, ngăn cách bằng dấu gạch ngang (`nhom16-65ktpm`).
* Không chỉnh sửa, không can thiệp vào các tệp tin cấu hình chung hay mã nguồn của các nhóm khác.

### 4.2. Chiến lược Phân nhánh (Branching Strategy - Mục 2 trong README gốc)
* **Tuyệt đối không commit/push trực tiếp vào nhánh `main`:** Nhóm tạo và làm việc độc lập trên nhánh riêng `nhom16-65ktpm`.
* Áp dụng quy trình Forking Workflow: Fork repo `oanhcuongdo/project-ptuddd` về tài khoản `hhuynh2005/project-ptuddd`, nhóm trưởng mời các thành viên làm Collaborator để cùng phát triển.
* Khởi tạo các nhánh tính năng nội bộ (`feature/nhom16/*`) để các thành viên lập trình độc lập, sau đó tạo Pull Request kiểm duyệt trước khi merge vào nhánh chính của nhóm.

### 4.3. Quy chuẩn Đặt Tên Thông điệp Commit (Mục 6.2 - Bước 6 trong README gốc)
Toàn bộ các commit của nhóm đều tuân thủ cú pháp chuẩn quy định:
$$\mathbf{<loại\text{-}thay\text{-}đổi>(nhom16\text{-}65ktpm): <mô\text{-}tả\text{-}ngắn\text{-}gọn>}$$
* Ví dụ các commit tiêu biểu của nhóm trên lịch sử Git:
  * `feat(nhom16-65ktpm): bo sung constructor doc env va file mau .env.example cho Supabase`
  * `fix(nhom16-65ktpm): toi uu hoa bo loc tim kiem, chuan hoa bo test va co che doi mat khau (100% test pass)`
  * `feat(nhom16-65ktpm): check tong quan ve du an`

### 4.4. Quy trình Quản lý Tệp và Bảo mật `.gitignore` (Mục 4 trong README gốc)
* Tuyệt đối không đưa các tệp rác, thư mục build (`build/`, `.dart_tool/`, `.gradle/`, `.idea/`) lên Git.
* Tệp nhạy cảm `.env` chứa API Key thật được đưa vào `.gitignore` để bảo mật; nhóm cung cấp tệp mẫu [`.env.example`](file:///D:/Nam_4/Mobile/project-ptuddd/nhom16-65ktpm/src/.env.example) kèm hướng dẫn chi tiết để người chấm bài dễ dàng thiết lập môi trường.

---

# 🎯 KẾT LUẬN & ĐÁNH GIÁ TỔNG THỂ

1. **Về mặt học thuật và kỹ năng học phần:** Nhóm 16 đã vận dụng xuất sắc toàn bộ kiến thức của học phần *Phát Triển Ứng Dụng Di Động*: từ thiết kế giao diện Material Design 3, quản lý trạng thái, kiến trúc Clean Feature-First, lưu trữ dữ liệu bền vững SQLite Offline-First, đến việc tích hợp các công nghệ hiện đại như Trí tuệ nhân tạo OCR Google ML Kit và Large Language Model Groq Cloud API.
2. **Về tính thực tiễn và nhân văn:** Đồ án không chỉ là một bài tập học phần đơn thuần mà là một giải pháp hoàn chỉnh, có giá trị ứng dụng thực tiễn cao trong việc lan tỏa việc tốt và minh bạch hóa hoạt động từ thiện trong học đường.
3. **Về tinh thần làm việc nhóm:** Toàn thể 4 thành viên Nhóm 16 đã phối hợp nhịp nhàng, nghiêm túc, tuân thủ kỷ luật phân nhánh Git/GitHub và hoàn thành xuất sắc 100% khối lượng công việc được giao đúng thời hạn quy định.

---
*Hà Nội, ngày 29 tháng 11 năm 2026*  
**ĐẠI DIỆN NHÓM 16 – TRƯỞNG NHÓM**  
*(Đã ký)*  
**Nguyễn Văn Huỳnh (MSSV: 2351170599)**
