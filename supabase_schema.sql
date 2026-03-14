-- ============================================================
--  VoiceBox – Supabase PostgreSQL Schema
--  Run this in your Supabase SQL Editor to set up the database
-- ============================================================

-- ── Extensions ──────────────────────────────────────────────
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ── Departments ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS departments (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name        TEXT NOT NULL UNIQUE,
  description TEXT,
  email       TEXT,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ── Complaints ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS complaints (
  id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  complaint_id  TEXT NOT NULL UNIQUE,       -- e.g. VB-ABC123-XY7Z
  category      TEXT NOT NULL,
  description   TEXT NOT NULL,
  priority      TEXT NOT NULL DEFAULT 'medium',
  location      TEXT,
  status        TEXT NOT NULL DEFAULT 'pending',
  department_id UUID REFERENCES departments(id) ON DELETE SET NULL,
  media_urls    JSONB DEFAULT '[]',
  resolved_at   TIMESTAMPTZ,
  created_at    TIMESTAMPTZ DEFAULT NOW(),
  updated_at    TIMESTAMPTZ DEFAULT NOW()
);

-- ── Complaint Notes ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS complaint_notes (
  id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  complaint_id UUID NOT NULL REFERENCES complaints(id) ON DELETE CASCADE,
  note         TEXT NOT NULL,
  author       TEXT DEFAULT 'Admin',
  created_at   TIMESTAMPTZ DEFAULT NOW()
);

-- ── Indexes ──────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_complaints_complaint_id  ON complaints(complaint_id);
CREATE INDEX IF NOT EXISTS idx_complaints_status        ON complaints(status);
CREATE INDEX IF NOT EXISTS idx_complaints_category      ON complaints(category);
CREATE INDEX IF NOT EXISTS idx_complaints_priority      ON complaints(priority);
CREATE INDEX IF NOT EXISTS idx_complaints_created_at    ON complaints(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_complaint_notes_complaint ON complaint_notes(complaint_id);

-- ── Auto-update updated_at trigger ───────────────────────────
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_complaints_updated_at
  BEFORE UPDATE ON complaints
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_departments_updated_at
  BEFORE UPDATE ON departments
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- ── Row Level Security ────────────────────────────────────────
ALTER TABLE complaints       ENABLE ROW LEVEL SECURITY;
ALTER TABLE complaint_notes  ENABLE ROW LEVEL SECURITY;
ALTER TABLE departments      ENABLE ROW LEVEL SECURITY;

-- Public: anyone can INSERT a new complaint (anonymous submission)
CREATE POLICY "public_insert_complaints"
  ON complaints FOR INSERT
  WITH CHECK (true);

-- Public: anyone can SELECT a complaint by complaint_id (status tracking)
CREATE POLICY "public_select_complaints"
  ON complaints FOR SELECT
  USING (true);

-- Public: anyone can SELECT departments (for admin dropdowns without auth)
CREATE POLICY "public_select_departments"
  ON departments FOR SELECT
  USING (true);

-- Admin: authenticated users can do everything
CREATE POLICY "admin_all_complaints"
  ON complaints FOR ALL
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "admin_all_notes"
  ON complaint_notes FOR ALL
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "admin_all_departments"
  ON departments FOR ALL
  TO authenticated
  USING (true)
  WITH CHECK (true);

-- ── Seed: default departments ─────────────────────────────────
INSERT INTO departments (name, description, email) VALUES
  ('Hostel Administration',   'Manages hostel facilities and resident issues',     'hostel@college.edu'),
  ('IT Department',           'Handles WiFi, lab computers, and tech issues',      'it@college.edu'),
  ('Facilities Management',   'Maintenance of classrooms and common areas',         'facilities@college.edu'),
  ('Transport Department',    'College bus and transport services',                 'transport@college.edu'),
  ('Laboratory Management',   'Science and engineering lab equipment',              'labs@college.edu'),
  ('Student Affairs',         'General student welfare and grievances',             'studentaffairs@college.edu')
ON CONFLICT (name) DO NOTHING;

-- ============================================================
--  Storage Bucket Setup (run in Supabase Dashboard → Storage)
-- ============================================================
-- 1. Create a bucket named: complaint-media
-- 2. Set it to PUBLIC
-- 3. Add the following storage policy:
--
-- Policy name : allow_public_uploads
-- Allowed operation : INSERT
-- Target roles : anon, authenticated
-- WITH CHECK : true
--
-- Policy name : allow_public_reads
-- Allowed operation : SELECT
-- Target roles : anon, authenticated
-- USING : true
-- ============================================================
