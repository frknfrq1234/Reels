-- Sameer Kashmiri Tour and Travels — Supabase schema
-- Run once in Supabase SQL Editor. Frontend uses only the project URL + anon key;
-- never put a service_role key in browser code.
create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
create or replace function public.is_site_admin() returns boolean
language sql stable security definer set search_path = public
as $$ select exists(select 1 from public.admin_users where user_id = auth.uid()); $$;
revoke all on function public.is_site_admin() from public;
grant execute on function public.is_site_admin() to anon, authenticated;

create table if not exists public.business_settings (
  id integer primary key default 1 check (id = 1), business_name text not null default 'Sameer Kashmiri Tour and Travels',
  tagline text, description text, address text, phone text, whatsapp text, email text,
  hero_title text, hero_subtitle text, hero_image text, seo_title text, seo_description text,
  published boolean not null default true, updated_at timestamptz not null default now()
);
create table if not exists public.tour_packages (
  id uuid primary key default gen_random_uuid(), title text not null unique, duration text, destinations text,
  price text, price_note text, image text, summary text, itinerary text, inclusions text, exclusions text,
  traveller_count text, published boolean not null default false, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.destinations (
  id uuid primary key default gen_random_uuid(), name text not null unique, region text, description text, image text,
  highlights text, published boolean not null default false, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.vehicles (
  id uuid primary key default gen_random_uuid(), name text not null, description text, image text, seating_capacity integer,
  availability_note text, published boolean not null default false, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.gallery_images (
  id uuid primary key default gen_random_uuid(), caption text, image_url text, alt_text text, category text,
  published boolean not null default false, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.testimonials (
  id uuid primary key default gen_random_uuid(), customer_name text, quote text, published boolean not null default false,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.website_banners (
  id uuid primary key default gen_random_uuid(), title text, subtitle text, image text,
  published boolean not null default false, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.business_hours (
  id uuid primary key default gen_random_uuid(), day text not null unique, open_time text, close_time text, closed boolean not null default false,
  published boolean not null default true, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.customer_enquiries (
  id uuid primary key default gen_random_uuid(), full_name text not null, phone text not null, email text,
  destination text, arrival_date date, departure_date date, adults integer not null default 1 check (adults >= 0),
  children integer not null default 0 check (children >= 0), hotel_requirements text, transportation_requirements text,
  message text, status text not null default 'pending' check (status in ('pending','contacted','confirmed')),
  created_at timestamptz not null default now()
);
create index if not exists enquiries_created_at_idx on public.customer_enquiries(created_at desc);
create index if not exists published_packages_idx on public.tour_packages(published);
create index if not exists published_destinations_idx on public.destinations(published);

-- Public can read only published content. Admins can read/write all records.
alter table public.admin_users enable row level security;
alter table public.business_settings enable row level security;
alter table public.tour_packages enable row level security;
alter table public.destinations enable row level security;
alter table public.vehicles enable row level security;
alter table public.gallery_images enable row level security;
alter table public.testimonials enable row level security;
alter table public.website_banners enable row level security;
alter table public.business_hours enable row level security;
alter table public.customer_enquiries enable row level security;

-- Table privileges complement (do not replace) the row-level security rules below.
grant select on public.business_settings,public.tour_packages,public.destinations,public.vehicles,public.gallery_images,public.testimonials,public.website_banners,public.business_hours to anon,authenticated;
grant select,insert,update,delete on public.admin_users,public.business_settings,public.tour_packages,public.destinations,public.vehicles,public.gallery_images,public.testimonials,public.website_banners,public.business_hours,public.customer_enquiries to authenticated;
grant insert on public.customer_enquiries to anon;

drop policy if exists "Admins can view admin roster" on public.admin_users;
create policy "Admins can view admin roster" on public.admin_users for select to authenticated using (public.is_site_admin());

do $$ declare t text; begin
 foreach t in array array['tour_packages','destinations','vehicles','gallery_images','testimonials','website_banners','business_hours'] loop
   execute format('drop policy if exists "Published %s are public" on public.%I',t,t);
   execute format('create policy "Published %s are public" on public.%I for select to anon, authenticated using (published = true or public.is_site_admin())',t,t);
   execute format('drop policy if exists "Admins manage %s" on public.%I',t,t);
   execute format('create policy "Admins manage %s" on public.%I for all to authenticated using (public.is_site_admin()) with check (public.is_site_admin())',t,t);
 end loop;
end $$;
drop policy if exists "Published business settings are public" on public.business_settings;
create policy "Published business settings are public" on public.business_settings for select to anon, authenticated using (published = true or public.is_site_admin());
drop policy if exists "Admins manage business settings" on public.business_settings;
create policy "Admins manage business settings" on public.business_settings for all to authenticated using (public.is_site_admin()) with check (public.is_site_admin());

drop policy if exists "Visitors can submit enquiries" on public.customer_enquiries;
create policy "Visitors can submit enquiries" on public.customer_enquiries for insert to anon, authenticated with check (status = 'pending');
drop policy if exists "Admins manage enquiries" on public.customer_enquiries;
create policy "Admins manage enquiries" on public.customer_enquiries for all to authenticated using (public.is_site_admin()) with check (public.is_site_admin());

-- Public image delivery, admin-only uploads and edits.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('website-media','website-media',true,10485760,array['image/jpeg','image/png','image/webp','image/avif'])
on conflict (id) do update set public=true,file_size_limit=10485760,allowed_mime_types=array['image/jpeg','image/png','image/webp','image/avif'];
drop policy if exists "Public reads website media" on storage.objects;
create policy "Public reads website media" on storage.objects for select to anon, authenticated using (bucket_id='website-media');
drop policy if exists "Admins upload website media" on storage.objects;
create policy "Admins upload website media" on storage.objects for insert to authenticated with check (bucket_id='website-media' and public.is_site_admin());
drop policy if exists "Admins update website media" on storage.objects;
create policy "Admins update website media" on storage.objects for update to authenticated using (bucket_id='website-media' and public.is_site_admin()) with check (bucket_id='website-media' and public.is_site_admin());
drop policy if exists "Admins delete website media" on storage.objects;
create policy "Admins delete website media" on storage.objects for delete to authenticated using (bucket_id='website-media' and public.is_site_admin());

insert into public.business_settings(id,business_name,tagline,description,address,phone,whatsapp,hero_title,hero_subtitle,hero_image,seo_title,seo_description,published)
values(1,'Sameer Kashmiri Tour and Travels','Find your Kashmir.','We make it easier to experience Kashmir at your own pace, with thoughtful local planning and private transportation from Srinagar.','Shalbaf Mohalla, Soura, Srinagar, Jammu and Kashmir, India – 190011','+91 70062 39197','+917006239197','Kashmir, closer.','Quiet mornings on the lake. Mountain air that stays with you. Find your own way through Kashmir.','https://images.unsplash.com/photo-1566837497312-7be4a2b0b2a3?auto=format&fit=crop&w=2200&q=88','Sameer Kashmiri Tour and Travels | Kashmir, closer','Thoughtful local travel, private transportation and tailor-made Kashmir journeys from Srinagar.',true)
on conflict(id) do nothing;
insert into public.business_hours(day,open_time,close_time,closed,published) values
('Monday','10:00','18:00',false,true),('Tuesday','10:00','18:00',false,true),('Wednesday','10:00','18:00',false,true),('Thursday','10:00','18:00',false,true),('Friday','10:00','18:00',false,true),('Saturday','10:00','18:00',false,true),('Sunday','09:00','18:00',false,true)
on conflict (day) do nothing;

-- Editable starter content. Prices are explicitly placeholders; confirm all prices with the owner.
insert into public.tour_packages(title,duration,destinations,price,price_note,image,summary,itinerary,inclusions,exclusions,traveller_count,published) values
('Srinagar, unhurried','1 day','Srinagar · Dal Lake · Mughal Gardens','Sample placeholder','Placeholder only — owner must confirm actual prices.','https://images.unsplash.com/photo-1595815771614-ade9d652a65d?auto=format&fit=crop&w=900&q=82','A gentle introduction to Srinagar, from garden paths to the old city.','Meet your driver and shape the day around your interests.\nExplore Srinagar landmarks, gardens and the old city.\nWind down by Dal Lake before returning.','Private transportation, local planning assistance','Entry tickets, meals, shikara ride','',true),
('Gulmarg in the mountains','Full day','Srinagar · Gulmarg','Sample placeholder','Placeholder only — owner must confirm actual prices.','https://images.unsplash.com/photo-1581793745862-99fde7fa73d2?auto=format&fit=crop&w=900&q=82','A mountain escape through pine country to the meadows of Gulmarg.','Depart Srinagar at a time that suits your stay.\nEnjoy Gulmarg at your own pace.\nReturn to Srinagar in the evening.','Private transportation, planning assistance','Gondola tickets, meals, activities','',true),
('The Pahalgam valley','Full day','Srinagar · Pahalgam','Sample placeholder','Placeholder only — owner must confirm actual prices.','https://images.unsplash.com/photo-1597074866923-dc0589150358?auto=format&fit=crop&w=900&q=82','Follow the river into a valley of pine forests and open skies.','Drive from Srinagar towards Pahalgam.\nExplore the town and nearby viewpoints.\nReturn to Srinagar or request a multi-day stay.','Private transportation, local planning assistance','Union taxi, meals, activities','',true),
('Sonamarg & the high country','Full day','Srinagar · Sonamarg','Sample placeholder','Placeholder only — owner must confirm actual prices.','https://images.unsplash.com/photo-1519681393784-d120267933ba?auto=format&fit=crop&w=900&q=82','A day in the meadow of gold, framed by the high Himalaya.','Travel north from Srinagar through mountain villages.\nSpend time in Sonamarg and choose local experiences.\nReturn to Srinagar by evening.','Private transportation, planning assistance','Local union transport, pony rides, meals','',true),
('Kashmir, together','6 nights · 7 days','Srinagar · Gulmarg · Pahalgam','Sample placeholder','Placeholder only — owner must confirm actual prices.','https://images.unsplash.com/photo-1511497584788-876760111969?auto=format&fit=crop&w=900&q=82','A flexible family escape with room for slow mornings and spontaneous stops.','Day 1: Arrive in Srinagar.\nDays 2–3: Srinagar and Dal Lake.\nDays 4–5: Gulmarg and Pahalgam.\nDays 6–7: Leisure and departure.','Itinerary planning, transport on request','Accommodation, meals, entry tickets','Families; party size by enquiry',true),
('A Kashmir for two','5 nights · 6 days','Srinagar · Gulmarg · Pahalgam','Sample placeholder','Placeholder only — owner must confirm actual prices.','https://images.unsplash.com/photo-1518837695005-2083093ee35b?auto=format&fit=crop&w=900&q=82','A private, unhurried journey for two. Make it yours with a local planner.','Day 1: Arrive and settle in Srinagar.\nDays 2–3: Lake, gardens and old Srinagar.\nDay 4: Gulmarg mountain day.\nDays 5–6: Pahalgam and departure.','Custom planning, private transport on request','Hotels, meals, activities','Two travellers; confirm with owner',true),
('The Kashmir collection','7 nights · 8 days','Srinagar · Gulmarg · Pahalgam · Sonamarg','Sample placeholder','Placeholder only — owner must confirm actual prices.','https://images.unsplash.com/photo-1470770841072-f978cf4d019e?auto=format&fit=crop&w=900&q=82','A considered route through the valley’s best-loved landscapes.','Day 1: Arrive in Srinagar.\nDays 2–3: Srinagar and the lake.\nDay 4: Gulmarg.\nDays 5–6: Pahalgam.\nDay 7: Sonamarg or leisure.\nDay 8: Departure.','Tailored route planning, transport on request','Accommodation, meals, entry tickets','Confirm party size with owner',true),
('Beyond the valley: Ladakh','Custom itinerary','Srinagar · Leh · Ladakh','Sample placeholder','Placeholder only — owner must confirm actual prices.','https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=900&q=82','A tailor-made journey across the high Himalaya. Route and acclimatisation matter.','Share your dates and preferred route.\nDiscuss transport, rest days and current conditions.\nTravel only once route logistics are confirmed.','Enquiry and route planning','Permits, accommodation, meals, specialist transport','Confirm party size with owner',true)
on conflict(title) do nothing;

insert into public.destinations(name,region,description,image,highlights,published) values
('Srinagar','JAMMU & KASHMIR','The valley’s layered capital—quiet garden paths, old-city lanes and lake light.','https://images.unsplash.com/photo-1595815771614-ade9d652a65d?auto=format&fit=crop&w=900&q=82','Mughal Gardens · Old City · Nishat',true),
('Dal Lake','JAMMU & KASHMIR','A changing landscape of houseboats, mountain reflections and dawn on the water.','https://images.unsplash.com/photo-1566837497312-7be4a2b0b2a3?auto=format&fit=crop&w=900&q=82','Shikara rides · Houseboats · Boulevard',true),
('Gulmarg','JAMMU & KASHMIR','Meadows and pine forests beneath the Pir Panjal range.','https://images.unsplash.com/photo-1581793745862-99fde7fa73d2?auto=format&fit=crop&w=900&q=82','Gondola · Meadow walks · Snow',true),
('Pahalgam','JAMMU & KASHMIR','Follow the Lidder River into a green valley ringed by forest and mountain.','https://images.unsplash.com/photo-1597074866923-dc0589150358?auto=format&fit=crop&w=900&q=82','Lidder River · Betaab Valley · Aru',true),
('Sonamarg','JAMMU & KASHMIR','A high-altitude meadow and a gateway to the glaciers and mountain passes.','https://images.unsplash.com/photo-1519681393784-d120267933ba?auto=format&fit=crop&w=900&q=82','Thajiwas Glacier · Sindh River',true),
('Doodhpathri','JAMMU & KASHMIR','A meadow landscape of open grassland, streams and forested hills.','https://images.unsplash.com/photo-1470770841072-f978cf4d019e?auto=format&fit=crop&w=900&q=82','Meadows · Streams · Forest',true),
('Yusmarg','JAMMU & KASHMIR','A quieter meadow escape in the Pir Panjal foothills.','https://images.unsplash.com/photo-1511497584788-876760111969?auto=format&fit=crop&w=900&q=82','Pine forests · Meadow walks',true),
('Gurez Valley','JAMMU & KASHMIR','A remote Himalayan valley. Access is seasonal and route conditions can change.','https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=900&q=82','Habba Khatoon Peak · Kishanganga',true),
('Leh & Ladakh','LADAKH','High mountain landscapes and a very different pace. Plan acclimatisation carefully.','https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=900&q=82','Leh · Monasteries · High passes',true)
on conflict(name) do nothing;

-- Enable live change feeds for the public site and authenticated admin dashboard.
do $$ declare t text; begin
 foreach t in array array['business_settings','tour_packages','destinations','vehicles','gallery_images','testimonials','website_banners','business_hours','customer_enquiries'] loop
   if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename=t) then
     execute format('alter publication supabase_realtime add table public.%I',t);
   end if;
 end loop;
end $$;

-- Create an administrator in Supabase Auth first, then add their auth.users UUID here:
-- insert into public.admin_users(user_id) values ('YOUR_AUTH_USER_UUID');
