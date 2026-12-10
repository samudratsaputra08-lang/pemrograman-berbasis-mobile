-- ====================================================
-- PART 1: Database, Users, Settings, Accounts, Categories
-- ====================================================

-- Database: budgeta
-- CREATE DATABASE budgeta;

CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'users') THEN
        ALTER TABLE users ALTER COLUMN id TYPE TEXT USING id::text;
    END IF;

    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'user_settings') THEN
        ALTER TABLE user_settings ALTER COLUMN user_id TYPE TEXT USING user_id::text;
    END IF;

    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'accounts') THEN
        ALTER TABLE accounts ALTER COLUMN user_id TYPE TEXT USING user_id::text;
    END IF;

    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'categories') THEN
        ALTER TABLE categories ALTER COLUMN user_id TYPE TEXT USING user_id::text;
    END IF;

    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'transactions') THEN
        ALTER TABLE transactions ALTER COLUMN user_id TYPE TEXT USING user_id::text;
        ALTER TABLE transactions ALTER COLUMN account_id TYPE TEXT USING account_id::text;
        ALTER TABLE transactions ALTER COLUMN category_id TYPE TEXT USING category_id::text;
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    photo_path TEXT,
    address TEXT,
    bio TEXT,
    auth_method VARCHAR(50) NOT NULL DEFAULT 'email',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS user_settings (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    user_id TEXT NOT NULL UNIQUE,
    theme_mode VARCHAR(20) NOT NULL DEFAULT 'system',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS accounts (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    user_id TEXT NOT NULL,
    account_name VARCHAR(100) NOT NULL,
    account_type VARCHAR(50) NOT NULL DEFAULT 'cash',
    balance NUMERIC(12,2) NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS categories (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    user_id TEXT NOT NULL,
    name VARCHAR(100) NOT NULL,
    type VARCHAR(20) NOT NULL CHECK (type IN ('income', 'expense')),
    icon_code_point INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ====================================================
-- PART 2: Transactions, Export History, Index, Trigger
-- ====================================================

CREATE TABLE IF NOT EXISTS transactions (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    user_id TEXT NOT NULL,
    account_id TEXT,
    category_id TEXT,
    description VARCHAR(255) NOT NULL,
    amount NUMERIC(12,2) NOT NULL,
    type VARCHAR(20) NOT NULL CHECK (type IN ('income', 'expense')),
    transaction_date TIMESTAMP NOT NULL,
    note TEXT,
    icon_code_point INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS export_history (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    user_id TEXT NOT NULL,
    export_type VARCHAR(20) NOT NULL DEFAULT 'csv',
    file_name VARCHAR(255) NOT NULL,
    exported_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_transactions_user_date
    ON transactions(user_id, transaction_date DESC);

CREATE INDEX IF NOT EXISTS idx_transactions_category
    ON transactions(category_id);

CREATE INDEX IF NOT EXISTS idx_accounts_user
    ON accounts(user_id);

CREATE INDEX IF NOT EXISTS idx_categories_user_type
    ON categories(user_id, type);

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.table_constraints
        WHERE constraint_name = 'fk_user_settings_user' AND table_schema = 'public'
    ) THEN
        ALTER TABLE user_settings
        ADD CONSTRAINT fk_user_settings_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.table_constraints
        WHERE constraint_name = 'fk_accounts_user' AND table_schema = 'public'
    ) THEN
        ALTER TABLE accounts
        ADD CONSTRAINT fk_accounts_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.table_constraints
        WHERE constraint_name = 'fk_categories_user' AND table_schema = 'public'
    ) THEN
        ALTER TABLE categories
        ADD CONSTRAINT fk_categories_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.table_constraints
        WHERE constraint_name = 'fk_transactions_user' AND table_schema = 'public'
    ) THEN
        ALTER TABLE transactions
        ADD CONSTRAINT fk_transactions_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.table_constraints
        WHERE constraint_name = 'fk_transactions_account' AND table_schema = 'public'
    ) THEN
        ALTER TABLE transactions
        ADD CONSTRAINT fk_transactions_account
        FOREIGN KEY (account_id) REFERENCES accounts(id) ON DELETE SET NULL;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.table_constraints
        WHERE constraint_name = 'fk_transactions_category' AND table_schema = 'public'
    ) THEN
        ALTER TABLE transactions
        ADD CONSTRAINT fk_transactions_category
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.table_constraints
        WHERE constraint_name = 'fk_export_history_user' AND table_schema = 'public'
    ) THEN
        ALTER TABLE export_history
        ADD CONSTRAINT fk_export_history_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
    END IF;
