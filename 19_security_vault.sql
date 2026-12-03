-- ============================================================================
-- 19_security_vault.sql — Tamper, vault timers, QR share, biometric keys
-- ============================================================================

CREATE TABLE IF NOT EXISTS tamper_events (
    event_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    event_type   TEXT NOT NULL,                  -- screenshot | screen_record | root | debugger | usb | adb
    detail       TEXT,
    severity     TEXT DEFAULT 'high',            -- low | medium | high | critical
    detected_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    action_taken TEXT,
    device_id    TEXT
);

CREATE INDEX IF NOT EXISTS idx_tamper_type ON tamper_events(event_type);
CREATE INDEX IF NOT EXISTS idx_tamper_time ON tamper_events(detected_at);

CREATE TABLE IF NOT EXISTS vault_timers (
    timer_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id         TEXT NOT NULL,
    interval_days   INTEGER NOT NULL DEFAULT 30,
    armed_at        DATETIME DEFAULT CURRENT_TIMESTAMP,
    expires_at      DATETIME,
    last_heartbeat_at DATETIME,
    status          TEXT DEFAULT 'armed',        -- armed | warned | triggered | disarmed
    action          TEXT DEFAULT 'wipe_local',
    FOREIGN KEY(user_id) REFERENCES user_roles(user_id),
    CHECK (interval_days > 0)
);

CREATE INDEX IF NOT EXISTS idx_vault_user   ON vault_timers(user_id);
CREATE INDEX IF NOT EXISTS idx_vault_status ON vault_timers(status);

CREATE TABLE IF NOT EXISTS qr_share_audit (
    share_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    agent_id     TEXT NOT NULL,
    target_type  TEXT NOT NULL,                  -- record | case | graph
    target_id    TEXT NOT NULL,
    payload_hash TEXT NOT NULL,
    created_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
    expires_at   DATETIME,
    revoked      INTEGER DEFAULT 0,
    FOREIGN KEY(agent_id) REFERENCES user_roles(user_id)
);

CREATE INDEX IF NOT EXISTS idx_qr_agent  ON qr_share_audit(agent_id);
CREATE INDEX IF NOT EXISTS idx_qr_target ON qr_share_audit(target_type, target_id);

CREATE TABLE IF NOT EXISTS biometric_keys (
    key_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id       TEXT NOT NULL,
    key_alias     TEXT NOT NULL UNIQUE,
    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
    invalidated_at DATETIME,
    status        TEXT DEFAULT 'active',         -- active | invalidated | revoked
    FOREIGN KEY(user_id) REFERENCES user_roles(user_id)
);

CREATE INDEX IF NOT EXISTS idx_biometric_user ON biometric_keys(user_id);
