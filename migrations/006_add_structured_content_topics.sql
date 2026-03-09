-- Add topic mappings for structured content (teachings, stories, Q&A)

CREATE TABLE IF NOT EXISTS teaching_topics (
  teaching_id TEXT REFERENCES teachings(id) ON DELETE CASCADE,
  topic_id INTEGER REFERENCES topics(id) ON DELETE CASCADE,
  PRIMARY KEY (teaching_id, topic_id)
);

CREATE INDEX IF NOT EXISTS idx_teaching_topics_topic_id ON teaching_topics(topic_id);
CREATE INDEX IF NOT EXISTS idx_teaching_topics_teaching_id ON teaching_topics(teaching_id);

CREATE TABLE IF NOT EXISTS story_topics (
  story_id TEXT REFERENCES stories(id) ON DELETE CASCADE,
  topic_id INTEGER REFERENCES topics(id) ON DELETE CASCADE,
  PRIMARY KEY (story_id, topic_id)
);

CREATE INDEX IF NOT EXISTS idx_story_topics_topic_id ON story_topics(topic_id);
CREATE INDEX IF NOT EXISTS idx_story_topics_story_id ON story_topics(story_id);

CREATE TABLE IF NOT EXISTS qa_topics (
  qa_id INTEGER REFERENCES qa_segments(id) ON DELETE CASCADE,
  topic_id INTEGER REFERENCES topics(id) ON DELETE CASCADE,
  PRIMARY KEY (qa_id, topic_id)
);

CREATE INDEX IF NOT EXISTS idx_qa_topics_topic_id ON qa_topics(topic_id);
CREATE INDEX IF NOT EXISTS idx_qa_topics_qa_id ON qa_topics(qa_id);