END $$;

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_users_updated ON users;
CREATE TRIGGER trg_users_updated
BEFORE UPDATE ON users
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS trg_accounts_updated ON accounts;
CREATE TRIGGER trg_accounts_updated
BEFORE UPDATE ON accounts
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS trg_categories_updated ON categories;
CREATE TRIGGER trg_categories_updated
BEFORE UPDATE ON categories
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS trg_transactions_updated ON transactions;
CREATE TRIGGER trg_transactions_updated
BEFORE UPDATE ON transactions
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS trg_user_settings_updated ON user_settings;
CREATE TRIGGER trg_user_settings_updated
BEFORE UPDATE ON user_settings
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ====================================================
-- PART 3: Dummy Data (user, akun, kategori, ±30 transaksi)
-- ====================================================

INSERT INTO users (id, name, email, photo_path, address, bio, auth_method)
VALUES
    ('11111111-1111-1111-1111-111111111111', 'Budi Santoso', 'budi@email.com', '', 'Bandung', 'User demo Budgeta', 'email'),
    ('22222222-2222-2222-2222-222222222222', 'Sari Dewi', 'sari@email.com', '', 'Jakarta', 'User demo kedua', 'google')
ON CONFLICT (id) DO NOTHING;

INSERT INTO user_settings (user_id, theme_mode)
VALUES
    ('11111111-1111-1111-1111-111111111111', 'light'),
    ('22222222-2222-2222-2222-222222222222', 'dark')
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO accounts (id, user_id, account_name, account_type, balance)
VALUES
    ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '11111111-1111-1111-1111-111111111111', 'Cash', 'cash', 1500000),
    ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '11111111-1111-1111-1111-111111111111', 'Bank BCA', 'bank', 8000000),
    ('cccccccc-cccc-cccc-cccc-cccccccccccc', '22222222-2222-2222-2222-222222222222', 'Dompet Digital', 'digital', 1200000)
ON CONFLICT (id) DO NOTHING;

INSERT INTO categories (id, user_id, name, type, icon_code_point)
VALUES
    ('10000000-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', 'Gaji', 'income', 0xE8E5),
    ('10000000-0000-0000-0000-000000000002', '11111111-1111-1111-1111-111111111111', 'Bonus', 'income', 0xE8E5),
    ('10000000-0000-0000-0000-000000000003', '11111111-1111-1111-1111-111111111111', 'Makanan', 'expense', 0xE57A),
    ('10000000-0000-0000-0000-000000000004', '11111111-1111-1111-1111-111111111111', 'Transportasi', 'expense', 0xE532),
    ('10000000-0000-0000-0000-000000000005', '11111111-1111-1111-1111-111111111111', 'Tagihan', 'expense', 0xE8B8),
    ('10000000-0000-0000-0000-000000000006', '11111111-1111-1111-1111-111111111111', 'Hiburan', 'expense', 0xE02C)
ON CONFLICT (id) DO NOTHING;

