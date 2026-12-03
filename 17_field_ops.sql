-- ============================================================================
-- 17_field_ops.sql — Geofences, GPS pins, proximity events, field reports
-- ============================================================================

CREATE TABLE IF NOT EXISTS geofences (
    geofence_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name        TEXT NOT NULL,
    center_lat  REAL NOT NULL,
    center_lng  REAL NOT NULL,
    radius_m    INTEGER NOT NULL DEFAULT 1000,
    created_by  TEXT,
    active      INTEGER DEFAULT 1,
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    CHECK (radius_m > 0)
);

CREATE INDEX IF NOT EXISTS idx_geofence_active ON geofences(active);

CREATE TABLE IF NOT EXISTS geofence_hits (
    hit_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    geofence_id INTEGER NOT NULL,
    user_uid    INTEGER,
    latitude    REAL,
    longitude   REAL,
    distance_m  REAL,
    detected_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    severity    TEXT DEFAULT 'medium',
    source      TEXT,
    FOREIGN KEY(geofence_id) REFERENCES geofences(geofence_id),
    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid)
);

CREATE INDEX IF NOT EXISTS idx_geohit_fence ON geofence_hits(geofence_id);
CREATE INDEX IF NOT EXISTS idx_geohit_user  ON geofence_hits(user_uid);

CREATE TABLE IF NOT EXISTS gps_pins (
    pin_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    user_uid    INTEGER,
    case_id     INTEGER,
    latitude    REAL NOT NULL,
    longitude   REAL NOT NULL,
    label       TEXT,
    accuracy_m  REAL,
    pinned_by   TEXT,
    pinned_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
    source      TEXT,
    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid),
    FOREIGN KEY(case_id) REFERENCES cases(case_id)
);

CREATE INDEX IF NOT EXISTS idx_pin_user ON gps_pins(user_uid);
CREATE INDEX IF NOT EXISTS idx_pin_case ON gps_pins(case_id);

CREATE TABLE IF NOT EXISTS proximity_events (
    proximity_id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_a       INTEGER NOT NULL,
    user_b       INTEGER NOT NULL,
    shared_pincode TEXT,
    distance_m   REAL,
    meeting_type TEXT,                           -- shared_address | shared_pincode | shared_contact
    detected_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    severity     TEXT DEFAULT 'medium',
    source       TEXT,
    FOREIGN KEY(user_a) REFERENCES indian_user_master(user_uid),
    FOREIGN KEY(user_b) REFERENCES indian_user_master(user_uid),
    CHECK (user_a <> user_b)
);

CREATE INDEX IF NOT EXISTS idx_proximity_a ON proximity_events(user_a);
CREATE INDEX IF NOT EXISTS idx_proximity_b ON proximity_events(user_b);

CREATE TABLE IF NOT EXISTS field_reports (
    report_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    case_id      INTEGER,
    agent_id     TEXT NOT NULL,
    title        TEXT NOT NULL,
    template_code TEXT DEFAULT 'generic',
    body         TEXT,
    location_text TEXT,
    media_refs   TEXT,                           -- JSON array of encrypted attachment paths
    status       TEXT DEFAULT 'draft',           -- draft | submitted | reviewed
    created_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(case_id) REFERENCES cases(case_id)
);

CREATE INDEX IF NOT EXISTS idx_field_report_case  ON field_reports(case_id);
CREATE INDEX IF NOT EXISTS idx_field_report_agent ON field_reports(agent_id);
