-- TikTok Knowledge Affiliate Automation System schema
create extension if not exists pgcrypto;

do $$ begin
  create type app_role as enum ('admin','editor','viewer');
exception when duplicate_object then null; end $$;
do $$ begin
  create type idea_status as enum ('idea','scripted','production','scheduled','posted','archived');
exception when duplicate_object then null; end $$;
do $$ begin
  create type priority_level as enum ('low','medium','high');
exception when duplicate_object then null; end $$;
do $$ begin
  create type product_platform as enum ('TikTok Shop','Shopee','Lazada','Other');
exception when duplicate_object then null; end $$;
do $$ begin
  create type placement_type as enum ('soft_cta','direct_review','comparison','checklist','problem_solution');
exception when duplicate_object then null; end $$;
do $$ begin
  create type task_status as enum ('todo','doing','review','done','blocked');
exception when duplicate_object then null; end $$;
do $$ begin
  create type posting_status as enum ('draft','scheduled','posted');
exception when duplicate_object then null; end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique,
  full_name text,
  role app_role not null default 'editor',
  created_at timestamptz not null default now()
);
create table if not exists public.content_ideas (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text not null,
  content_pillar text not null,
  hook text,
  key_explanation text,
  target_audience text,
  affiliate_angle text,
  status idea_status not null default 'idea',
  priority priority_level not null default 'medium',
  created_by uuid references public.profiles(id) on delete set null default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.scripts (
  id uuid primary key default gen_random_uuid(),
  content_idea_id uuid not null references public.content_ideas(id) on delete cascade,
  script_title text not null,
  full_script text not null,
  hook_text text,
  voice_over text,
  on_screen_text text,
  caption text,
  cta text,
  estimated_duration_sec int check (estimated_duration_sec is null or estimated_duration_sec between 1 and 300),
  fact_check_notes text,
  source_urls text[] default '{}',
  version int not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(content_idea_id, version)
);
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  product_name text not null,
  platform product_platform not null default 'TikTok Shop',
  product_category text not null,
  affiliate_url text,
  commission_rate numeric(6,2) check (commission_rate is null or commission_rate >= 0),
  price numeric(12,2) check (price is null or price >= 0),
  rating numeric(3,2) check (rating is null or rating between 0 and 5),
  review_count int check (review_count is null or review_count >= 0),
  notes text,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.content_product_mappings (
  id uuid primary key default gen_random_uuid(),
  content_idea_id uuid not null references public.content_ideas(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  placement_type placement_type not null default 'soft_cta',
  reason_to_recommend text,
  created_at timestamptz not null default now(),
  unique(content_idea_id, product_id, placement_type)
);
create table if not exists public.video_production_tasks (
  id uuid primary key default gen_random_uuid(),
  content_idea_id uuid not null references public.content_ideas(id) on delete cascade,
  assigned_to uuid references public.profiles(id) on delete set null,
  task_name text not null,
  status task_status not null default 'todo',
  due_date date,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  content_idea_id uuid not null references public.content_ideas(id) on delete cascade,
  platform text not null default 'TikTok',
  post_url text,
  post_date timestamptz,
  posting_status posting_status not null default 'draft',
  thumbnail_url text,
  caption_used text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.analytics (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts(id) on delete cascade,
  date date not null,
  views int not null default 0 check (views >= 0),
  likes int not null default 0 check (likes >= 0),
  comments int not null default 0 check (comments >= 0),
  shares int not null default 0 check (shares >= 0),
  saves int not null default 0 check (saves >= 0),
  avg_watch_time_sec numeric(8,2) check (avg_watch_time_sec is null or avg_watch_time_sec >= 0),
  completion_rate numeric(5,4) check (completion_rate is null or completion_rate between 0 and 1),
  product_clicks int not null default 0 check (product_clicks >= 0),
  orders int not null default 0 check (orders >= 0),
  revenue numeric(12,2) not null default 0 check (revenue >= 0),
  commission numeric(12,2) not null default 0 check (commission >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(post_id, date)
);

create or replace function public.set_updated_at() returns trigger language plpgsql as $$ begin new.updated_at = now(); return new; end $$;
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$ begin insert into public.profiles(id,email,full_name) values(new.id,new.email,new.raw_user_meta_data->>'full_name') on conflict (id) do nothing; return new; end $$;
drop trigger if exists on_auth_user_created on auth.users; create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();

do $$ declare t text; begin foreach t in array array['content_ideas','scripts','products','video_production_tasks','posts','analytics'] loop execute format('drop trigger if exists set_updated_at on public.%I', t); execute format('create trigger set_updated_at before update on public.%I for each row execute procedure public.set_updated_at()', t); end loop; end $$;

create index if not exists idx_content_ideas_status on public.content_ideas(status);
create index if not exists idx_content_ideas_pillar on public.content_ideas(content_pillar);
create index if not exists idx_scripts_idea on public.scripts(content_idea_id);
create index if not exists idx_products_active on public.products(active);
create index if not exists idx_mapping_idea on public.content_product_mappings(content_idea_id);
create index if not exists idx_tasks_status on public.video_production_tasks(status);
create index if not exists idx_posts_date on public.posts(post_date);
create index if not exists idx_analytics_date on public.analytics(date);

alter table public.profiles enable row level security; alter table public.content_ideas enable row level security; alter table public.scripts enable row level security; alter table public.products enable row level security; alter table public.content_product_mappings enable row level security; alter table public.video_production_tasks enable row level security; alter table public.posts enable row level security; alter table public.analytics enable row level security;

do $$ declare t text; begin foreach t in array array['profiles','content_ideas','scripts','products','content_product_mappings','video_production_tasks','posts','analytics'] loop execute format('drop policy if exists authenticated_select on public.%I', t); execute format('create policy authenticated_select on public.%I for select to authenticated using (true)', t); execute format('drop policy if exists authenticated_insert on public.%I', t); execute format('create policy authenticated_insert on public.%I for insert to authenticated with check (true)', t); execute format('drop policy if exists authenticated_update on public.%I', t); execute format('create policy authenticated_update on public.%I for update to authenticated using (true) with check (true)', t); execute format('drop policy if exists authenticated_delete on public.%I', t); execute format('create policy authenticated_delete on public.%I for delete to authenticated using (true)', t); end loop; end $$;

-- MVP seed data. For larger refreshes, run supabase/seed.sql after this schema.
insert into public.products(id,product_name,platform,product_category,affiliate_url,commission_rate,price,rating,review_count,notes,active) values
('00000000-0000-0000-0000-000000000101','USB-C Hub 6-in-1','TikTok Shop','Tech Gadget','https://example.com/usb-c-hub',8.5,699,4.70,1210,'Good for desk setup explainer videos',true),
('00000000-0000-0000-0000-000000000102','กล่องจัดสายไฟ','Shopee','Cleaning & Organization','https://example.com/cable-box',6.0,199,4.60,845,'Use with safety disclaimer: do not overload sockets',true),
('00000000-0000-0000-0000-000000000103','ขาตั้งมือถือปรับระดับ','Lazada','Study / Work Desk','https://example.com/phone-stand',7.0,249,4.80,2310,'Great soft CTA for productivity videos',true)
on conflict (id) do nothing;
insert into public.content_ideas(id,title,category,content_pillar,hook,key_explanation,target_audience,affiliate_angle,status,priority) values
('00000000-0000-0000-0000-000000000201','ซื้อ USB-C Hub ต้องดูอะไรบ้าง','Tech Gadget','รู้ก่อนซื้อ','อย่าซื้อ USB-C Hub ถ้ายังไม่เช็ก 3 จุดนี้','พอร์ต, กำลังไฟ, ความร้อน และการรับประกัน','นักเรียน คนทำงาน hybrid','แนะนำ hub ที่สเปกตรงงาน ไม่ขายเกินจริง','posted','high'),
('00000000-0000-0000-0000-000000000202','จัดโต๊ะให้สายไฟไม่รก','Cleaning & Organization','แก้ปัญหาชีวิตประจำวัน','โต๊ะรกอาจทำให้หาอุปกรณ์ไม่เจอ','แยกสายไฟ ใช้ label และเว้นช่องระบายอากาศ','คนทำงานที่บ้าน','กล่องจัดสายไฟเป็นตัวช่วย ไม่ใช่ข้อบังคับ','production','medium'),
('00000000-0000-0000-0000-000000000203','มือถือวางต่ำเกินไปทำให้ประชุมเหนื่อย','Productivity','ของใช้ที่หลายคนใช้ผิด','กล้องประชุมต่ำไป ภาพอาจดูไม่มั่นใจ','ปรับระดับสายตา แสง และระยะห่าง','คนประชุมออนไลน์','ขาตั้งมือถือช่วยปรับมุมกล้องแบบประหยัด','scripted','medium')
on conflict (id) do nothing;
insert into public.scripts(content_idea_id,script_title,full_script,hook_text,voice_over,on_screen_text,caption,cta,estimated_duration_sec,fact_check_notes,source_urls,version) values
('00000000-0000-0000-0000-000000000201','USB-C Hub buying checklist','0–2 sec: อย่าซื้อ USB-C Hub ถ้ายังไม่เช็ก 3 จุดนี้
3–20 sec: ดูว่าพอร์ตตรงงานไหม เช่น HDMI, USB-A, PD charging
21–30 sec: อ่านรีวิวเรื่องความร้อนและประกัน
31–40 sec: ถ้าตรงกับงานของคุณ ค่อยดูรายละเอียดรุ่นที่แนะนำ','อย่าซื้อ USB-C Hub ถ้ายังไม่เช็ก 3 จุดนี้','เช็กพอร์ต กำลังไฟ และรีวิวจริง','3 จุดก่อนซื้อ USB-C Hub','#รู้ก่อนซื้อ #TechGadget','ดูรายละเอียดรุ่นที่เหมาะกับงานของคุณได้',40,'ตรวจสอบสเปกจากผู้ขายทุกครั้ง','{https://example.com/source-usbc}',1)
on conflict (content_idea_id, version) do nothing;
insert into public.content_product_mappings(content_idea_id,product_id,placement_type,reason_to_recommend) values
('00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000101','checklist','Matches the buying checklist format'),
('00000000-0000-0000-0000-000000000202','00000000-0000-0000-0000-000000000102','problem_solution','Solves cable clutter while keeping CTA soft')
on conflict do nothing;
insert into public.video_production_tasks(content_idea_id,task_name,status,due_date,notes) values
('00000000-0000-0000-0000-000000000202','Shoot before/after desk B-roll','doing',current_date + interval '2 days','Keep safety angle neutral'),
('00000000-0000-0000-0000-000000000203','Review script for claims','review',current_date + interval '1 day','Avoid posture health claims as absolute facts');
insert into public.posts(id,content_idea_id,platform,post_url,post_date,posting_status,caption_used) values
('00000000-0000-0000-0000-000000000301','00000000-0000-0000-0000-000000000201','TikTok','https://www.tiktok.com/@demo/video/1',now() - interval '3 days','posted','#รู้ก่อนซื้อ USB-C Hub')
on conflict (id) do nothing;
insert into public.analytics(post_id,date,views,likes,comments,shares,saves,avg_watch_time_sec,completion_rate,product_clicks,orders,revenue,commission) values
('00000000-0000-0000-0000-000000000301',current_date - 2,12000,860,42,120,310,18.5,0.62,510,26,18174,1544.79),
('00000000-0000-0000-0000-000000000301',current_date - 1,18500,1220,64,210,480,20.1,0.66,790,41,28659,2436.02)
on conflict (post_id,date) do nothing;
