import Link from "next/link";
import { redirect } from "next/navigation";
import { ArrowDownLeft, ArrowUpRight, BookOpen, Plus, Wallet, Users, FileText, LogOut } from "lucide-react";
import { createClient } from "@/lib/supabase/server";
import { createClan, signOut } from "@/app/actions";

type Search = Promise<{ clan?: string }>;

export default async function Dashboard({ searchParams }: { searchParams: Search }) {
  const params = await searchParams;
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/login");
  const { data: memberships } = await supabase.from("memberships").select("clan_id,role,clans(id,name)").eq("user_id", user.id).eq("status", "ACTIVE");
  const clanRows = (memberships ?? []).map((m: any) => ({ id: m.clans?.id ?? m.clan_id, name: m.clans?.name ?? "Dòng họ", role: m.role })).filter((m: any) => m.id);
  const active = clanRows.find((c: any) => c.id === params.clan) ?? clanRows[0];
  if (!active) return <main className="container-app py-12 max-w-xl"><div className="panel p-8"><div className="rounded-xl bg-forest text-white p-3 inline-flex"><BookOpen /></div><h1 className="text-2xl font-bold mt-5">Tạo dòng họ đầu tiên</h1><p className="muted mt-2">Bạn chưa tham gia dòng họ nào. Hãy tạo không gian quản lý quỹ riêng.</p><form action={createClan} className="mt-6 space-y-3"><input name="name" required minLength={2} className="field" placeholder="Ví dụ: Dòng họ Nguyễn Văn" /><button className="btn btn-primary w-full">Tạo dòng họ</button></form><form action={signOut} className="mt-4"><button className="text-sm muted">Đăng xuất</button></form></div></main>;
  const { data: funds } = await supabase.from("funds").select("id,name").eq("clan_id", active.id);
  const { data: wallets } = await supabase.from("wallets").select("id,name,fund_id").eq("clan_id", active.id);
  const { data: categories } = await supabase.from("categories").select("id,name,direction").eq("clan_id", active.id);
  const { data: transactions } = await supabase.from("transactions").select("id,direction,amount,description,occurred_at,status").eq("clan_id", active.id).eq("status", "CONFIRMED").order("occurred_at", { ascending: false }).limit(6);
  const income = (transactions ?? []).filter(t => t.direction === "INCOME").reduce((s,t) => s + Number(t.amount),0);
  const expense = (transactions ?? []).filter(t => t.direction === "EXPENSE").reduce((s,t) => s + Number(t.amount),0);
  const fmt = (n: number) => new Intl.NumberFormat("vi-VN").format(n) + " ₫";
  return <main className="min-h-screen pb-12">
    <header className="bg-forest text-white"><div className="container-app py-5 flex items-center justify-between gap-4"><Link href="/dashboard" className="flex items-center gap-3 font-bold text-lg"><span className="bg-white/10 p-2 rounded-xl"><BookOpen /></span>Sổ Quỹ Dòng Họ</Link><form action={signOut}><button className="text-sm text-white/75 flex items-center gap-2"><LogOut size={16}/> Đăng xuất</button></form></div></header>
    <div className="container-app pt-8">
      <div className="flex flex-wrap justify-between items-end gap-4"><div><p className="text-sm text-gold font-semibold">TỔNG QUAN TÀI CHÍNH</p><h1 className="text-3xl font-bold mt-1">{active.name}</h1><p className="muted mt-2 text-sm">Vai trò: {active.role === "CLAN_ADMIN" ? "Quản trị dòng họ" : active.role}</p></div>
      <div className="flex flex-wrap gap-2"><Link href={`/ledger?clan=${active.id}`} className="btn btn-soft"><FileText size={17}/> Sổ giao dịch</Link><Link href={`/transaction/new?clan=${active.id}`} className="btn btn-primary"><Plus size={17}/> Ghi giao dịch</Link></div></div>
      {clanRows.length > 1 && <div className="mt-5 flex flex-wrap gap-2">{clanRows.map((c:any)=><Link key={c.id} href={`/dashboard?clan=${c.id}`} className={`text-sm rounded-full px-4 py-2 border ${c.id===active.id?"bg-forest text-white border-forest":"bg-white border-gray-200"}`}>{c.name}</Link>)}</div>}
      <section className="grid md:grid-cols-3 gap-4 mt-7">
        <div className="panel p-5 md:col-span-1 bg-forest text-white border-forest"><p className="text-white/70 text-sm">Số dư phát sinh gần đây*</p><p className="text-3xl font-bold mt-3">{fmt(income-expense)}</p><p className="text-xs text-white/60 mt-3">*Tạm tính từ 6 giao dịch gần nhất, chưa thay thế báo cáo số dư toàn kỳ.</p></div>
        <div className="panel p-5"><div className="flex items-center gap-2 text-emerald-700"><ArrowDownLeft size={18}/><span className="text-sm font-semibold">Tổng thu (6 giao dịch)</span></div><p className="text-2xl font-bold mt-4">{fmt(income)}</p></div>
        <div className="panel p-5"><div className="flex items-center gap-2 text-red-700"><ArrowUpRight size={18}/><span className="text-sm font-semibold">Tổng chi (6 giao dịch)</span></div><p className="text-2xl font-bold mt-4">{fmt(expense)}</p></div>
      </section>
      <section className="grid lg:grid-cols-[1.4fr_.8fr] gap-5 mt-6">
        <div className="panel p-5"><div className="flex justify-between items-center"><h2 className="font-bold text-lg">Giao dịch gần đây</h2><Link className="text-sm text-forest font-semibold" href={`/ledger?clan=${active.id}`}>Xem tất cả</Link></div>
          {!transactions?.length ? <div className="py-12 text-center"><Wallet className="mx-auto text-gray-300" size={34}/><p className="font-semibold mt-3">Chưa có giao dịch</p><p className="muted text-sm mt-1">Ghi nhận khoản thu hoặc chi đầu tiên của dòng họ.</p><Link href={`/transaction/new?clan=${active.id}`} className="btn btn-primary mt-4">Tạo giao dịch</Link></div> :
          <div className="mt-4 divide-y">{transactions.map(t=><div key={t.id} className="py-3 flex justify-between gap-3"><div><p className="font-medium">{t.description}</p><p className="muted text-xs mt-1">{new Date(t.occurred_at).toLocaleDateString("vi-VN")}</p></div><p className={`font-bold whitespace-nowrap ${t.direction==="INCOME"?"text-emerald-700":"text-red-700"}`}>{t.direction==="INCOME"?"+":"−"}{fmt(Number(t.amount))}</p></div>)}</div>}
        </div>
        <div className="space-y-5"><div className="panel p-5"><h2 className="font-bold">Các quỹ</h2>{funds?.length ? <div className="mt-3 space-y-2">{funds.map(f=><div key={f.id} className="flex items-center gap-2 text-sm"><Wallet size={16} className="text-gold"/>{f.name}</div>)}</div>:<p className="muted text-sm mt-3">Chưa có quỹ.</p>}</div>
        <div className="panel p-5"><h2 className="font-bold">Danh mục</h2><p className="muted text-sm mt-2">{categories?.length ?? 0} danh mục thu/chi đã thiết lập.</p><p className="muted text-sm mt-3 flex items-center gap-2"><Users size={16}/> {memberships?.length ?? 0} thành viên quản trị bạn có quyền xem.</p></div></div>
      </section>
    </div>
  </main>;
}