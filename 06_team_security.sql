-- ============================================================================
-- 06_team_security.sql
-- TABLE 11 user_roles, TABLE 25 device_sessions, TABLE 26 export_audit.
-- ============================================================================

-- TABLE 11: user_roles (Role-Based Access Control)

-- ============================================================================



CREATE TABLE IF NOT EXISTS user_roles (

    user_id TEXT PRIMARY KEY,

    role TEXT NOT NULL DEFAULT 'Viewer',       -- Admin, Analyst, Viewer

    permissions TEXT,                          -- JSON array of permissions

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP

);



-- ============================================================================


-- TABLE 25: device_sessions (Agent login / device binding)

-- ============================================================================



CREATE TABLE IF NOT EXISTS device_sessions (

    session_id INTEGER PRIMARY KEY AUTOINCREMENT,

    agent_id   TEXT NOT NULL,

    device_id  TEXT,

    ip_address TEXT,

    login_at   DATETIME DEFAULT CURRENT_TIMESTAMP,

    expires_at DATETIME,

    revoked    INTEGER DEFAULT 0,

    FOREIGN KEY(agent_id) REFERENCES user_roles(user_id)

);



CREATE INDEX IF NOT EXISTS idx_session_agent  ON device_sessions(agent_id);

CREATE INDEX IF NOT EXISTS idx_session_device ON device_sessions(device_id);



-- ============================================================================


-- TABLE 26: export_audit (Dossier / graph / case export accountability)

-- ============================================================================



CREATE TABLE IF NOT EXISTS export_audit (

    export_id         INTEGER PRIMARY KEY AUTOINCREMENT,

    agent_id          TEXT NOT NULL,

    export_type       TEXT,           -- dossier | graph_image | case_board | csv

    target_type       TEXT,           -- record | case | graph

    target_id         TEXT,

    file_hash         TEXT,

    encryption_key_id TEXT,

    record_count      INTEGER DEFAULT 0,

    exported_at       DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(agent_id) REFERENCES user_roles(user_id)

);



CREATE INDEX IF NOT EXISTS idx_export_agent ON export_audit(agent_id);

CREATE INDEX IF NOT EXISTS idx_export_at    ON export_audit(exported_at);



-- ============================================================================
