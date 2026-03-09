-- Sri M Words Archive - Database Schema
-- PostgreSQL with pgvector extension

-- Enable pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- Videos table
CREATE TABLE IF NOT EXISTS videos (
  id TEXT PRIMARY KEY,  -- YouTube ID
  title TEXT NOT NULL,
  description TEXT,
  duration_seconds INTEGER,
  published_at TIMESTAMP WITH TIME ZONE,
  transcript_text TEXT,
  metadata JSONB DEFAULT '{}',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Transcript segments (for RAG)
CREATE TABLE IF NOT EXISTS transcript_segments (
  id SERIAL PRIMARY KEY,
  video_id TEXT REFERENCES videos(id) ON DELETE CASCADE,
  start_time INTEGER NOT NULL,  -- seconds
  end_time INTEGER NOT NULL,
  text TEXT NOT NULL,
  embedding VECTOR(1536),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create index for vector search
CREATE INDEX IF NOT EXISTS idx_transcript_segments_embedding 
ON transcript_segments 
USING ivfflat (embedding vector_cosine_ops)
WITH (lists = 100);

-- Create index for video_id lookups
CREATE INDEX IF NOT EXISTS idx_transcript_segments_video_id 
ON transcript_segments(video_id);

-- Q&A segments (from structured data)
CREATE TABLE IF NOT EXISTS qa_segments (
  id SERIAL PRIMARY KEY,
  external_id TEXT UNIQUE,
  video_id TEXT REFERENCES videos(id) ON DELETE CASCADE,
  question TEXT NOT NULL,
  answer TEXT NOT NULL,
  start_time INTEGER,
  end_time INTEGER,
  label TEXT,
  asked_by TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_qa_segments_video_id ON qa_segments(video_id);

-- Teachings (structured content)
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

-- Stories (structured content)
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

-- Admin users (email/password, NOT OAuth)
CREATE TABLE IF NOT EXISTS admins (
  id SERIAL PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  last_login TIMESTAMP WITH TIME ZONE
);

-- Chat sessions
CREATE TABLE IF NOT EXISTS chat_sessions (
  id TEXT PRIMARY KEY,
  user_id TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  last_activity TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Chat messages
CREATE TABLE IF NOT EXISTS chat_messages (
  id SERIAL PRIMARY KEY,
  session_id TEXT REFERENCES chat_sessions(id) ON DELETE CASCADE,
  role TEXT CHECK (role IN ('user', 'assistant')) NOT NULL,
  content TEXT NOT NULL,
  citations JSONB DEFAULT '[]',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_chat_messages_session_id ON chat_messages(session_id);

-- Topics for categorization
CREATE TABLE IF NOT EXISTS topics (
  id SERIAL PRIMARY KEY,
  name TEXT UNIQUE NOT NULL,
  slug TEXT UNIQUE NOT NULL,
  description TEXT,
  video_count INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Video-Topic junction table
CREATE TABLE IF NOT EXISTS video_topics (
  video_id TEXT REFERENCES videos(id) ON DELETE CASCADE,
  topic_id INTEGER REFERENCES topics(id) ON DELETE CASCADE,
  PRIMARY KEY (video_id, topic_id)
);

-- Teaching-Topic junction table
CREATE TABLE IF NOT EXISTS teaching_topics (
  teaching_id TEXT REFERENCES teachings(id) ON DELETE CASCADE,
  topic_id INTEGER REFERENCES topics(id) ON DELETE CASCADE,
  PRIMARY KEY (teaching_id, topic_id)
);

-- Story-Topic junction table
CREATE TABLE IF NOT EXISTS story_topics (
  story_id TEXT REFERENCES stories(id) ON DELETE CASCADE,
  topic_id INTEGER REFERENCES topics(id) ON DELETE CASCADE,
  PRIMARY KEY (story_id, topic_id)
);

-- QA-Topic junction table
CREATE TABLE IF NOT EXISTS qa_topics (
  qa_id INTEGER REFERENCES qa_segments(id) ON DELETE CASCADE,
  topic_id INTEGER REFERENCES topics(id) ON DELETE CASCADE,
  PRIMARY KEY (qa_id, topic_id)
);

-- Full-text search indexes
CREATE INDEX IF NOT EXISTS idx_videos_title_search ON videos USING gin(to_tsvector('english', title));
CREATE INDEX IF NOT EXISTS idx_videos_description_search ON videos USING gin(to_tsvector('english', description));
CREATE INDEX IF NOT EXISTS idx_transcript_segments_text_search ON transcript_segments USING gin(to_tsvector('english', text));
CREATE INDEX IF NOT EXISTS idx_qa_segments_question_search ON qa_segments USING gin(to_tsvector('english', question));
CREATE INDEX IF NOT EXISTS idx_teachings_title_search ON teachings USING gin(to_tsvector('english', title));
CREATE INDEX IF NOT EXISTS idx_teachings_full_text_search ON teachings USING gin(to_tsvector('english', full_text));
CREATE INDEX IF NOT EXISTS idx_stories_title_search ON stories USING gin(to_tsvector('english', title));
CREATE INDEX IF NOT EXISTS idx_stories_text_search ON stories USING gin(to_tsvector('english', story_text));

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-update updated_at
DROP TRIGGER IF EXISTS update_videos_updated_at ON videos;
CREATE TRIGGER update_videos_updated_at
  BEFORE UPDATE ON videos
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Triggers to auto-update updated_at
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
