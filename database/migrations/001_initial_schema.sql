-- SoQuyDongHo v1 – PostgreSQL starter schema
-- This is a development baseline. Review and extend RLS policies before production.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT UNIQUE,
  phone_e164 TEXT UNIQUE,
  display_name TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE','LOCKED','DELETED')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (email IS NOT NULL OR phone_e164 IS NOT NULL)
);

CREATE TABLE clans (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  description TEXT,
  logo_object_key TEXT,
  created_by UUID NOT NULL REFERENCES users(id),
  status TEXT NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE','SUSPENDED','ARCHIVED')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE branches (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  name TEXT NOT NULL,
  parent_branch_id UUID,
  status TEXT NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE','INACTIVE')),
  UNIQUE (clan_id, id),
  FOREIGN KEY (clan_id, parent_branch_id) REFERENCES branches(clan_id, id)
);

CREATE TABLE memberships (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  user_id UUID NOT NULL REFERENCES users(id),
  branch_id UUID,
  role TEXT NOT NULL CHECK (role IN ('CLAN_ADMIN','CLAN_HEAD','TREASURER','BRANCH_HEAD','MEMBER')),
  status TEXT NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('INVITED','ACTIVE','SUSPENDED','LEFT')),
  joined_at TIMESTAMPTZ,
  invited_by UUID REFERENCES users(id),
  UNIQUE (clan_id, user_id),
  FOREIGN KEY (clan_id, branch_id) REFERENCES branches(clan_id, id)
);

CREATE TABLE households (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  branch_id UUID,
  display_name TEXT NOT NULL,
  note TEXT,
  UNIQUE (clan_id, id),
  FOREIGN KEY (clan_id, branch_id) REFERENCES branches(clan_id, id)
);

CREATE TABLE persons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  household_id UUID,
  display_name TEXT NOT NULL,
  note TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  UNIQUE (clan_id, id),
  FOREIGN KEY (clan_id, household_id) REFERENCES households(clan_id, id)
);

CREATE TABLE funds (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  name TEXT NOT NULL,
  description TEXT,
  status TEXT NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE','CLOSED')),
  UNIQUE (clan_id, id)
);

CREATE TABLE wallets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  fund_id UUID NOT NULL,
  name TEXT NOT NULL,
  wallet_type TEXT NOT NULL CHECK (wallet_type IN ('CASH','BANK','OTHER')),
  bank_label TEXT,
  masked_account TEXT,
  status TEXT NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE','CLOSED')),
  UNIQUE (clan_id, id),
  FOREIGN KEY (clan_id, fund_id) REFERENCES funds(clan_id, id)
);

CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  direction TEXT NOT NULL CHECK (direction IN ('INCOME','EXPENSE')),
  name TEXT NOT NULL,
  is_system BOOLEAN NOT NULL DEFAULT FALSE,
  status TEXT NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE','INACTIVE')),
  UNIQUE (clan_id, id)
);

CREATE TABLE campaigns (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  fund_id UUID NOT NULL,
  name TEXT NOT NULL,
  target_amount BIGINT CHECK (target_amount IS NULL OR target_amount >= 0),
  starts_at DATE,
  ends_at DATE,
  status TEXT NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('DRAFT','ACTIVE','CLOSED')),
  UNIQUE (clan_id, id),
  FOREIGN KEY (clan_id, fund_id) REFERENCES funds(clan_id, id)
);

CREATE TABLE pledges (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  campaign_id UUID NOT NULL,
  person_id UUID,
  pledged_amount BIGINT NOT NULL CHECK (pledged_amount > 0),
  note TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  FOREIGN KEY (clan_id, campaign_id) REFERENCES campaigns(clan_id, id),
  FOREIGN KEY (clan_id, person_id) REFERENCES persons(clan_id, id)
);

