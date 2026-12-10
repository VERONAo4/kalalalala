# LUXIE — premium streetwear storefront

A Next.js + TypeScript starter implementing the LUXIE visual storefront, responsive home page, product listing/search/category/price sorting, product detail with size/colour selection, and a persistent browser cart.

## Important status — read before launch

This is a functional **storefront foundation**, not yet a production-ready commerce platform. The supplied brief explicitly requires real business data and verified integrations. To avoid pretending that systems work when they do not:
- Product examples and image URLs in `data/products.ts` are **preview content**. Replace them with real LUXIE catalogue data and owned/licensed product photography before publishing.
- Prices are illustrative preview values, not approved retail prices.
- Customer login, wishlist sync, admin CRUD, server-side checkout, Razorpay, Shiprocket, email, returns/refunds, real reviews, GST invoices, analytics and support ticket workflows are not enabled.
- The checkout button is deliberately disabled as a real purchase path. Do not accept customer payments until server-side payment creation, signature verification, webhook verification, stock reservation and order reconciliation are implemented and tested.
- `/admin` is a placeholder and must not be treated as a secure admin system.

## Requirements

- Windows 10/11
- Node.js 20.11+ (LTS recommended)
- npm
- A code editor such as VS Code

## Run locally

1. Extract the ZIP.
2. Open the extracted `luxie-store` folder in VS Code.
3. In VS Code choose **Terminal → New Terminal**.
4. Run:

   ```bash
   npm install
   copy .env.example .env.local
   npm run dev
   ```

5. Open http://localhost:3000.

If `copy` is unavailable in PowerShell, use `Copy-Item .env.example .env.local`.

## Configure Supabase (next phase)

1. Create a Supabase project.
2. Open SQL Editor and run `supabase/schema.sql`.
3. Configure Auth providers, email templates, redirect URLs and MFA for administrators.
4. Add project URL and anon key to `.env.local`.
5. Add strict RLS policies for each table. The schema enables RLS on customer-owned tables but intentionally does not invent an administrator identity or broad write policies.
6. Build server-only APIs for product CRUD, order creation, stock reservation, coupon validation, and payment operations. Keep service-role keys out of browser bundles.

## Payment and shipping go-live requirements

**Razorpay:** create a business account and complete onboarding/KYC. Use test keys first. Create payment orders on the server, verify `razorpay_signature` server-side, verify webhook signatures using the raw request body, make webhook handlers idempotent, and reconcile payment status before changing an order to paid. Never trust a client redirect.

**Shiprocket:** create and verify a merchant account, configure pickup address, package dimensions/weights, serviceability and credentials. Create shipments only for eligible paid/COD-confirmed orders; persist provider shipment IDs and consume authenticated webhook updates. Never display fabricated tracking.

**Email:** configure Brevo (or equivalent), authenticate the sending domain (SPF/DKIM/DMARC), store the API key server-side, and implement unsubscribe/consent handling.

## Deployment

1. Push this folder to a private/public Git repository.
2. Import the repository into Vercel.
3. Add environment variables from `.env.example` in Vercel Project Settings.
4. Deploy a preview first, test all flows, then connect the production domain.
5. Configure HTTPS, security headers, error monitoring, backups, privacy/legal pages and operational support.
6. Do not enable live payment keys until the full launch checklist below is complete.

## Launch checklist

- [ ] Replace preview catalogue, sample pricing and image URLs with approved real products, SKUs, variants and inventory.
- [ ] Confirm product fabric composition, size chart, care details and delivery estimates.
- [ ] Supabase Auth email verification, reset, session rules and account deletion.
- [ ] RLS tests proving customers cannot read or modify other customers' records.
- [ ] Server-side admin role checks and administrator MFA.
- [ ] Server-side cart validation, coupon validation, atomic stock decrement and order creation.
- [ ] Razorpay test-mode success/failure/refund and webhook signature/idempotency tests.
- [ ] Shiprocket sandbox/integration tests and genuine tracking.
- [ ] Email deliverability and unsubscribe tests.
- [ ] Return/cancellation policy, privacy policy, terms, shipping policy and contact information reviewed for the actual business.
- [ ] GST/invoice settings confirmed by the business's tax professional, where applicable.
- [ ] Mobile, accessibility, performance, security and backup testing.
- [ ] Live payment switch only after end-to-end sign-off.

## Folder map

- `app/` — Next.js routes and global styles
- `components/` — header, product cards and cart state
- `data/products.ts` — preview catalogue to replace
- `supabase/schema.sql` — initial relational schema
- `.env.example` — integration configuration names
