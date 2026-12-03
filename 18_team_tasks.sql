-- ============================================================================
-- 18_team_tasks.sql — Case tasks, P2P sync state
-- ============================================================================

CREATE TABLE IF NOT EXISTS case_tasks (
    task_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    case_id      INTEGER NOT NULL,
    title        TEXT NOT NULL,
    description  TEXT,
    assignee_id  TEXT,
    assigned_by  TEXT,
    status       TEXT DEFAULT 'open',            -- open | in_progress | done | blocked
    priority     TEXT DEFAULT 'medium',          -- low | medium | high | critical
    due_at       DATETIME,
    created_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
    completed_at DATETIME,
    FOREIGN KEY(case_id) REFERENCES cases(case_id),
    FOREIGN KEY(assignee_id) REFERENCES user_roles(user_id),
    FOREIGN KEY(assigned_by) REFERENCES user_roles(user_id)
);

CREATE INDEX IF NOT EXISTS idx_task_case     ON case_tasks(case_id);
CREATE INDEX IF NOT EXISTS idx_task_assignee ON case_tasks(assignee_id);
CREATE INDEX IF NOT EXISTS idx_task_status   ON case_tasks(status);

CREATE TABLE IF NOT EXISTS p2p_sync_state (
    sync_id       INTEGER PRIMARY KEY AUTOINCREMENT,
    peer_id       TEXT NOT NULL,
    device_id     TEXT,
    dataset       TEXT NOT NULL,                 -- cases | watchlist | search_logs | local_edits
    direction     TEXT DEFAULT 'both',           -- push | pull | both
    last_sync_at  DATETIME,
    pending_edits INTEGER DEFAULT 0,
    status        TEXT DEFAULT 'idle',           -- idle | syncing | error | offline
    last_error    TEXT,
    updated_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(peer_id, dataset)
);

CREATE INDEX IF NOT EXISTS idx_p2p_peer   ON p2p_sync_state(peer_id);
CREATE INDEX IF NOT EXISTS idx_p2p_status ON p2p_sync_state(status);
