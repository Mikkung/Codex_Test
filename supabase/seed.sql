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
