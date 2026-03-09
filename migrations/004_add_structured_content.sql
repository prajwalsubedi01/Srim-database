-- Add structured content tables and QA external IDs

ALTER TABLE qa_segments
  ADD COLUMN IF NOT EXISTS external_id TEXT UNIQUE;

ALTER TABLE qa_segments
  ADD COLUMN IF NOT EXISTS asked_by TEXT;

CREATE TABLE IF NOT EXISTS teachings (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  speaker TEXT,
  video_id TEXT REFERENCES videos(id) ON DELETE SET NULL,
  video_title TEXT,
  sections JSONB DEFAULT '[]',
  full_text TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS stories (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  story_text TEXT NOT NULL,
  moral TEXT,
  timestamp TEXT,
  speaker TEXT,
  video_id TEXT REFERENCES videos(id) ON DELETE SET NULL,
  video_title TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_teachings_title_search ON teachings USING gin(to_tsvector('english', title));
CREATE INDEX IF NOT EXISTS idx_teachings_full_text_search ON teachings USING gin(to_tsvector('english', full_text));
CREATE INDEX IF NOT EXISTS idx_stories_title_search ON stories USING gin(to_tsvector('english', title));
CREATE INDEX IF NOT EXISTS idx_stories_text_search ON stories USING gin(to_tsvector('english', story_text));

DROP TRIGGER IF EXISTS update_teachings_updated_at ON teachings;
CREATE TRIGGER update_teachings_updated_at
  BEFORE UPDATE ON teachings
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_stories_updated_at ON stories;
CREATE TRIGGER update_stories_updated_at
  BEFORE UPDATE ON stories
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();
