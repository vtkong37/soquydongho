import Link from "next/link";
import { redirect } from "next/navigation";
import { createTransaction } from "@/app/actions";
import { createClient } from "@/lib/supabase/server";

export default async function NewTransaction({ searchParams }: { searchParams: Promise<{ clan?: string; direction?: string }> }) {
  const params = await searchParams;
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/login");
  const { data: memberships } = await supabase.from("memberships").select("clan_id,role,clans(name)").eq("user_id", user.id).eq("status","ACTIVE");
  const member: any = memberships?.find(m => m.clan_id === params.clan) ?? memberships?.[0];
  if (!member) redirect("/dashboard");
  if (!["CLAN_ADMIN","CLAN_HEAD","TREASURER"].includes(member.role)) return <main className="container-app py-10"><p>Bạn chưa được cấp quyền ghi sổ.</p><Link href="/dashboard">Quay lại</Link></main>;
  const clanId = member.clan_id;
  const [{ data: funds }, { data: wallets }, { data: categories }] = await Promise.all([
    supabase.from("funds").select("id,name").eq("clan_id",clanId).eq("status","ACTIVE"),
    supabase.from("wallets").select("id,name,fund_id").eq("clan_id",clanId).eq("status","ACTIVE"),
    supabase.from("categories").select("id,name,direction").eq("clan_id",clanId).eq("status","ACTIVE")
  ]);
  const direction = params.direction === "EXPENSE" ? "EXPENSE" : "INCOME";
  const relevant = categories?.filter(c=>c.direction===direction) ?? [];
  return <main className="container-app py-8 max-w-2xl"><Link href={`/dashboard?clan=${clanId}`} className="text-sm text-forest font-semibold">← Quay lại tổng quan</Link><div className="panel p-6 mt-4"><p className="text-sm text-gold font-bold">SỔ QUỸ DÒNG HỌ</p><h1 className="text-2xl font-bold mt-1">Ghi nhận giao dịch</h1><p className="muted text-sm mt-2">Dòng họ: {member.clans?.name}</p>
  <form action={createTransaction} className="mt-6 space-y-4">
    <input type="hidden" name="clanId" value={clanId}/>
    <div><label className="block text-sm font-semibold mb-2">Loại giao dịch</label><select className="field" name="direction" defaultValue={direction}><option value="INCOME">Thu tiền</option><option value="EXPENSE">Chi tiền</option></select></div>
    <div><label className="block text-sm font-semibold mb-2">Số tiền (VND)</label><input className="field" type="number" name="amount" min="1" step="1" required placeholder="Ví dụ: 5000000"/></div>
    <div><label className="block text-sm font-semibold mb-2">Nội dung</label><input className="field" name="description" required minLength={2} placeholder="Ví dụ: Công đức xây dựng nhà thờ họ"/></div>
    <div><label className="block text-sm font-semibold mb-2">Ngày giao dịch</label><input className="field" type="date" name="occurredAt" required defaultValue={new Date().toISOString().slice(0,10)}/></div>
    <div><label className="block text-sm font-semibold mb-2">Quỹ</label><select className="field" name="fundId" required>{funds?.map(f=><option key={f.id} value={f.id}>{f.name}</option>)}</select></div>
    <div><label className="block text-sm font-semibold mb-2">Ví tiền</label><select className="field" name="walletId" required>{wallets?.map(w=><option key={w.id} value={w.id}>{w.name}</option>)}</select></div>
    <div><label className="block text-sm font-semibold mb-2">Danh mục</label><select className="field" name="categoryId" required>{relevant.map(c=><option key={c.id} value={c.id}>{c.name}</option>)}</select></div>
    <p className="text-xs muted">Bản MVP hiện xác nhận giao dịch ngay khi lưu. Quy trình chờ duyệt, chứng từ và kiểm soát số dư sẽ được bổ sung ở các bước tiếp theo.</p>
    <button className="btn btn-primary w-full">Lưu vào sổ quỹ</button>
  </form></div></main>;
}