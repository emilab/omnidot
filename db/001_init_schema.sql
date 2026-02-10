-- OMNIDOT Database v2 baseline schema (PostgreSQL)

CREATE TABLE IF NOT EXISTS asset_categories (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS manufacturers (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  name_normalized TEXT GENERATED ALWAYS AS (lower(btrim(name))) STORED,
  UNIQUE (name_normalized)
);

CREATE TABLE IF NOT EXISTS asset_types (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  product_link TEXT,
  mass NUMERIC(12,3) CHECK (mass IS NULL OR mass >= 0),
  day_rate NUMERIC(12,2) CHECK (day_rate IS NULL OR day_rate >= 0),
  week_rate NUMERIC(12,2) CHECK (week_rate IS NULL OR week_rate >= 0),
  value NUMERIC(14,2) CHECK (value IS NULL OR value >= 0),
  category_id INTEGER NOT NULL REFERENCES asset_categories(id),
  manufacturer_id BIGINT REFERENCES manufacturers(id),
  definable_fields JSONB NOT NULL DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (name, manufacturer_id)
);

CREATE TABLE IF NOT EXISTS assets (
  id BIGSERIAL PRIMARY KEY,
  asset_type_id BIGINT NOT NULL REFERENCES asset_types(id) ON DELETE CASCADE,
  tag TEXT NOT NULL UNIQUE,
  notes TEXT,
  storage_location TEXT,
  day_rate NUMERIC(12,2) CHECK (day_rate IS NULL OR day_rate >= 0),
  week_rate NUMERIC(12,2) CHECK (week_rate IS NULL OR week_rate >= 0),
  value NUMERIC(14,2) CHECK (value IS NULL OR value >= 0),
  mass NUMERIC(12,3) CHECK (mass IS NULL OR mass >= 0),
  definable_values JSONB NOT NULL DEFAULT '[]'::jsonb,
  status TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Immutable categories seed
INSERT INTO asset_categories (id, name) VALUES
(1, 'Lighting - Conventionals'),
(2, 'Lighting - Moving Lights'),
(3, 'Lighting - LEDs'),
(4, 'Lighting - Colour Changers'),
(22, 'Lighting - Control'),
(15, 'Lighting - Dimmers'),
(5, 'Lighting - Accessories and Effects'),
(9, 'Sound - Microphones & DI'),
(7, 'Sound - Mixing Desks'),
(11, 'Sound - Speakers'),
(8, 'Sound - Amplifiers'),
(20, 'Sound - Outboard'),
(10, 'Sound - Accessories'),
(27, 'Communication - Radios'),
(25, 'Video - Displays, Panels & Projectors'),
(31, 'Video - Cameras'),
(21, 'Video - Vision Mixers and Media Servers'),
(19, 'Video - Accessories'),
(33, 'Computers & Networks - Tablets & Mobile Phones'),
(16, 'Computers & Networks - Computers'),
(26, 'Computers & Networks - Accessories'),
(28, 'Computers & Networks - Networking'),
(14, 'Rigging - Rigging'),
(24, 'Rigging - Tools, Safety & Access'),
(17, 'Rigging - Drapes, Curtains & Cloths'),
(23, 'Miscellaneous - Cases, Boxes and Trolleys'),
(12, 'Miscellaneous - Cables'),
(29, 'Miscellaneous - Mains Distribution'),
(30, 'Communication - Systems')
ON CONFLICT (id) DO NOTHING;
