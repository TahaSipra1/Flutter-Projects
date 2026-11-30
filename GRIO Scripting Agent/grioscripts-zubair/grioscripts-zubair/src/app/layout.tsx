import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "GRIO | Platform-Native Content Engine",
  description:
    "Platform-native, zero-slop script and content generation engine for founders across 14 networks.",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en" className="dark">
      <body className="min-h-screen bg-canvas text-textPrimary antialiased selection:bg-accentBlue/30 selection:text-textPrimary">
        {children}
      </body>
    </html>
  );
}
