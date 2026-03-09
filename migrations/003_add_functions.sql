-- Migration 003: Add Utility Functions

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger for videos table
DROP TRIGGER IF EXISTS update_videos_updated_at ON videos;
CREATE TRIGGER update_videos_updated_at
  BEFORE UPDATE ON videos
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Function to search transcripts with hybrid search (vector + full-text)
CREATE OR REPLACE FUNCTION search_transcripts(
  query_embedding VECTOR(1536),
  query_text TEXT,
  match_count INTEGER DEFAULT 5,
  similarity_threshold FLOAT DEFAULT 0.7
)
RETURNS TABLE (
  id INTEGER,
  video_id TEXT,
  start_time INTEGER,
  end_time INTEGER,
  text TEXT,
  similarity FLOAT,
  rank FLOAT
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    ts.id,
    ts.video_id,
    ts.start_time,
    ts.end_time,
    ts.text,
    1 - (ts.embedding <=> query_embedding) AS similarity,
    ts_rank_cd(to_tsvector('english', ts.text), plainto_tsquery('english', query_text), 32) AS rank
  FROM transcript_segments ts
  WHERE 1 - (ts.embedding <=> query_embedding) > similarity_threshold
  ORDER BY 
    (0.7 * (1 - (ts.embedding <=> query_embedding)) + 0.3 * ts_rank_cd(to_tsvector('english', ts.text), plainto_tsquery('english', query_text), 32)) DESC
  LIMIT match_count;
END;
$$ LANGUAGE plpgsql;
