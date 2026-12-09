import { db } from './db';
import { configured, supabase } from './supabase';
let running=false;
/** Replay outbox records. Every event has a stable UUID; server-side unique constraints prevent duplicate replay. */
export async function syncNow(){
  if(running || !navigator.onLine || !configured || !supabase) return;
  running=true;
  try {
    const {data:{session}}=await supabase.auth.getSession(); if(!session) return;
    const pending=await db.outbox.where('status').anyOf('pending','error').sortBy('created_at');
    for(const item of pending){
      try{
        if(item.kind==='product'){
          const {error}=await supabase.from('products').upsert(item.payload,{onConflict:'id'}); if(error) throw error;
        } else {
          const {error}=await supabase.rpc('record_sale_offline',{p_event_id:item.id,p_payload:item.payload}); if(error) throw error;
        }
        await db.outbox.delete(item.id);
      }catch(e){ await db.outbox.update(item.id,{status:'error',error:e instanceof Error?e.message:'Erreur de synchronisation'}); }
    }
  } finally { running=false; }
}
export function startSync(){ void syncNow(); window.addEventListener('online',syncNow); const timer=window.setInterval(syncNow,20000); return ()=>{window.removeEventListener('online',syncNow);window.clearInterval(timer);}; }
