-- ============================================================================
-- 13_financial_intelligence.sql — Normalised financial intelligence
-- ============================================================================
-- The master table keeps `upi_handles`, `ifsc_code`, `gstin_number` etc. for
-- exact FTS search. These tables hold transactional / linked detail that
-- cannot be represented as a comma-separated column.
-- ============================================================================

CREATE TABLE IF NOT EXISTS bank_accounts (
    account_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    user_uid          INTEGER NOT NULL,
    bank_name         TEXT,
    account_number_masked TEXT,                  -- never store a full account number here
    ifsc_code         TEXT,
    branch            TEXT,
    account_type      TEXT DEFAULT 'savings',    -- savings | current | salary | fixed
    verified          INTEGER DEFAULT 0,
    data_source       TEXT,
    first_seen        DATETIME DEFAULT CURRENT_TIMESTAMP,
    last_seen         DATETIME,
    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid),
    UNIQUE(user_uid, account_number_masked)
);

CREATE INDEX IF NOT EXISTS idx_bank_user ON bank_accounts(user_uid);
CREATE INDEX IF NOT EXISTS idx_bank_ifsc ON bank_accounts(ifsc_code);

CREATE TABLE IF NOT EXISTS upi_accounts (
    upi_account_id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_uid       INTEGER,
    upi_handle     TEXT NOT NULL UNIQUE,
    provider       TEXT,                         -- ybl | okaxis | paytm | etc.
    linked_account_id INTEGER,
    verified       INTEGER DEFAULT 0,
    first_seen     DATETIME DEFAULT CURRENT_TIMESTAMP,
    last_seen      DATETIME,
    data_source    TEXT,
    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid),
    FOREIGN KEY(linked_account_id) REFERENCES bank_accounts(account_id)
);

CREATE INDEX IF NOT EXISTS idx_upi_user ON upi_accounts(user_uid);

CREATE TABLE IF NOT EXISTS upi_transactions (
    txn_id          INTEGER PRIMARY KEY AUTOINCREMENT,
    sender_upi_id   INTEGER,
    receiver_upi_id INTEGER,
    amount          REAL NOT NULL,
    currency        TEXT DEFAULT 'INR',
    transacted_at   DATETIME,
    mode            TEXT DEFAULT 'p2p',          -- p2p | merchant | cashout | refund
    reference_id    TEXT,
    sender_uid      INTEGER,
    receiver_uid    INTEGER,
    is_flagged      INTEGER DEFAULT 0,
    flag_reason     TEXT,                        -- circular | funnel | smurfing | layering
    source          TEXT,                        -- real CDR/UPI statement only
    source_hash     TEXT,
    notes           TEXT,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(sender_upi_id)   REFERENCES upi_accounts(upi_account_id),
    FOREIGN KEY(receiver_upi_id) REFERENCES upi_accounts(upi_account_id),
    FOREIGN KEY(sender_uid)      REFERENCES indian_user_master(user_uid),
    FOREIGN KEY(receiver_uid)    REFERENCES indian_user_master(user_uid),
    CHECK (amount > 0)
);

CREATE INDEX IF NOT EXISTS idx_upi_txn_sender   ON upi_transactions(sender_upi_id);
CREATE INDEX IF NOT EXISTS idx_upi_txn_receiver ON upi_transactions(receiver_upi_id);
CREATE INDEX IF NOT EXISTS idx_upi_txn_time     ON upi_transactions(transacted_at);
CREATE INDEX IF NOT EXISTS idx_upi_txn_flagged  ON upi_transactions(is_flagged);

CREATE TABLE IF NOT EXISTS gst_profiles (
    gst_id            INTEGER PRIMARY KEY AUTOINCREMENT,
    user_uid          INTEGER NOT NULL,
    gstin             TEXT NOT NULL UNIQUE,
    legal_name        TEXT,
    turnover          REAL,
    financial_year    TEXT,
    registration_date TEXT,
    status            TEXT DEFAULT 'active',     -- active | cancelled | suspended
    data_source       TEXT,
    created_at        DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid)
);

CREATE INDEX IF NOT EXISTS idx_gst_user ON gst_profiles(user_uid);

CREATE TABLE IF NOT EXISTS benami_assets (
    asset_id            INTEGER PRIMARY KEY AUTOINCREMENT,
    user_uid            INTEGER NOT NULL,
    asset_type          TEXT,                    -- bank | property | vehicle | business
    asset_value         REAL,
    asset_reference     TEXT,
    declared_owner_name TEXT,
    beneficial_owner_uid INTEGER,
    mismatch_score      REAL,                    -- computed by a real engine, never guessed here
    evidence            TEXT,
    data_source         TEXT,
    status              TEXT DEFAULT 'pending',  -- pending | reviewed | confirmed | rejected
    created_at          DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid),
    FOREIGN KEY(beneficial_owner_uid) REFERENCES indian_user_master(user_uid)
);

CREATE INDEX IF NOT EXISTS idx_benami_user   ON benami_assets(user_uid);
CREATE INDEX IF NOT EXISTS idx_benami_status ON benami_assets(status);
