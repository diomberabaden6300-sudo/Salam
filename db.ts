import Dexie, { type Table } from 'dexie';
export type Product = { id:string; name:string; category:string; sku:string; qty:number; purchase_price:number; sale_price:number; updated_at:string };
export type OutboxItem = { id:string; kind:'product'|'sale'; payload:any; created_at:string; status:'pending'|'error'; error?:string };
class AfdalDB extends Dexie {
  products!:Table<Product,string>; outbox!:Table<OutboxItem,string>; settings!:Table<{key:string;value:any},string>;
  constructor(){ super('afdal-boutique'); this.version(1).stores({products:'id,name,category,sku',outbox:'id,kind,status,created_at',settings:'key'}); }
}
export const db = new AfdalDB();
