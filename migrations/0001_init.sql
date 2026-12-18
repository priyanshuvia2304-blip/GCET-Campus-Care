-- GCET CampusCare D1 Schema
CREATE TABLE IF NOT EXISTS complaints (
    id TEXT PRIMARY KEY,
    student_name TEXT NOT NULL,
    roll_no TEXT NOT NULL,
    department TEXT NOT NULL,
    category TEXT NOT NULL,
    priority TEXT NOT NULL,
    location TEXT NOT NULL,
    subject TEXT NOT NULL,
    description TEXT NOT NULL,
    image TEXT NOT NULL DEFAULT '',
    status TEXT NOT NULL DEFAULT 'Pending',
    remarks TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    history TEXT NOT NULL DEFAULT '[]',
    owner_token_hash TEXT NOT NULL DEFAULT '',
    sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS meta (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_complaints_sort_order ON complaints (sort_order DESC);
CREATE INDEX IF NOT EXISTS idx_complaints_status ON complaints (status);
