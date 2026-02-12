CREATE TABLE IF NOT EXISTS session_logs (
    id UUID PRIMARY KEY,
    timestamp TIMESTAMP NOT NULL,
    volume FLOAT NOT NULL,
    blockage_percentage FLOAT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_timestamp ON session_logs (timestamp);