INSERT INTO transactions (id, user_id, account_id, category_id, description, amount, type, transaction_date, note, icon_code_point)
VALUES
    ('90000000-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000001', 'Gaji Bulan Juni', 5000000, 'income', '2026-06-01 09:00:00', 'Gaji utama', 0xE8E5),
    ('90000000-0000-0000-0000-000000000002', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000003', 'Sarapan', 25000, 'expense', '2026-06-02 08:30:00', 'Kopi dan roti', 0xE57A),
    ('90000000-0000-0000-0000-000000000003', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000004', 'Transport ke kantor', 18000, 'expense', '2026-06-03 07:15:00', 'Ojek online', 0xE532),
    ('90000000-0000-0000-0000-000000000004', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000005', 'Tagihan listrik', 350000, 'expense', '2026-06-05 12:00:00', 'Bulanan', 0xE8B8),
    ('90000000-0000-0000-0000-000000000005', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000001', 'Bonus proyek', 1200000, 'income', '2026-06-06 15:00:00', 'Bonus', 0xE8E5),
    ('90000000-0000-0000-0000-000000000006', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000006', 'Nonton film', 80000, 'expense', '2026-06-07 20:00:00', 'Weekend', 0xE02C),
    ('90000000-0000-0000-0000-000000000007', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000003', 'Makan siang', 60000, 'expense', '2026-06-08 12:30:00', 'Restoran', 0xE57A),
    ('90000000-0000-0000-0000-000000000008', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000004', 'Beli bensin', 50000, 'expense', '2026-06-09 06:45:00', 'Motor', 0xE532),
    ('90000000-0000-0000-0000-000000000009', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000005', 'Tagihan internet', 250000, 'expense', '2026-06-10 09:00:00', 'Bulanan', 0xE8B8),
    ('90000000-0000-0000-0000-000000000010', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000001', 'Transfer dari teman', 300000, 'income', '2026-06-11 16:30:00', 'Pendapatan tambahan', 0xE8E5),
    ('90000000-0000-0000-0000-000000000011', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000003', 'Dinner', 90000, 'expense', '2026-06-12 19:00:00', 'Makan malam', 0xE57A),
    ('90000000-0000-0000-0000-000000000012', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000004', 'Parkir', 20000, 'expense', '2026-06-13 08:00:00', 'Kantor', 0xE532),
    ('90000000-0000-0000-0000-000000000013', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000006', 'Game online', 75000, 'expense', '2026-06-14 21:00:00', 'Langganan', 0xE02C),
    ('90000000-0000-0000-0000-000000000014', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000005', 'Tagihan air', 180000, 'expense', '2026-06-15 10:30:00', 'Bulanan', 0xE8B8),
    ('90000000-0000-0000-0000-000000000015', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000003', 'Belanja kebutuhan rumah', 140000, 'expense', '2026-06-16 11:00:00', 'Belanja', 0xE57A),
    ('90000000-0000-0000-0000-000000000016', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000001', 'Gaji tambahan', 900000, 'income', '2026-06-17 09:30:00', 'Tunjangan', 0xE8E5),
    ('90000000-0000-0000-0000-000000000017', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000004', 'Ojek pulang', 22000, 'expense', '2026-06-18 22:30:00', 'Transport', 0xE532),
    ('90000000-0000-0000-0000-000000000018', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000006', 'Beli tiket konser', 250000, 'expense', '2026-06-19 19:30:00', 'Hiburan', 0xE02C),
    ('90000000-0000-0000-0000-000000000019', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000003', 'Makan malam', 85000, 'expense', '2026-06-20 20:15:00', 'Restoran', 0xE57A),
    ('90000000-0000-0000-0000-000000000020', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000005', 'Tagihan telepon', 150000, 'expense', '2026-06-21 08:00:00', 'Bulanan', 0xE8B8),
    ('90000000-0000-0000-0000-000000000021', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000001', 'Pendapatan freelance', 700000, 'income', '2026-06-22 14:00:00', 'Freelance', 0xE8E5),
    ('90000000-0000-0000-0000-000000000022', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000004', 'Belanja bensin', 45000, 'expense', '2026-06-23 07:20:00', 'Transport', 0xE532),
    ('90000000-0000-0000-0000-000000000023', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000006', 'Streaming movie', 55000, 'expense', '2026-06-24 21:30:00', 'Hiburan', 0xE02C),
    ('90000000-0000-0000-0000-000000000024', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000003', 'Belanja bulanan', 180000, 'expense', '2026-06-25 10:10:00', 'Kebutuhan', 0xE57A),
    ('90000000-0000-0000-0000-000000000025', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000005', 'Tagihan gas', 120000, 'expense', '2026-06-26 11:45:00', 'Bulanan', 0xE8B8),
    ('90000000-0000-0000-0000-000000000026', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000001', 'Dividen', 400000, 'income', '2026-06-27 09:10:00', 'Investasi', 0xE8E5),
    ('90000000-0000-0000-0000-000000000027', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000004', 'Beli kuota', 100000, 'expense', '2026-06-28 08:00:00', 'Data', 0xE532),
    ('90000000-0000-0000-0000-000000000028', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000006', 'Main game', 65000, 'expense', '2026-06-29 22:00:00', 'Hiburan', 0xE02C),
    ('90000000-0000-0000-0000-000000000029', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '10000000-0000-0000-0000-000000000003', 'Belanja mingguan', 110000, 'expense', '2026-06-30 10:20:00', 'Kebutuhan', 0xE57A),
    ('90000000-0000-0000-0000-000000000030', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '10000000-0000-0000-0000-000000000001', 'Gaji bulanan', 5000000, 'income', '2026-07-01 09:00:00', 'Pendapatan', 0xE8E5)
ON CONFLICT (id) DO NOTHING;

-- ====================================================
-- PART 4: View, Stored Procedure, Query Dashboard, Query Laporan, Export CSV/PDF
-- ====================================================

CREATE OR REPLACE VIEW vw_dashboard_summary AS
SELECT
    user_id,
    SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END) AS total_income,
    SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END) AS total_expense,
    SUM(CASE WHEN type = 'income' THEN amount ELSE -amount END) AS net_balance
FROM transactions
GROUP BY user_id;

CREATE OR REPLACE VIEW vw_transaction_report AS
SELECT
    t.id,
    t.user_id,
    u.name AS user_name,
    a.account_name,
    c.name AS category_name,
    t.description,
    t.amount,
    t.type,
    t.transaction_date,
    t.note
FROM transactions t
LEFT JOIN users u ON u.id = t.user_id
LEFT JOIN accounts a ON a.id = t.account_id
LEFT JOIN categories c ON c.id = t.category_id;

CREATE OR REPLACE FUNCTION get_dashboard_summary(p_user_id TEXT)
RETURNS TABLE (
    total_income NUMERIC,
    total_expense NUMERIC,
    net_balance NUMERIC,
    transaction_count BIGINT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END), 0),
        COALESCE(SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END), 0),
        COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE -amount END), 0),
        COUNT(*)
    FROM transactions
    WHERE user_id = p_user_id;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION export_transactions_csv(p_user_id TEXT)
RETURNS TABLE (
    id TEXT,
    description VARCHAR,
    amount NUMERIC,
    type VARCHAR,
    transaction_date TIMESTAMP,
    category_name VARCHAR,
    account_name VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        t.id,
        t.description,
        t.amount,
        t.type,
        t.transaction_date,
        c.name,
        a.account_name
    FROM transactions t
    LEFT JOIN categories c ON c.id = t.category_id
    LEFT JOIN accounts a ON a.id = t.account_id
    WHERE t.user_id = p_user_id
    ORDER BY t.transaction_date DESC;
END;
$$ LANGUAGE plpgsql;

-- Query Dashboard
SELECT * FROM vw_dashboard_summary;

-- Query Laporan Bulanan
SELECT
    DATE_TRUNC('month', transaction_date) AS month,
    SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END) AS income,
    SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END) AS expense
FROM transactions
WHERE user_id = '11111111-1111-1111-1111-111111111111'
GROUP BY DATE_TRUNC('month', transaction_date)
ORDER BY month;

-- Query Laporan Per Kategori
SELECT
    c.name AS category_name,
    SUM(t.amount) AS total_amount
FROM transactions t
JOIN categories c ON c.id = t.category_id
WHERE t.user_id = '11111111-1111-1111-1111-111111111111'
GROUP BY c.name
ORDER BY total_amount DESC;

-- Export CSV/PDF (contoh)
-- SELECT * FROM export_transactions_csv('11111111-1111-1111-1111-111111111111');
-- Untuk PDF, bisa diproses dari hasil query di aplikasi backend atau frontend.
