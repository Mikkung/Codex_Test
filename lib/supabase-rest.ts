import { cookies } from 'next/headers';
const url=process.env.NEXT_PUBLIC_SUPABASE_URL; const anon=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
export function isConfigured(){return Boolean(url&&anon)}
function token(){return cookies().get('sb-access-token')?.value}
export async function sbFetch<T>(path:string, init:RequestInit={}){ if(!url||!anon) return [] as T; const h=new Headers(init.headers); h.set('apikey',anon); h.set('Authorization',`Bearer ${token()||anon}`); h.set('Content-Type','application/json'); h.set('Prefer',h.get('Prefer')||'return=representation'); const res=await fetch(`${url}/rest/v1/${path}`,{...init,headers:h,cache:'no-store'}); if(!res.ok){ console.error(await res.text()); return [] as T;} return await res.json() as T; }
export async function insertRow<T>(table:string,row:unknown){return sbFetch<T>(table,{method:'POST',body:JSON.stringify(row)});} export async function updateRow<T>(table:string,id:string,row:unknown){return sbFetch<T>(`${table}?id=eq.${id}`,{method:'PATCH',body:JSON.stringify(row)});} export async function deleteRow(table:string,id:string){return sbFetch(`${table}?id=eq.${id}`,{method:'DELETE'});} 
