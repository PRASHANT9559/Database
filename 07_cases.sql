-- ============================================================================
-- 07_cases.sql
-- TABLE 2 local_edits, TABLE 4-6 case board, TABLE 19 attachments, TABLE 20 case_assignments, TABLE 27 notes.
-- ============================================================================

-- TABLE 2: local_edits (Delta Sync Layer — Phone Internal Storage)

-- ============================================================================



CREATE TABLE IF NOT EXISTS local_edits (

    edit_id INTEGER PRIMARY KEY AUTOINCREMENT,

    user_uid INTEGER NOT NULL,

    field_name TEXT NOT NULL,

    old_value TEXT,

    new_value TEXT,

    edited_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    edited_by TEXT,

    synced_to_shard INTEGER DEFAULT 0,

    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid)

);



CREATE INDEX IF NOT EXISTS idx_local_edits_uid ON local_edits(user_uid);

CREATE INDEX IF NOT EXISTS idx_local_edits_synced ON local_edits(synced_to_shard);



-- ============================================================================


-- TABLE 4: cases (Investigation Case Boards)

-- ============================================================================



CREATE TABLE IF NOT EXISTS cases (

    case_id INTEGER PRIMARY KEY AUTOINCREMENT,

    case_name TEXT NOT NULL,

    description TEXT,

    created_by TEXT,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    active INTEGER DEFAULT 1

);



CREATE INDEX IF NOT EXISTS idx_cases_active ON cases(active);



-- ============================================================================


-- TABLE 5: case_nodes (Pinned nodes on Case Board)

-- ============================================================================



CREATE TABLE IF NOT EXISTS case_nodes (

    case_node_id INTEGER PRIMARY KEY AUTOINCREMENT,

    case_id INTEGER NOT NULL,

    user_uid INTEGER NOT NULL,

    node_label TEXT,

    node_color TEXT DEFAULT '#42A5F5',

    position_x REAL DEFAULT 0,

    position_y REAL DEFAULT 0,

    pinned_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    pinned_by TEXT,

    FOREIGN KEY(case_id) REFERENCES cases(case_id),

    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid)

);



CREATE INDEX IF NOT EXISTS idx_case_nodes_case ON case_nodes(case_id);



-- ============================================================================


-- TABLE 6: case_links (Custom arrows between nodes on Case Board)

-- ============================================================================



CREATE TABLE IF NOT EXISTS case_links (

    case_link_id INTEGER PRIMARY KEY AUTOINCREMENT,

    case_id INTEGER NOT NULL,

    source_node_id INTEGER NOT NULL,

    target_node_id INTEGER NOT NULL,

    link_label TEXT,

    link_type TEXT DEFAULT 'custom',           -- custom, hypothesis, confirmed

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(case_id) REFERENCES cases(case_id),

    FOREIGN KEY(source_node_id) REFERENCES case_nodes(case_node_id),

    FOREIGN KEY(target_node_id) REFERENCES case_nodes(case_node_id)

);



CREATE INDEX IF NOT EXISTS idx_case_links_case ON case_links(case_id);



-- ============================================================================


-- TABLE 19: attachments (Case / Record evidence files)

-- ============================================================================



CREATE TABLE IF NOT EXISTS attachments (

    attachment_id    INTEGER PRIMARY KEY AUTOINCREMENT,

    case_id          INTEGER,

    user_uid         INTEGER,

    file_name        TEXT NOT NULL,

    file_type        TEXT,            -- pdf | image | audio | doc

    mime_type        TEXT,

    size_bytes       INTEGER,

    sha256_hash      TEXT,

    encrypted_path   TEXT NOT NULL,

    encryption_key_id TEXT,

    uploaded_by      TEXT,

    created_at       DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(case_id) REFERENCES cases(case_id),

    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid),

    CHECK (case_id IS NOT NULL OR user_uid IS NOT NULL)

);



CREATE INDEX IF NOT EXISTS idx_attach_case ON attachments(case_id);

CREATE INDEX IF NOT EXISTS idx_attach_uid  ON attachments(user_uid);

CREATE INDEX IF NOT EXISTS idx_attach_hash ON attachments(sha256_hash);



-- ============================================================================


-- TABLE 20: case_assignments (Case → Agent assignment)

-- ============================================================================



CREATE TABLE IF NOT EXISTS case_assignments (

    assignment_id INTEGER PRIMARY KEY AUTOINCREMENT,

    case_id       INTEGER NOT NULL,

    agent_id      TEXT NOT NULL,             -- user_roles.user_id

    role_in_case  TEXT DEFAULT 'member',     -- lead | member | reviewer

    assigned_by   TEXT,

    assigned_at   DATETIME DEFAULT CURRENT_TIMESTAMP,

    status        TEXT DEFAULT 'active',     -- active | completed | revoked

    FOREIGN KEY(case_id)  REFERENCES cases(case_id),

    FOREIGN KEY(agent_id) REFERENCES user_roles(user_id),

    UNIQUE(case_id, agent_id)

);



CREATE INDEX IF NOT EXISTS idx_assign_case  ON case_assignments(case_id);

CREATE INDEX IF NOT EXISTS idx_assign_agent ON case_assignments(agent_id);



-- ============================================================================


-- TABLE 27: notes (Free-form agent notes on person / case)

-- ============================================================================



CREATE TABLE IF NOT EXISTS notes (

    note_id    INTEGER PRIMARY KEY AUTOINCREMENT,

    user_uid   INTEGER,

    case_id    INTEGER,

    author     TEXT NOT NULL,

    note_text  TEXT NOT NULL,

    pinned     INTEGER DEFAULT 0,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid),

    FOREIGN KEY(case_id)  REFERENCES cases(case_id),

    CHECK (user_uid IS NOT NULL OR case_id IS NOT NULL)

);



CREATE INDEX IF NOT EXISTS idx_notes_uid  ON notes(user_uid);

CREATE INDEX IF NOT EXISTS idx_notes_case ON notes(case_id);



-- ============================================================================
