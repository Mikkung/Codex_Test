import type { Metadata } from 'next';
import { Noto_Sans_Thai } from 'next/font/google';
import './globals.css';
const thai = Noto_Sans_Thai({ subsets: ['thai', 'latin'], variable: '--font-noto-sans-thai' });
export const metadata: Metadata = { title: 'TikTok Knowledge Affiliate Automation System', description: 'Thai TikTok affiliate content operations dashboard' };
export default function RootLayout({ children }: { children: React.ReactNode }) { return <html lang="th"><body className={`${thai.variable} font-sans`}>{children}</body></html>; }
