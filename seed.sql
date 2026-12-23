-- Initial RSS sources: 조선일보, 경향신문, 연합뉴스, JTBC, 동아일보, 매일경제, 파이낸셜뉴스
INSERT OR IGNORE INTO sources (type, url, name) VALUES
  ('rss', 'https://www.chosun.com/arc/outboundfeeds/rss/category/economy/?outputType=xml', '조선일보'),
  ('rss', 'https://www.khan.co.kr/rss/rssdata/economy_news.xml', '경향신문'),
  ('rss', 'https://www.yna.co.kr/rss/economy.xml', '연합뉴스'),
  ('rss', 'https://news-ex.jtbc.co.kr/v1/get/rss/section/economy', 'JTBC'),
  ('rss', 'https://rss.donga.com/economy.xml', '동아일보'),
  ('rss', 'https://www.mk.co.kr/rss/30100041/', '매일경제'),
  ('rss', 'https://www.fnnews.com/rss/r20/fn_realnews_economy.xml', '파이낸셜뉴스');
