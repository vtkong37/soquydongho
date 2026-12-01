import type { Metadata, Viewport } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Sổ Quỹ Dòng Họ",
  description: "Quản lý thu chi minh bạch cho dòng họ Việt Nam",
  manifest: "/manifest.webmanifest"
};
export const viewport: Viewport = { themeColor: "#244c3b", width: "device-width", initialScale: 1 };

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="vi"><body>{children}</body></html>;
}