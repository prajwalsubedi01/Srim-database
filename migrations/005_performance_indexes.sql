-- Migration 005: Additional performance indexes

-- Composite index for transcript segment lookups by video and time
CREATE INDEX IF NOT EXISTS idx_transcript_segments_video_time
ON transcript_segments(video_id, start_time);

-- Composite index for QA lookups by video and time
CREATE INDEX IF NOT EXISTS idx_qa_segments_video_time
ON qa_segments(video_id, start_time);

-- Composite index for chat history retrieval
CREATE INDEX IF NOT EXISTS idx_chat_messages_session_time
ON chat_messages(session_id, created_at DESC);
