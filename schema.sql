-- Sources: RSS feed definitions
CREATE TABLE IF NOT EXISTS sources (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  type TEXT NOT NULL DEFAULT 'rss',
  url TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1
);

-- News: collected articles
CREATE TABLE IF NOT EXISTS news (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  source_id INTEGER NOT NULL,
  title TEXT NOT NULL,
  url TEXT NOT NULL UNIQUE,
  description TEXT,
  view_count INTEGER NOT NULL DEFAULT 0,
  published_at TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (source_id) REFERENCES sources(id)
);

-- Users: Google OAuth based
CREATE TABLE IF NOT EXISTS users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  google_id TEXT NOT NULL UNIQUE,
  username TEXT NOT NULL,
  email TEXT
);

-- Sessions: token-based session management
CREATE TABLE IF NOT EXISTS sessions (
  token TEXT PRIMARY KEY,
  user_id INTEGER NOT NULL,
  expires_at TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Clustering: Topics
CREATE TABLE IF NOT EXISTS topics (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  keywords TEXT,  -- LLM generated tags
  milestones TEXT, -- JSON: incremental timeline milestones & evolution metadata
  last_summarized_count INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  is_active INTEGER NOT NULL DEFAULT 1
);

-- Clustering: M:N Mapping between news and topics
CREATE TABLE IF NOT EXISTS news_topics (
  news_id INTEGER NOT NULL,
  topic_id INTEGER NOT NULL,
  similarity_score REAL,
  PRIMARY KEY (news_id, topic_id),
  FOREIGN KEY (news_id) REFERENCES news(id) ON DELETE CASCADE,
  FOREIGN KEY (topic_id) REFERENCES topics(id) ON DELETE CASCADE
);

-- -- Indexes

-- Handles the Main Feed (WHERE published_at / ORDER BY created_at)
CREATE INDEX IF NOT EXISTS idx_news_feed_composite ON news(published_at DESC, created_at DESC);

-- Covering partial index for Popular/Hot feed (only indexes articles with view_count > 0)
CREATE INDEX IF NOT EXISTS idx_news_hot_covering ON news(published_at DESC, view_count, created_at) WHERE view_count > 0;

-- Handles the Keyword Search sort (ORDER BY COALESCE)
-- This is a functional index supported by D1 (SQLite)
CREATE INDEX IF NOT EXISTS idx_news_coalesce_sort ON news(COALESCE(published_at, created_at) DESC);

-- Covering Index for Topic Aggregation (The "Top 10" query)
CREATE INDEX IF NOT EXISTS idx_news_topics_topic_news ON news_topics(topic_id, news_id);

-- Covering Index for Keyword Subqueries (The group_concat part)
CREATE INDEX IF NOT EXISTS idx_news_topics_news_topic ON news_topics(news_id, topic_id);

-- Covering Index for Topic Discovery (WHERE updated_at / SELECT id, title)
CREATE INDEX IF NOT EXISTS idx_topics_recent_full ON topics(updated_at DESC, id, title);

-- Covering partial index for Latest Summarized Topics (/search, /api/search when q is empty, and hot topics)
CREATE INDEX IF NOT EXISTS idx_topics_summarized_updated
  ON topics(updated_at DESC, id, title, keywords, last_summarized_count)
  WHERE last_summarized_count >= 2;

-- User Feedbacks: Survey popup responses
CREATE TABLE IF NOT EXISTS feedbacks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER UNIQUE,
  visitor_id TEXT,
  visit_purposes TEXT NOT NULL,
  desired_features TEXT NOT NULL,
  comment TEXT,
  page_path TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE INDEX IF NOT EXISTS idx_feedbacks_created_at ON feedbacks(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_feedbacks_visitor_id ON feedbacks(visitor_id);

-- Daily SEO Blog: AI-generated daily topic recaps
CREATE TABLE IF NOT EXISTS blog_posts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  slug TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  summary TEXT NOT NULL,
  content TEXT NOT NULL,
  topics_data TEXT,
  target_date TEXT UNIQUE NOT NULL,
  published_at TEXT NOT NULL DEFAULT (datetime('now')),
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_blog_posts_published ON blog_posts(published_at DESC);
CREATE INDEX IF NOT EXISTS idx_blog_posts_target_date ON blog_posts(target_date DESC);
