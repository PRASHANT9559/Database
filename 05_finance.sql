-- ============================================================================
-- 05_finance.sql
-- Financial identifiers (upi_handles, bank_name, ifsc_code, gstin_number,
-- income_bracket, vehicle/utility IDs) are flattened in indian_user_master.
-- This file provides a convenience view plus the normalised crypto layer.
-- Extra fiat-finance fields belong in zstd_payload / 13_financial_intelligence.
--
-- NOTE ON ORDER: this file loads before 06/07/13, so crypto tables reference
-- only indian_user_master (01). Tables are declared BEFORE the views.
-- ============================================================================

-- Cryptocurrency wallets / addresses -----------------------------------------

CREATE TABLE IF NOT EXISTS crypto_wallets (
    wallet_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    user_uid     INTEGER NOT NULL,
    chain        TEXT NOT NULL DEFAULT 'BTC',       -- BTC | ETH | TRON | USDT | other
    address      TEXT NOT NULL,
    exchange     TEXT,
    label        TEXT,
    risk_flag    TEXT DEFAULT 'unknown',           -- unknown | clean | sanctioned | mixer
    first_seen   DATETIME DEFAULT CURRENT_TIMESTAMP,
    last_seen    DATETIME,
    data_source  TEXT,                             -- real chain/exchange feed only
    notes        TEXT,
    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid),
    UNIQUE(user_uid, chain, address)
);

CREATE INDEX IF NOT EXISTS idx_crypto_wallet_user  ON crypto_wallets(user_uid);
CREATE INDEX IF NOT EXISTS idx_crypto_wallet_addr  ON crypto_wallets(address);
CREATE INDEX IF NOT EXISTS idx_crypto_wallet_chain ON crypto_wallets(chain);
CREATE INDEX IF NOT EXISTS idx_crypto_wallet_risk  ON crypto_wallets(risk_flag);

CREATE TABLE IF NOT EXISTS crypto_transactions (
    txn_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    wallet_id     INTEGER NOT NULL,
    tx_hash       TEXT NOT NULL UNIQUE,
    from_address  TEXT,
    to_address    TEXT,
    asset         TEXT DEFAULT 'BTC',
    chain         TEXT,
    amount        REAL NOT NULL,
    value_inr     REAL,
    transacted_at DATETIME,
    direction     TEXT DEFAULT 'incoming',         -- incoming | outgoing | swap
    source        TEXT,
    source_hash   TEXT,
    is_flagged    INTEGER DEFAULT 0,
    flag_reason   TEXT,                            -- mixer | sanctioned | structuring
    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(wallet_id) REFERENCES crypto_wallets(wallet_id),
    CHECK (amount >= 0)
);

CREATE INDEX IF NOT EXISTS idx_crypto_txn_wallet ON crypto_transactions(wallet_id);
CREATE INDEX IF NOT EXISTS idx_crypto_txn_hash   ON crypto_transactions(tx_hash);
CREATE INDEX IF NOT EXISTS idx_crypto_txn_time   ON crypto_transactions(transacted_at);
CREATE INDEX IF NOT EXISTS idx_crypto_txn_flag   ON crypto_transactions(is_flagged);

CREATE TABLE IF NOT EXISTS crypto_exchange_accounts (
    exchange_account_id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_uid            INTEGER NOT NULL,
    exchange_name       TEXT NOT NULL,
    account_ref_masked  TEXT NOT NULL,             -- never a full KYC/account id
    kyc_status          TEXT DEFAULT 'unknown',   -- unknown | pending | verified | rejected
    linked_wallet_id    INTEGER,
    data_source         TEXT,
    first_seen          DATETIME DEFAULT CURRENT_TIMESTAMP,
    last_seen           DATETIME,
    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid),
    FOREIGN KEY(linked_wallet_id) REFERENCES crypto_wallets(wallet_id),
    UNIQUE(user_uid, exchange_name, account_ref_masked)
);

CREATE INDEX IF NOT EXISTS idx_crypto_exchange_user ON crypto_exchange_accounts(user_uid);

CREATE TABLE IF NOT EXISTS crypto_alerts (
    alert_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    wallet_id   INTEGER NOT NULL,
    alert_type  TEXT NOT NULL,                    -- sanctioned_hit | mixer_exposure | rapid_move
    severity    TEXT DEFAULT 'medium',            -- low | medium | high | critical
    detail      TEXT,
    detected_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    source      TEXT,
    is_read     INTEGER DEFAULT 0,
    action_taken TEXT,
    FOREIGN KEY(wallet_id) REFERENCES crypto_wallets(wallet_id)
);

CREATE INDEX IF NOT EXISTS idx_crypto_alert_wallet ON crypto_alerts(wallet_id);
CREATE INDEX IF NOT EXISTS idx_crypto_alert_severity ON crypto_alerts(severity);

-- Views (declared after the tables they use) ---------------------------------

-- Financial view over the flattened master columns.
CREATE VIEW IF NOT EXISTS finance_profile AS
SELECT
    user_uid,
    full_name,
    upi_handles,
    bank_name,
    ifsc_code,
    gstin_number,
    income_bracket,
    vehicle_rc_numbers,
    electricity_consumer_no,
    lpg_consumer_id,
    data_sources,
    updated_at
FROM indian_user_master;

-- Crypto view: one row per wallet with its real transaction count.
CREATE VIEW IF NOT EXISTS crypto_profile AS
SELECT
    w.wallet_id,
    w.user_uid,
    w.chain,
    w.address,
    w.exchange,
    w.label,
    w.risk_flag,
    (SELECT COUNT(*) FROM crypto_transactions t WHERE t.wallet_id = w.wallet_id) AS txn_count,
    w.first_seen,
    w.last_seen,
    w.data_source
FROM crypto_wallets w;
