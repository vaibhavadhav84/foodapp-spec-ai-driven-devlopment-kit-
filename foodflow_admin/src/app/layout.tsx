import type { Metadata } from 'next';
import './globals.css';
import { Sidebar } from '@/components/Sidebar';
import { Header } from '@/components/Header';

export const metadata: Metadata = {
  title: 'FoodFlow Admin Portal — Multi-Business Food Ordering',
  description: 'Enterprise administration and analytics dashboard for the FoodFlow platform',
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body>
        <div className="app-layout">
          <Sidebar />
          <div className="main-content">
            <Header />
            <main className="page-container">{children}</main>
          </div>
        </div>
      </body>
    </html>
  );
}
