"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { z } from "zod";
import { createClient } from "@/lib/supabase/server";

const clanSchema = z.object({ name: z.string().trim().min(2).max(120) });
const transactionSchema = z.object({
  clanId: z.string().uuid(), direction: z.enum(["INCOME", "EXPENSE"]),
  amount: z.coerce.number().int().positive().max(9_000_000_000_000),
  description: z.string().trim().min(2).max(500),
  occurredAt: z.string().min(10), fundId: z.string().uuid(), walletId: z.string().uuid(),
  categoryId: z.string().uuid()
});

export async function createClan(formData: FormData) {
  const parsed = clanSchema.safeParse({ name: formData.get("name") });
  if (!parsed.success) throw new Error("Tên dòng họ không hợp lệ.");
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/login");
  const slug = `dong-ho-${crypto.randomUUID().slice(0, 8)}`;
  const { data: clan, error } = await supabase.from("clans").insert({ name: parsed.data.name, slug, created_by: user.id }).select("id").single();
  if (error) throw new Error(error.message);
  const { error: memberError } = await supabase.from("memberships").insert({ clan_id: clan.id, user_id: user.id, role: "CLAN_ADMIN", status: "ACTIVE", joined_at: new Date().toISOString() });
  if (memberError) throw new Error(memberError.message);
  const { data: fund, error: fundError } = await supabase.from("funds").insert({ clan_id: clan.id, name: "Quỹ chung" }).select("id").single();
  if (fundError) throw new Error(fundError.message);
  const { data: wallet, error: walletError } = await supabase.from("wallets").insert({ clan_id: clan.id, fund_id: fund.id, name: "Tiền mặt", wallet_type: "CASH" }).select("id").single();
  if (walletError) throw new Error(walletError.message);
  await supabase.from("categories").insert([
    { clan_id: clan.id, direction: "INCOME", name: "Đóng góp" },
    { clan_id: clan.id, direction: "INCOME", name: "Ủng hộ" },
    { clan_id: clan.id, direction: "EXPENSE", name: "Chi hoạt động" },
    { clan_id: clan.id, direction: "EXPENSE", name: "Xây dựng" }
  ]);
  revalidatePath("/dashboard");
  redirect(`/dashboard?clan=${clan.id}`);
}

export async function createTransaction(formData: FormData) {
  const parsed = transactionSchema.safeParse(Object.fromEntries(formData.entries()));
  if (!parsed.success) throw new Error("Thông tin giao dịch chưa hợp lệ.");
  const v = parsed.data;
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/login");
  const { data: membership } = await supabase.from("memberships").select("id,role").eq("clan_id", v.clanId).eq("user_id", user.id).eq("status", "ACTIVE").maybeSingle();
  if (!membership || !["CLAN_ADMIN","CLAN_HEAD","TREASURER"].includes(membership.role)) throw new Error("Bạn không có quyền ghi sổ dòng họ này.");
  const { error } = await supabase.from("transactions").insert({
    clan_id: v.clanId, direction: v.direction, amount: v.amount, description: v.description,
    occurred_at: new Date(v.occurredAt).toISOString(), fund_id: v.fundId, wallet_id: v.walletId,
    category_id: v.categoryId, transaction_code: `GD-${Date.now()}`, status: "CONFIRMED", created_by: user.id,
    confirmed_by: user.id, confirmed_at: new Date().toISOString(), idempotency_key: crypto.randomUUID()
  });
  if (error) throw new Error(error.message);
  revalidatePath("/dashboard");
  revalidatePath("/ledger");
  redirect(`/ledger?clan=${v.clanId}`);
}

export async function signOut() {
  const supabase = await createClient();
  await supabase.auth.signOut();
  redirect("/login");
}