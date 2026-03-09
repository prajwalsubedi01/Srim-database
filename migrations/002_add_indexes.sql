-- Migration 002: Add Indexes for Performance

-- Vector search index
CREATE INDEX IF NOT EXISTS idx_transcript_segments_embedding 
ON transcript_segments 
USING ivfflat (embedding vector_cosine_ops)
WITH (lists = 100);

-- Lookup indexes
CREATE INDEX IF NOT EXISTS idx_transcript_segments_video_id ON transcript_segments(video_id);
CREATE INDEX IF NOT EXISTS idx_qa_segments_video_id ON qa_segments(video_id);
CREATE INDEX IF NOT EXISTS idx_chat_messages_session_id ON chat_messages(session_id);

-- Full-text search indexes
CREATE INDEX IF NOT EXISTS idx_videos_title_search ON videos USING gin(to_tsvector('english', title));
CREATE INDEX IF NOT EXISTS idx_videos_description_search ON videos USING gin(to_tsvector('english', description));
CREATE INDEX IF NOT EXISTS idx_transcript_segments_text_search ON transcript_segments USING gin(to_tsvector('english', text));
CREATE INDEX IF NOT EXISTS idx_qa_segments_question_search ON qa_segments USING gin(to_tsvector('english', question));
