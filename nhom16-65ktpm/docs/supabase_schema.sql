-- =============================================================================
-- GoodDeeds Fund — Supabase PostgreSQL Schema & Storage Buckets
-- Dự án: Ứng Dụng Quản Lý Thử Thách Việc Tốt & Quỹ Từ Thiện (Nhóm 16 - 65KTPM)
-- Mục đích: Chạy trực tiếp trên Supabase SQL Editor để khởi tạo Cloud Database
--           tương thích 100% với tầng ánh xạ SupabaseRecordMapper (Offline-First).
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. BẢNG USERS (Tài khoản thành viên & phân quyền Admin / Member)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.users (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    student_id TEXT NOT NULL UNIQUE,
    email TEXT NOT NULL UNIQUE,
    role TEXT NOT NULL CHECK (role IN ('admin', 'member')),
    avatar TEXT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_users_email ON public.users (email);

-- -----------------------------------------------------------------------------
-- 2. BẢNG CHALLENGES (Danh mục thử thách việc tốt)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.challenges (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    reward_amount NUMERIC(12, 2) NOT NULL CHECK (reward_amount >= 1000),
    category TEXT NOT NULL,
    icon TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 3. BẢNG PROOFS (Minh chứng hoàn thành thử thách chờ / đã kiểm duyệt)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.proofs (
    id TEXT PRIMARY KEY,
    challenge_id TEXT NOT NULL REFERENCES public.challenges(id) ON UPDATE CASCADE,
    challenge_title TEXT NOT NULL,
    member_name TEXT NOT NULL,
    image_path TEXT NOT NULL,
    ocr_extracted_text TEXT DEFAULT '',
    detected_time TEXT,
    submitted_at TIMESTAMPTZ NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('pending', 'approved', 'rejected')),
    reward_amount NUMERIC(12, 2) NOT NULL CHECK (reward_amount > 0),
    note TEXT DEFAULT '',
    admin_feedback TEXT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_proofs_status ON public.proofs (status);
CREATE INDEX IF NOT EXISTS idx_proofs_challenge_id ON public.proofs (challenge_id);

-- -----------------------------------------------------------------------------
-- 4. BẢNG FUND_TRANSACTIONS (Sổ Quỹ Thu - Chi minh bạch)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.fund_transactions (
    id TEXT PRIMARY KEY,
    proof_id TEXT REFERENCES public.proofs(id) ON UPDATE CASCADE,
    type TEXT NOT NULL CHECK (type IN ('thu', 'chi')),
    amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    title TEXT NOT NULL,
    category TEXT NOT NULL,
    proof_image_path TEXT,
    note TEXT DEFAULT '',
    recipient_or_sponsor TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Chống cộng trùng tiền Thu cho cùng một minh chứng ngay ở tầng CSDL PostgreSQL
CREATE UNIQUE INDEX IF NOT EXISTS uq_fund_tx_income_proof_id
    ON public.fund_transactions (proof_id)
    WHERE proof_id IS NOT NULL AND type = 'thu';

CREATE INDEX IF NOT EXISTS idx_fund_tx_type_created
    ON public.fund_transactions (type, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_fund_tx_category
    ON public.fund_transactions (category);

-- -----------------------------------------------------------------------------
-- 5. VIEW TỔNG HỢP SỐ DƯ QUỸ (Phục vụ Dashboard & Báo cáo minh bạch)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW public.fund_balance_summary AS
SELECT
    COALESCE(SUM(CASE WHEN type = 'thu' THEN amount ELSE 0 END), 0) AS total_income,
    COALESCE(SUM(CASE WHEN type = 'chi' THEN amount ELSE 0 END), 0) AS total_expense,
    COALESCE(SUM(CASE WHEN type = 'thu' THEN amount ELSE -amount END), 0) AS current_balance,
    COUNT(*) AS total_transactions
FROM public.fund_transactions;

-- -----------------------------------------------------------------------------
-- 6. ROW LEVEL SECURITY (RLS) — Bảo vệ dữ liệu quỹ công khai minh bạch
-- -----------------------------------------------------------------------------
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.challenges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.proofs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.fund_transactions ENABLE ROW LEVEL SECURITY;

-- Cho phép ứng dụng di động / web đồng bộ Offline-First hai chiều qua Anon Key
DROP POLICY IF EXISTS "Public read challenges" ON public.challenges;
CREATE POLICY "Public full access challenges" ON public.challenges
    FOR ALL USING (TRUE) WITH CHECK (TRUE);

DROP POLICY IF EXISTS "Public read proofs" ON public.proofs;
DROP POLICY IF EXISTS "Authenticated upsert proofs" ON public.proofs;
CREATE POLICY "Public full access proofs" ON public.proofs
    FOR ALL USING (TRUE) WITH CHECK (TRUE);

DROP POLICY IF EXISTS "Public read fund_transactions" ON public.fund_transactions;
DROP POLICY IF EXISTS "Authenticated upsert fund_transactions" ON public.fund_transactions;
CREATE POLICY "Public full access fund_transactions" ON public.fund_transactions
    FOR ALL USING (TRUE) WITH CHECK (TRUE);

CREATE POLICY "Public full access users" ON public.users
    FOR ALL USING (TRUE) WITH CHECK (TRUE);

-- -----------------------------------------------------------------------------
-- 7. SUPABASE STORAGE BUCKETS (Lưu trữ ảnh minh chứng & ảnh sao kê giải ngân)
-- -----------------------------------------------------------------------------
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
    (
        'disbursement_receipts',
        'disbursement_receipts',
        TRUE,
        5242880, -- Giới hạn tối đa 5 MB / ảnh sao kê
        ARRAY['image/jpeg', 'image/png', 'image/webp']
    ),
    (
        'proof_images',
        'proof_images',
        TRUE,
        5242880, -- Giới hạn tối đa 5 MB / ảnh minh chứng
        ARRAY['image/jpeg', 'image/png', 'image/webp']
    )
ON CONFLICT (id) DO NOTHING;

-- Chính sách truy cập Storage: đọc công khai để minh bạch quỹ, chỉ user đăng nhập mới được upload
CREATE POLICY "Public read receipt and proof images"
    ON storage.objects FOR SELECT
    USING (bucket_id IN ('disbursement_receipts', 'proof_images'));

CREATE POLICY "Authenticated upload receipt and proof images"
    ON storage.objects FOR INSERT
    WITH CHECK (
        bucket_id IN ('disbursement_receipts', 'proof_images')
        AND auth.role() = 'authenticated'
    );
