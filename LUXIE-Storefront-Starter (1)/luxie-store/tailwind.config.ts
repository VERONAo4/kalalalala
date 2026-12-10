import type { Config } from 'tailwindcss';
export default { content: ['./app/**/*.{ts,tsx}', './components/**/*.{ts,tsx}'], theme: { extend: { colors: { forest: '#173b2d', ivory: '#f5f2e9', ink: '#171916' }, fontFamily: { display: ['Georgia', 'serif'] } } }, plugins: [] } satisfies Config;