CREATE TABLE transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  fund_id UUID NOT NULL,
  wallet_id UUID NOT NULL,
  category_id UUID NOT NULL,
  person_id UUID,
  campaign_id UUID,
  transaction_code TEXT NOT NULL,
  direction TEXT NOT NULL CHECK (direction IN ('INCOME','EXPENSE')),
  amount BIGINT NOT NULL CHECK (amount > 0),
  status TEXT NOT NULL DEFAULT 'DRAFT' CHECK (status IN ('DRAFT','PENDING','CONFIRMED','REVERSED','REJECTED')),
  description TEXT NOT NULL,
  counterparty_name TEXT,
  payment_method TEXT CHECK (payment_method IN ('CASH','BANK_TRANSFER','OTHER')),
  occurred_at TIMESTAMPTZ NOT NULL,
  created_by UUID NOT NULL REFERENCES users(id),
  submitted_at TIMESTAMPTZ,
  confirmed_by UUID REFERENCES users(id),
  confirmed_at TIMESTAMPTZ,
  reversal_of_id UUID,
  idempotency_key TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (clan_id, id),
  UNIQUE (clan_id, transaction_code),
  UNIQUE (clan_id, idempotency_key),
  FOREIGN KEY (clan_id, fund_id) REFERENCES funds(clan_id, id),
  FOREIGN KEY (clan_id, wallet_id) REFERENCES wallets(clan_id, id),
  FOREIGN KEY (clan_id, category_id) REFERENCES categories(clan_id, id),
  FOREIGN KEY (clan_id, person_id) REFERENCES persons(clan_id, id),
  FOREIGN KEY (clan_id, campaign_id) REFERENCES campaigns(clan_id, id),
  FOREIGN KEY (clan_id, reversal_of_id) REFERENCES transactions(clan_id, id)
);

CREATE TABLE transfers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  from_wallet_id UUID NOT NULL,
  to_wallet_id UUID NOT NULL,
  amount BIGINT NOT NULL CHECK (amount > 0),
  status TEXT NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING','CONFIRMED','REJECTED','REVERSED')),
  description TEXT,
  created_by UUID NOT NULL REFERENCES users(id),
  confirmed_by UUID REFERENCES users(id),
  confirmed_at TIMESTAMPTZ,
  idempotency_key TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (clan_id, id),
  UNIQUE (clan_id, idempotency_key),
  CHECK (from_wallet_id <> to_wallet_id),
  FOREIGN KEY (clan_id, from_wallet_id) REFERENCES wallets(clan_id, id),
  FOREIGN KEY (clan_id, to_wallet_id) REFERENCES wallets(clan_id, id)
);

CREATE TABLE approvals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  transaction_id UUID NOT NULL,
  approver_user_id UUID NOT NULL REFERENCES users(id),
  decision TEXT NOT NULL CHECK (decision IN ('APPROVED','REJECTED')),
  note TEXT,
  decided_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  FOREIGN KEY (clan_id, transaction_id) REFERENCES transactions(clan_id, id)
);

CREATE TABLE attachments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  transaction_id UUID,
  object_key TEXT NOT NULL,
  file_name TEXT NOT NULL,
  mime_type TEXT NOT NULL,
  size_bytes BIGINT NOT NULL CHECK (size_bytes > 0),
  uploaded_by UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  FOREIGN KEY (clan_id, transaction_id) REFERENCES transactions(clan_id, id)
);

CREATE TABLE accounting_periods (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  name TEXT NOT NULL,
  starts_on DATE NOT NULL,
  ends_on DATE NOT NULL,
  status TEXT NOT NULL DEFAULT 'OPEN' CHECK (status IN ('OPEN','CLOSED')),
  closed_by UUID REFERENCES users(id),
  closed_at TIMESTAMPTZ,
  reopened_by UUID REFERENCES users(id),
  reopened_at TIMESTAMPTZ,
  reopen_reason TEXT,
  UNIQUE (clan_id, id),
  CHECK (ends_on >= starts_on)
);

CREATE TABLE opening_balances (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID NOT NULL REFERENCES clans(id),
  wallet_id UUID NOT NULL,
  amount BIGINT NOT NULL,
  effective_at TIMESTAMPTZ NOT NULL,
  approved_by UUID NOT NULL REFERENCES users(id),
  evidence_attachment_id UUID,
  FOREIGN KEY (clan_id, wallet_id) REFERENCES wallets(clan_id, id)
);

CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clan_id UUID REFERENCES clans(id),
  actor_user_id UUID REFERENCES users(id),
  action TEXT NOT NULL,
  entity_type TEXT NOT NULL,
  entity_id UUID,
  before_data JSONB,
  after_data JSONB,
  reason TEXT,
  request_id TEXT,
  ip_hash TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_transactions_clan_date ON transactions(clan_id, occurred_at DESC);
CREATE INDEX idx_transactions_clan_status ON transactions(clan_id, status);
CREATE INDEX idx_transactions_clan_fund ON transactions(clan_id, fund_id, occurred_at DESC);
CREATE INDEX idx_memberships_user_status ON memberships(user_id, status);
CREATE INDEX idx_audit_logs_clan_created ON audit_logs(clan_id, created_at DESC);

-- TODO before production:
-- 1) Enable and force RLS on every tenant table.
-- 2) Add policies using a server-set tenant context.
-- 3) Add immutable audit protections and transaction state transition triggers.
-- 4) Add atomic ledger posting for transfers and reversals.
-- 5) Add partial unique indexes for nullable idempotency keys if required by chosen semantics.
