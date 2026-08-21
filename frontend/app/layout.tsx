import './globals.css';
import { ReactNode } from 'react';

export const metadata = {
  title: 'Cloud Task Platform',
  description: 'A simple SaaS task management app',
};

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
