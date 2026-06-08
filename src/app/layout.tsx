import type { Metadata } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import "./globals.css";
import { Toaster } from "@/components/ui/toaster";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  title: "Zaxo - Message & Call Freely. 100% Free Forever",
  description: "Zaxo is a free, secure, and beautiful messaging and calling app. End-to-end encrypted, stunning design, and completely free forever.",
  keywords: ["Zaxo", "messaging", "calling", "free", "encrypted", "chat", "WhatsApp alternative"],
  authors: [{ name: "Zaxo Team" }],
  icons: {
    icon: "/logo.svg",
  },
  openGraph: {
    title: "Zaxo - Message & Call Freely",
    description: "100% Free Forever. Secure, beautiful messaging and calling.",
    type: "website",
  },
  twitter: {
    card: "summary_large_image",
    title: "Zaxo - Message & Call Freely",
    description: "100% Free Forever. Secure, beautiful messaging and calling.",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en" className="dark" suppressHydrationWarning>
      <body
        className={`${geistSans.variable} ${geistMono.variable} antialiased bg-[#0F0F1A] text-white overflow-hidden`}
      >
        {children}
        <Toaster />
      </body>
    </html>
  );
}
