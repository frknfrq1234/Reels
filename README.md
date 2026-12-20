# Sameer Kashmiri Tour and Travels

A premium, responsive Kashmir travel website with a Supabase-backed owner dashboard at `/admin`. The public website and admin panel share one database; published content refreshes live through Supabase Realtime. The project is a React + TypeScript + Vite application.

## Run locally

```bash
npm install
npm run dev
```

The public website works in preview mode without Supabase, using clearly sample/fallback destination and tour content. To enable secure admin login, durable customer enquiries, uploads and live content publishing, configure Supabase as below.

## Supabase setup (required for live backend)

1. Create a Supabase project.
2. Copy `.env.example` to `.env` and fill in the project URL and **public anon/publishable key**. Never put the `service_role` secret in Vite/client code.
3. Run [`supabase/schema.sql`](supabase/schema.sql) in the Supabase SQL editor. This creates the database tables, secure RLS policies, media bucket, initial business details and listed opening hours.
4. In Supabase Authentication, create the business administrator account. Copy its auth user UUID and add it to the allowlist from SQL Editor:

   ```sql
   insert into public.admin_users(user_id) values ('AUTH_USER_UUID');
   ```

5. Restart the Vite server and open `/admin`.

No admin account or password is pre-seeded in the app. Only Auth users explicitly added to `admin_users` can manage website content. RLS limits public reads to published records and permits public enquiry inserts only as `pending`; enquiry reads and all content writes require an authorized authenticated admin.

## Admin capabilities

- Secure Supabase Auth sign-in; admin-only policies enforced by RLS.
- Dashboard counts for total, pending and confirmed enquiries, and packages.
- Add, edit, delete and publish/draft tour packages, destinations, vehicles, gallery items, testimonials and homepage banners.
- Manage business/contact/SEO settings and weekly opening hours.
- Upload photos to Supabase Storage or save a public image URL.
- View enquiries, update pending/contacted/confirmed status, contact the customer's phone via WhatsApp, or delete the enquiry.
- Content changes are saved to Supabase and immediately trigger public-site refreshes. Realtime subscriptions also keep public pages and dashboard views fresh.

## Content accuracy

- Tour pricing is request-only until the business confirms actual prices. Sample/fallback content is not a quote.
- Vehicle availability, seating and details are not assumed; the owner can publish confirmed details in Admin.
- No owner biography, registration number, hotel partnership, customer review or rating is fabricated. Google and Magicpin review totals are not shown as Google review data.
- Google Maps is linked for directions and the contact page embeds an address search; the site does not claim Google Business Profile synchronisation.
- Booking form submissions are enquiries, not confirmed reservations. The owner confirms arrangements directly.
- Owner should verify business hours and contact details before launch.

## Main files

- `src/site.tsx` — public pages, booking form, Supabase admin panel.
- `src/data.ts` — shared database client, default preview content and data helpers.
- `src/style.css` — responsive visual system and layouts.
- `supabase/schema.sql` — database, RLS, media bucket and initial business settings.
- `.env.example` — Supabase client configuration template.
- `robots.txt`, `sitemap.xml` — crawler guidance (update the sitemap origin when deployment URL changes).

## Build and preview

```bash
npm run build
npm run preview -- --host 0.0.0.0
```

`/admin` is a client-side route and works with the Vite dev/preview servers. The production build emits a `404.html` SPA fallback for static hosting such as GitHub Pages; use a root deployment or update sitemap URLs if the deployment location changes.

## Other repository content

`pizza/` remains the separate Khan Restaurant site and its existing static admin implementation. The legacy root Asif Electricals site files and promotional reel media are retained as repository assets; the root `index.html` now serves this travel website.
