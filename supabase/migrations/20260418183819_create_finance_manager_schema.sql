/*
  # Business Finance Manager — Core Schema

  ## Overview
  Creates the foundational tables for the Business Finance Manager application.
  This supports the Telegram bot integration and web dashboard.

  ## New Tables

  ### 1. `categories`
  Stores income and expense categories (system defaults + user-created).
  - `id` (uuid, primary key)
  - `name` (text) — display name of the category
  - `type` (text) — 'income' or 'expense'
  - `color` (text) — hex color for UI display
  - `icon` (text) — icon identifier
  - `is_system` (boolean) — true for default categories, false for user-created
  - `created_at` (timestamptz)

  ### 2. `transactions`
  Every financial transaction logged via bot or dashboard.
  - `id` (uuid, primary key)
  - `amount` (numeric) — always positive; type determines direction
  - `type` (text) — 'income' or 'expense'
  - `category_id` (uuid, FK → categories)
  - `note` (text, nullable) — optional note or comment
  - `date` (date) — transaction date (may differ from created_at)
  - `source` (text) — 'telegram_bot' or 'dashboard'
  - `telegram_user_id` (text, nullable) — Telegram user who logged it
  - `created_at` (timestamptz)
  - `updated_at` (timestamptz)

  ### 3. `budget_goals`
  Monthly budget targets per category (bonus feature).
  - `id` (uuid, primary key)
  - `category_id` (uuid, FK → categories)
  - `month` (date) — first day of the month this goal applies to
  - `amount` (numeric) — target budget amount
  - `created_at` (timestamptz)

  ## Security
  - RLS enabled on all tables
  - Public read/write allowed (single-tenant business app — auth to be added in v2)
  - Policies scoped to authenticated role with anon fallback for bot integration

  ## Seed Data
  - Default categories for a small Uzbek B2B business inserted on creation
*/

-- ─── CATEGORIES ──────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS categories (
  id          uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  name        text        NOT NULL,
  type        text        NOT NULL CHECK (type IN ('income', 'expense')),
  color       text        NOT NULL DEFAULT '#6B7280',
  icon        text        NOT NULL DEFAULT 'category',
  is_system   boolean     NOT NULL DEFAULT false,
  created_at  timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE categories ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can read categories"
  ON categories FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "Anyone can insert categories"
  ON categories FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

CREATE POLICY "Anyone can update categories"
  ON categories FOR UPDATE
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Anyone can delete non-system categories"
  ON categories FOR DELETE
  TO anon, authenticated
  USING (is_system = false);

-- ─── TRANSACTIONS ─────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS transactions (
  id                uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  amount            numeric     NOT NULL CHECK (amount > 0),
  type              text        NOT NULL CHECK (type IN ('income', 'expense')),
  category_id       uuid        REFERENCES categories(id) ON DELETE SET NULL,
  note              text,
  date              date        NOT NULL DEFAULT CURRENT_DATE,
  source            text        NOT NULL DEFAULT 'dashboard' CHECK (source IN ('telegram_bot', 'dashboard')),
  telegram_user_id  text,
  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_transactions_date ON transactions(date DESC);
CREATE INDEX IF NOT EXISTS idx_transactions_type ON transactions(type);
CREATE INDEX IF NOT EXISTS idx_transactions_category ON transactions(category_id);

ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can read transactions"
  ON transactions FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "Anyone can insert transactions"
  ON transactions FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

CREATE POLICY "Anyone can update transactions"
  ON transactions FOR UPDATE
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Anyone can delete transactions"
  ON transactions FOR DELETE
  TO anon, authenticated
  USING (true);

-- ─── BUDGET GOALS ─────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS budget_goals (
  id          uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  category_id uuid        NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
  month       date        NOT NULL,
  amount      numeric     NOT NULL CHECK (amount > 0),
  created_at  timestamptz NOT NULL DEFAULT now(),
  UNIQUE (category_id, month)
);

ALTER TABLE budget_goals ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can read budget goals"
  ON budget_goals FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "Anyone can insert budget goals"
  ON budget_goals FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

CREATE POLICY "Anyone can update budget goals"
  ON budget_goals FOR UPDATE
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Anyone can delete budget goals"
  ON budget_goals FOR DELETE
  TO anon, authenticated
  USING (true);

-- ─── AUTO-UPDATE updated_at ───────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER transactions_updated_at
  BEFORE UPDATE ON transactions
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- ─── SEED DEFAULT CATEGORIES ──────────────────────────────────────────────────

INSERT INTO categories (name, type, color, icon, is_system) VALUES
  ('Savdo (Sales)',         'income',  '#10B981', 'trending_up',      true),
  ('Xizmat (Services)',     'income',  '#3B82F6', 'design_services',  true),
  ('Investitsiya',          'income',  '#F59E0B', 'savings',          true),
  ('Boshqa daromad',        'income',  '#8B5CF6', 'attach_money',     true),
  ('Ish haqi (Salaries)',   'expense', '#EF4444', 'people',           true),
  ('Ijara (Rent)',          'expense', '#F97316', 'home_work',        true),
  ('Logistika',             'expense', '#06B6D4', 'local_shipping',   true),
  ('Marketing',             'expense', '#EC4899', 'campaign',         true),
  ('Kommunal xizmatlar',    'expense', '#84CC16', 'bolt',             true),
  ('Xom ashyo',             'expense', '#A78BFA', 'inventory_2',      true),
  ('Ta''lim & Rivojlanish', 'expense', '#14B8A6', 'school',           true),
  ('Boshqa xarajat',        'expense', '#6B7280', 'more_horiz',       true)
ON CONFLICT DO NOTHING;
