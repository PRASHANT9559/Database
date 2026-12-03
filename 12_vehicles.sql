-- ============================================================================
-- 12_vehicles.sql — Vehicle / RC intelligence
-- ============================================================================
-- Keeps the legacy flattened `indian_user_master.vehicle_rc_numbers` column
-- untouched (FTS + Rust queries depend on it). This is the normalised,
-- queryable layer for registration, insurance, ownership and status.
-- ============================================================================

CREATE TABLE IF NOT EXISTS vehicles (
    vehicle_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    user_uid          INTEGER NOT NULL,
    registration_no   TEXT NOT NULL,
    vehicle_type      TEXT DEFAULT 'bike',       -- bike | car | commercial | other
    make              TEXT,
    model             TEXT,
    color             TEXT,
    registration_date TEXT,                      -- YYYY-MM-DD
    registration_state TEXT,
    insurance_company TEXT,
    insurance_policy_no TEXT,
    insurance_expiry  TEXT,
    fitness_expiry    TEXT,
    rc_status         TEXT DEFAULT 'active',     -- active | suspended | blacklisted | stolen
    owner_name        TEXT,
    data_source       TEXT,
    first_seen        DATETIME DEFAULT CURRENT_TIMESTAMP,
    last_seen         DATETIME,
    notes             TEXT,
    created_at        DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at        DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid),
    UNIQUE(user_uid, registration_no)
);

CREATE INDEX IF NOT EXISTS idx_vehicle_reg      ON vehicles(registration_no);
CREATE INDEX IF NOT EXISTS idx_vehicle_user     ON vehicles(user_uid);
CREATE INDEX IF NOT EXISTS idx_vehicle_type     ON vehicles(vehicle_type);
CREATE INDEX IF NOT EXISTS idx_vehicle_status   ON vehicles(rc_status);
CREATE INDEX IF NOT EXISTS idx_vehicle_insurance ON vehicles(insurance_expiry);

CREATE TABLE IF NOT EXISTS vehicle_ownership_history (
    ownership_id  INTEGER PRIMARY KEY AUTOINCREMENT,
    vehicle_id    INTEGER NOT NULL,
    user_uid      INTEGER NOT NULL,
    owner_name    TEXT,
    ownership_from TEXT,
    ownership_to  TEXT,
    transfer_mode TEXT,                          -- sale | gift | inheritance | seized
    source        TEXT,
    recorded_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(vehicle_id) REFERENCES vehicles(vehicle_id),
    FOREIGN KEY(user_uid)   REFERENCES indian_user_master(user_uid)
);

CREATE INDEX IF NOT EXISTS idx_vehicle_owner_vehicle ON vehicle_ownership_history(vehicle_id);
CREATE INDEX IF NOT EXISTS idx_vehicle_owner_user    ON vehicle_ownership_history(user_uid);
