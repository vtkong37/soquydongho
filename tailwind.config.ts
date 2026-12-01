import type { Config } from "tailwindcss";
const config: Config = {
  content: ["./src/**/*.{js,ts,jsx,tsx,mdx}"],
  theme: { extend: { colors: { ink: "#20251f", forest: "#244c3b", gold: "#b58a43", paper: "#f7f7f2" }, boxShadow: { soft: "0 8px 30px rgba(30,45,35,.07)" } } },
  plugins: []
};
export default config;