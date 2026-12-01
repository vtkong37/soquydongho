import Link from "next/link";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

export default async function Ledger({ searchParams }: { searchParams: Promise<{ clan?: string }> }) {
  const params = await searchParams;
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/login");
  const { data: memberships } = await supabase.from("memberships").select("clan_id,clans(name)").eq("user_id",user.id).eq("status","ACTIVE");
  const m: any = memberships?.find(x=>x.clan_id===params.clan) ?? memberships?.[0];
  if (!m) redirect("/dashboard");
  const { data: rows, error } = await supabase.from("transactions").select("id,direction,amount,description,occurred_at,status,transaction_code").eq("clan_id",m.clan_id).order("occurred_at",{ascending:false}).limit(200);
  const fmt=(n:number)=>new Intl.NumberFormat("vi-VN").format(n)+" ₫";
  return <main className="container-app py-8"><Link href={`/dashboard?clan=${m.clan_id}`} className="text-sm text-forest font-semibold">← Tổng quan</Link><div className="flex flex-wrap justify-between items-end gap-3 mt-4"><div><p className="text-sm text-gold font-bold">SỔ GIAO DỊCH</p><h1 className="text-3xl font-bold mt-1">{m.clans?.name}</h1></div><Link className="btn btn-primary" href={`/transaction/new?clan=${m.clan_id}`}>+ Ghi giao dịch</Link></div>
  <div className="panel mt-6 overflow-hidden"><div className="p-4 border-b font-semibold">Tối đa 200 giao dịch gần nhất</div>{error?<p className="p-5 text-red-600">{error.message}</p>:!rows?.length?<p className="p-10 text-center muted">Chưa có giao dịch nào.</p>:<div className="overflow-x-auto"><table className="w-full text-sm min-w-[650px]"><thead className="bg-gray-50 text-left muted"><tr><th className="p-4">Ngày</th><th className="p-4">Mã giao dịch</th><th className="p-4">Nội dung</th><th className="p-4">Trạng thái</th><th className="p-4 text-right">Số tiền</th></tr></thead><tbody className="divide-y">{rows.map(t=><tr key={t.id}><td className="p-4 whitespace-nowrap">{new Date(t.occurred_at).toLocaleDateString("vi-VN")}</td><td className="p-4 text-xs muted">{t.transaction_code}</td><td className="p-4 font-medium">{t.description}</td><td className="p-4">{t.status==="CONFIRMED"?"Đã xác nhận":t.status}</td><td className={`p-4 text-right font-bold whitespace-nowrap ${t.direction==="INCOME"?"text-emerald-700":"text-red-700"}`}>{t.direction==="INCOME"?"+":"−"}{fmt(Number(t.amount))}</td></tr>)}</tbody></table></div>}</div></main>;
}