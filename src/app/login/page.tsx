"use client";

import { useState } from "react";
import { createClient } from "@/lib/supabase/client";
import { BookOpen, ShieldCheck } from "lucide-react";

export default function LoginPage() {
  const [email, setEmail] = useState("");
  const [busy, setBusy] = useState(false);
  const [sent, setSent] = useState(false);
  const [error, setError] = useState("");
  async function submit(e: React.FormEvent) {
    e.preventDefault(); setBusy(true); setError("");
    try {
      const supabase = createClient();
      const { error } = await supabase.auth.signInWithOtp({
        email,
        options: { emailRedirectTo: `${window.location.origin}/auth/callback?next=/dashboard` }
      });
      if (error) throw error;
      setSent(true);
    } catch (err) { setError(err instanceof Error ? err.message : "Không gửi được mã đăng nhập."); }
    finally { setBusy(false); }
  }
  return <main className="min-h-screen grid lg:grid-cols-2">
    <section className="hidden lg:flex bg-forest text-white p-16 flex-col justify-between">
      <div className="flex items-center gap-3"><div className="rounded-xl bg-white/10 p-3"><BookOpen /></div><span className="text-xl font-bold">Sổ Quỹ Dòng Họ</span></div>
      <div><p className="text-gold font-semibold mb-4">MINH BẠCH • TIN CẬY • BỀN VỮNG</p><h1 className="text-5xl font-bold leading-tight max-w-xl">Giữ gìn tài chính dòng họ bằng sự minh bạch.</h1><p className="mt-6 text-white/70 max-w-lg leading-7">Một nơi chung để ghi nhận đóng góp, quản lý thu chi và bàn giao quỹ rõ ràng qua từng thế hệ.</p></div>
      <p className="text-sm text-white/50">SoQuyDongHo · Phiên bản thử nghiệm</p>
    </section>
    <section className="flex items-center justify-center p-6">
      <div className="w-full max-w-md">
        <div className="lg:hidden flex items-center gap-3 mb-12"><div className="rounded-xl bg-forest text-white p-3"><BookOpen /></div><span className="text-xl font-bold">Sổ Quỹ Dòng Họ</span></div>
        <p className="text-sm font-semibold text-gold tracking-wide">CHÀO MỪNG BẠN</p><h2 className="text-3xl font-bold mt-2">Đăng nhập</h2><p className="muted mt-3 leading-6">Nhập email để nhận liên kết đăng nhập an toàn. Bạn không cần nhớ mật khẩu.</p>
        {sent ? <div className="panel p-5 mt-8"><div className="text-forest flex items-center gap-2 font-semibold"><ShieldCheck /> Đã gửi liên kết đăng nhập</div><p className="muted mt-3 text-sm">Kiểm tra hộp thư <b>{email}</b> và mở liên kết để tiếp tục.</p><button className="btn btn-soft mt-5 w-full" onClick={() => setSent(false)}>Dùng email khác</button></div> :
        <form onSubmit={submit} className="mt-8 space-y-4"><label className="block text-sm font-semibold">Email</label><input className="field" type="email" required value={email} onChange={e => setEmail(e.target.value)} placeholder="ten@email.com" />{error && <p className="text-sm text-red-600">{error}</p>}<button disabled={busy} className="btn btn-primary w-full disabled:opacity-60">{busy ? "Đang gửi..." : "Gửi liên kết đăng nhập"}</button></form>}
        <p className="text-xs muted mt-8 flex gap-2"><ShieldCheck size={16} /> Dữ liệu tài chính chỉ hiển thị cho thành viên được cấp quyền trong dòng họ.</p>
      </div>
    </section>
  </main>;
}