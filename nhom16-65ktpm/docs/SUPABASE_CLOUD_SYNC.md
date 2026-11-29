# ☁️ Thiết Kế Kiến Trúc Đồng Bộ Đám Mây Offline-First (SQLite ↔ Supabase)

> **Dự án:** GoodDeeds Fund — Ứng Dụng Quản Lý Thử Thách Việc Tốt & Quỹ Từ Thiện  
> **Nhóm thực hiện:** Nhóm 16 — Lớp 65KTPM  
> **Phụ trách CSDL & Cloud Sync:** Lê Anh Tuấn (MSSV: 2151060296)  
> **Liên kết Issue:** Issue #52 — Tối ưu hóa CSDL SQLite & Thiết kế đồng bộ Cloud Supabase

---

## 1. Bối cảnh & Mục tiêu kiến trúc

Ứng dụng **GoodDeeds Fund** vận hành trên đa nền tảng (**Android, iOS, Windows Desktop, Chrome Web**) với yêu cầu:
- Hoạt động **ổn định ngay cả khi không có Internet** (thành viên có thể xem sổ quỹ, chụp minh chứng việc tốt, hoặc thủ quỹ lập phiếu chi tại vùng cao/vùng thiếu sóng).
- Khi có kết nối mạng, dữ liệu từ nhiều thiết bị của các thành viên phải được **tổng hợp và đối soát minh bạch** trên cùng một cơ sở dữ liệu đám mây (**Supabase PostgreSQL + Supabase Storage**).

Giải pháp được lựa chọn là kiến trúc **Offline-First Synchronization (Local SQLite + Cloud Sync Adapter)**.

---

## 2. Sơ đồ Kiến trúc Tổng thể

```mermaid
flowchart LR
    subgraph Client["Ứng dụng Flutter (Android / iOS / Windows / Web)"]
        UI["UI Screens\n(Dashboard, FundLedger,\nDisbursementForm, AdminReview)"]
        Repo["FundRepository\n(Facade + fundUpdateVersion)"]
        SQLite["DatabaseHelper (SQLite v3)\n4 bảng + 6 Indexes\n(sqflite / FFI / Web Wasm)"]
        Sync["SupabaseSyncService\n(ICloudSyncAdapter +\nSupabaseRecordMapper)"]
        LocalImg["Local Storage\n(disbursement_receipts /\nproof_images)"]
    end

    subgraph Cloud["Supabase Cloud (Backend-as-a-Service)"]
        PG["PostgreSQL Database\n(users, challenges,\nproofs, fund_transactions)\n+ RLS + Unique Index"]
        Bucket["Supabase Storage Buckets\n• disbursement_receipts\n• proof_images"]
    end

    UI --> Repo
    Repo --> SQLite
    UI --> LocalImg
    SQLite <-->|"Đọc/Ghi cục bộ\n(Offline-First)"| Sync
    Sync -->|"Push/Pull JSON\n(snake_case UTC)"| PG
    LocalImg -->|"Upload chứng từ\n(<= 5 MB)"| Bucket
```

---

## 3. Luồng Đồng Bộ Hai Chiều (Push / Pull Sync Flow)

```mermaid
sequenceDiagram
    actor User as Thành viên / Thủ quỹ
    participant App as Flutter UI & FundRepository
    participant DB as SQLite Local (v3)
    participant Sync as SupabaseSyncService
    participant SB as Supabase (PostgreSQL + Storage)

    User->>App: Nộp minh chứng / Duyệt quỹ / Lập phiếu chi
    App->>DB: Ghi ngay vào SQLite transaction nguyên tử
    DB-->>App: Thành công (< 10ms, cập nhật UI tức thì)

    App->>Sync: Kích hoạt syncAll() / pushLocalChanges()
    alt Chưa cấu hình Supabase hoặc mất mạng
        Sync-->>App: CloudSyncStatus.notConfigured / offlineFallback
        Note over App,DB: Dữ liệu vẫn an toàn 100% trên SQLite cục bộ
    else Có kết nối mạng & cấu hình hợp lệ
        Sync->>SB: 1. Upsert bảng challenges
        Sync->>SB: 2. Upload ảnh vào Storage & Upsert bảng proofs
        Sync->>SB: 3. Upsert bảng fund_transactions (chống trùng proof_id)
        SB-->>Sync: HTTP 200 OK
        Sync-->>App: CloudSyncStatus.synced (thống kê số bản ghi)
    end
```

---

## 4. Tối ưu hóa CSDL Local (SQLite v3) & Ánh xạ PostgreSQL

### 4.1. Các SQLite Indexes đã triển khai (`DatabaseHelper` v3)
- `idx_proofs_status`: Tăng tốc tải danh sách minh chứng chờ duyệt trên `AdminReviewScreen`.
- `idx_proofs_challenge_id`: Tăng tốc liên kết minh chứng theo thử thách.
- `idx_fund_tx_type_created`: Tăng tốc Sổ Quỹ lọc Thu/Chi và sắp xếp thời gian mới nhất.
- `idx_fund_tx_proof_id`: Tăng tốc kiểm tra chống cộng trùng tiền Thu khi Admin duyệt minh chứng.
- `idx_fund_tx_category`: Tăng tốc tổng hợp biểu đồ phân bổ `AnalyticsScreen`.
- `idx_users_email`: Tăng tốc truy vấn xác thực tài khoản đăng nhập.

