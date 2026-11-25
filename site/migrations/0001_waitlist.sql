-- Waitlist for the launch email. Delete all rows after the launch email is sent (privacy policy §7).
CREATE TABLE IF NOT EXISTS waitlist (
  email TEXT PRIMARY KEY,           -- trimmed, lower case
  source TEXT NOT NULL DEFAULT 'home', -- landing variant: home, boyfriend, girlfriend, friend
  created_at TEXT NOT NULL          -- ISO 8601, UTC
);
