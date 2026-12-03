-- ============================================================================
-- 00_pragmas.sql
-- Run first on every shard: WAL, page size and foreign keys.
-- ============================================================================

-- ============================================================================

-- FBI Intelligence App — Database Schema

-- Indian Citizen 360-Degree Master Profile (1.78 Billion Rows Ready)

-- ============================================================================



PRAGMA journal_mode = WAL;

PRAGMA synchronous = NORMAL;

PRAGMA cache_size = -64000;

PRAGMA page_size = 65536;

PRAGMA foreign_keys = ON;