### 4.2. Ánh xạ Schema giữa SQLite và Supabase PostgreSQL
Chi tiết script khởi tạo nằm tại [`supabase_schema.sql`](./supabase_schema.sql).

| Bảng | SQLite (Local — `camelCase`) | Supabase PostgreSQL (`snake_case`) | Ràng buộc toàn vẹn chính |
| :--- | :--- | :--- | :--- |
| **Users** | `studentId`, `email`, `role` | `student_id`, `email`, `role` | `UNIQUE(student_id)`, `UNIQUE(email)` |
| **Challenges** | `rewardAmount`, `isActive` | `reward_amount`, `is_active` | `CHECK (reward_amount >= 1000)` |
| **Proofs** | `challengeId`, `submittedAt`, `rewardAmount` | `challenge_id`, `submitted_at`, `reward_amount` | `FOREIGN KEY (challenge_id)`, `CHECK (status IN (...))` |
| **Fund Transactions** | `proofId`, `proofImagePath`, `recipientOrSponsor`, `createdAt` | `proof_id`, `proof_image_path`, `recipient_or_sponsor`, `created_at` | `UNIQUE INDEX` trên `proof_id` khi `type = 'thu'` (chống cộng trùng) |

---

## 5. Thiết kế Supabase Storage Buckets

Thay vì chỉ lưu ảnh minh chứng và ảnh sao kê chuyển khoản trong bộ nhớ cục bộ của từng máy, kiến trúc Cloud đề xuất 2 bucket tách biệt:

1. **`disbursement_receipts`**: Lưu ảnh sao kê chuyển khoản / uỷ nhiệm chi khi Thủ quỹ giải ngân từ thiện.
2. **`proof_images`**: Lưu ảnh minh chứng hoàn thành thử thách của các thành viên.

* **Quy ước đường dẫn tệp (`SupabaseConfig.buildStorageObjectPath`)**: `<bucket>/<YYYY>/<MM>/<fileName>` (ví dụ: `disbursement_receipts/2026/11/receipt_VCB001_1764000000.jpg`).
* **Giới hạn & Bảo mật (RLS)**: Tối đa `5 MB/ảnh` (`image/jpeg`, `image/png`, `image/webp`); cho phép đọc công khai để minh bạch tài chính và chỉ cho phép tài khoản đã xác thực (`authenticated`) tải ảnh lên.

---

## 6. Chiến lược xử lý xung đột (Conflict Resolution)

1. **Chống trùng khóa chính (Idempotency)**: Sử dụng `ConflictAlgorithm.replace` ở SQLite và `ON CONFLICT (id) DO UPDATE` trên Supabase PostgreSQL.
2. **Chống cộng trùng tiền quỹ khi 2 Admin duyệt đồng thời**:
   - Tầng Local: SQLite `transaction` kiểm tra `proofId` + `status = 'pending'` trong `DatabaseHelper.approveProofAndCreditFund()`.
   - Tầng Cloud: Partial Unique Index `uq_fund_tx_income_proof_id` trên PostgreSQL đảm bảo 1 minh chứng chỉ có tối đa 1 giao dịch `thu`.
3. **Thứ tự đồng bộ khóa ngoại**: Luôn đẩy theo thứ tự `challenges` → `proofs` → `fund_transactions` để không bao giờ vi phạm ràng buộc `FOREIGN KEY`.

---

## 7. So sánh: Lưu trữ Thuần Cloud vs Kiến trúc Offline-First

| Tiêu chí | Lưu trữ Thuần Cloud (Online-Only) | Kiến trúc Offline-First (SQLite + Supabase) |
| :--- | :--- | :--- |
| **Khả năng dùng khi mất mạng** | Không thể xem sổ quỹ hay nộp minh chứng | Hoạt động đầy đủ 100% nhờ SQLite cục bộ |
| **Tốc độ phản hồi UI** | Phụ thuộc độ trễ mạng (200ms – 1500ms) | Tức thì (< 10ms đọc/ghi cục bộ) |
| **Tính minh bạch đa thiết bị** | Đồng bộ realtime tức thì | Đồng bộ tự động ngay khi có kết nối mạng |
| **Độ ổn định đa nền tảng** | Phụ thuộc SDK native dễ lỗi build Desktop/Web | SQLite FFI/Wasm ổn định trên cả Android, Windows, Web |
| **Độ phức tạp triển khai** | Thấp hơn | Trung bình (cần tầng Sync Adapter & cơ chế chống trùng) |

---

## 8. Hướng dẫn kích hoạt `supabase_flutter` cho giai đoạn Production

Khi dự án kết nối trực tiếp lên Supabase thật, chỉ cần thêm gói `supabase_flutter` vào `pubspec.yaml`, chạy script `docs/supabase_schema.sql` trên Supabase SQL Editor và truyền `remoteUpsertHandler` vào `SupabaseSyncService`:

```dart
final supabase = Supabase.instance.client;

final syncService = SupabaseSyncService(
  config: const SupabaseConfig(
    projectUrl: 'https://<project-ref>.supabase.co',
    anonKey: '<your-supabase-anon-key>',
  ),
  remoteUpsertHandler: (tableName, rows) async {
    await supabase.from(tableName).upsert(rows, onConflict: 'id');
  },
);

final result = await syncService.syncAll();
```
