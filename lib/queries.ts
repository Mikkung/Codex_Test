import { sbFetch } from './supabase-rest';import type { AnalyticsEntry, ContentIdea, ContentProductMapping, Post, Product, ProductionTask, Profile, Script } from './types';
export const getIdeas=()=>sbFetch<ContentIdea[]>('content_ideas?select=*&order=created_at.desc');
export const getScripts=()=>sbFetch<Script[]>('scripts?select=*&order=updated_at.desc');
export const getProducts=()=>sbFetch<Product[]>('products?select=*&order=created_at.desc');
export const getMappings=()=>sbFetch<ContentProductMapping[]>('content_product_mappings?select=*,products(*),content_ideas(*)&order=created_at.desc');
export const getTasks=()=>sbFetch<ProductionTask[]>('video_production_tasks?select=*,content_ideas(*),profiles(*)&order=due_date.asc.nullslast');
export const getPosts=()=>sbFetch<Post[]>('posts?select=*,content_ideas(*)&order=post_date.asc.nullslast');
export const getAnalytics=()=>sbFetch<AnalyticsEntry[]>('analytics?select=*,posts(*,content_ideas(*))&order=date.asc');
export const getProfiles=()=>sbFetch<Profile[]>('profiles?select=*&order=full_name.asc');
