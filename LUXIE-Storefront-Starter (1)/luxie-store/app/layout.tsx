import './globals.css';
import type { Metadata } from 'next';
import { CartProvider } from '@/components/cart';
export const metadata: Metadata = { title: 'LUXIE — Less Noise. More Style.', description: 'Premium streetwear, designed to make a statement without the noise.' };
export default function RootLayout({children}:{children:React.ReactNode}) { return <html lang="en"><body><CartProvider>{children}</CartProvider></body></html>; }
