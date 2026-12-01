-- SoQuyDongHo MVP: auth profile sync, tenant RLS and starter policies.
-- Apply after 001_initial_schema.sql in a Supabase project.
-- Security review and integration tests are required before production.

CREATE OR REPLACE FUNCTION public.handle_new_auth_user()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  INSERT INTO public.users (id, email, phone_e164, display_name)
  VALUES (NEW.id, NEW.email, NEW.phone,
    COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'name',
      split_part(COALESCE(NEW.email, NEW.phone, 'Thanh vien'), '@', 1)))
  ON CONFLICT (id) DO UPDATE SET email=EXCLUDED.email, phone_e164=EXCLUDED.phone_e164;
  RETURN NEW;
END; $$;

DROP TRIGGER IF EXISTS on_auth_user_created_soquy ON auth.users;
CREATE TRIGGER on_auth_user_created_soquy AFTER INSERT OR UPDATE OF email, phone ON auth.users
FOR EACH ROW EXECUTE FUNCTION public.handle_new_auth_user();

-- Backfill users that already existed before installing this trigger.
INSERT INTO public.users (id,email,phone_e164,display_name)
SELECT id,email,phone,COALESCE(raw_user_meta_data->>'full_name',raw_user_meta_data->>'name',
  split_part(COALESCE(email,phone,'Thanh vien'),'@',1))
FROM auth.users
ON CONFLICT (id) DO UPDATE SET email=EXCLUDED.email, phone_e164=EXCLUDED.phone_e164;

CREATE OR REPLACE FUNCTION public.is_clan_member(target_clan UUID)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path=public AS $$
 SELECT EXISTS(SELECT 1 FROM public.memberships m WHERE m.clan_id=target_clan
 AND m.user_id=auth.uid() AND m.status='ACTIVE');
$$;
CREATE OR REPLACE FUNCTION public.has_clan_role(target_clan UUID, allowed_roles TEXT[])
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path=public AS $$
 SELECT EXISTS(SELECT 1 FROM public.memberships m WHERE m.clan_id=target_clan
 AND m.user_id=auth.uid() AND m.status='ACTIVE' AND m.role=ANY(allowed_roles));
$$;

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.clans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.memberships ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.branches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.households ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.persons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.funds ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.campaigns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pledges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transfers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.approvals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attachments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.accounting_periods ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.opening_balances ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY users_read_self ON public.users FOR SELECT TO authenticated USING(id=auth.uid());
CREATE POLICY users_update_self ON public.users FOR UPDATE TO authenticated USING(id=auth.uid()) WITH CHECK(id=auth.uid());

CREATE POLICY clans_read_member ON public.clans FOR SELECT TO authenticated USING(public.is_clan_member(id) OR created_by=auth.uid());
CREATE POLICY clans_create_self ON public.clans FOR INSERT TO authenticated WITH CHECK(created_by=auth.uid());
CREATE POLICY clans_update_admin ON public.clans FOR UPDATE TO authenticated USING(public.has_clan_role(id,ARRAY['CLAN_ADMIN'])) WITH CHECK(public.has_clan_role(id,ARRAY['CLAN_ADMIN']));

CREATE POLICY memberships_read_clan ON public.memberships FOR SELECT TO authenticated USING(public.is_clan_member(clan_id) OR user_id=auth.uid());
CREATE POLICY memberships_create_owner ON public.memberships FOR INSERT TO authenticated WITH CHECK(
 user_id=auth.uid() AND EXISTS(SELECT 1 FROM public.clans c WHERE c.id=clan_id AND c.created_by=auth.uid()));
CREATE POLICY memberships_admin_update ON public.memberships FOR UPDATE TO authenticated
 USING(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN'])) WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN']));

DO $policies$
DECLARE t TEXT;
BEGIN
 FOREACH t IN ARRAY ARRAY['branches','households','persons','funds','wallets','categories','campaigns','pledges','transactions','transfers','approvals','attachments','accounting_periods','opening_balances','audit_logs']
 LOOP
  EXECUTE format('CREATE POLICY %I ON public.%I FOR SELECT TO authenticated USING(public.is_clan_member(clan_id))',t||'_read_member',t);
 END LOOP;
END $policies$;

CREATE POLICY branches_admin_write ON public.branches FOR ALL TO authenticated
 USING(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN'])) WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN']));
CREATE POLICY households_admin_write ON public.households FOR ALL TO authenticated
 USING(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN','BRANCH_HEAD'])) WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN','BRANCH_HEAD']));
CREATE POLICY persons_admin_write ON public.persons FOR ALL TO authenticated
 USING(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN','BRANCH_HEAD','TREASURER'])) WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN','BRANCH_HEAD','TREASURER']));
CREATE POLICY funds_admin_write ON public.funds FOR ALL TO authenticated
 USING(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN'])) WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN']));
CREATE POLICY wallets_admin_write ON public.wallets FOR ALL TO authenticated
 USING(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN'])) WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN']));
CREATE POLICY categories_admin_write ON public.categories FOR ALL TO authenticated
 USING(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN'])) WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN']));
CREATE POLICY campaigns_admin_write ON public.campaigns FOR ALL TO authenticated
 USING(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN','TREASURER'])) WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN','TREASURER']));
CREATE POLICY pledges_treasurer_write ON public.pledges FOR ALL TO authenticated
 USING(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN','CLAN_HEAD','TREASURER','BRANCH_HEAD']))
 WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN','CLAN_HEAD','TREASURER','BRANCH_HEAD']));
CREATE POLICY transactions_treasurer_insert ON public.transactions FOR INSERT TO authenticated
 WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN','CLAN_HEAD','TREASURER']) AND created_by=auth.uid());
CREATE POLICY transfers_treasurer_insert ON public.transfers FOR INSERT TO authenticated
 WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN','CLAN_HEAD','TREASURER']) AND created_by=auth.uid());
CREATE POLICY approvals_authorized_insert ON public.approvals FOR INSERT TO authenticated
 WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN','CLAN_HEAD']) AND approver_user_id=auth.uid());
CREATE POLICY attachments_treasurer_insert ON public.attachments FOR INSERT TO authenticated
 WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN','CLAN_HEAD','TREASURER']) AND uploaded_by=auth.uid());
CREATE POLICY periods_admin_write ON public.accounting_periods FOR ALL TO authenticated
 USING(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN'])) WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN']));
CREATE POLICY opening_balance_admin_insert ON public.opening_balances FOR INSERT TO authenticated
 WITH CHECK(public.has_clan_role(clan_id,ARRAY['CLAN_ADMIN','CLAN_HEAD']) AND approved_by=auth.uid());

-- No client UPDATE/DELETE policy for confirmed transactions or audit records.
-- A trusted atomic posting workflow must implement approval, reversal, transfer,
-- balance checks and immutable audit events before real financial use.
