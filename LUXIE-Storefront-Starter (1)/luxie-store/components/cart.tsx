\"use client\";
import {createContext,useContext,useEffect,useMemo,useState} from 'react';
export type CartItem={id:string;name:string;price:number;image:string;size:string;qty:number};
type Ctx={items:CartItem[];add:(item:CartItem)=>void;remove:(id:string,size:string)=>void;qty:(id:string,size:string,n:number)=>void;count:number;total:number};
const CartContext=createContext<Ctx|null>(null);
export function CartProvider({children}:{children:React.ReactNode}){const [items,setItems]=useState<CartItem[]>([]);
useEffect(()=>{try{setItems(JSON.parse(localStorage.getItem('luxie-cart')||'[]'))}catch{}},[]);
useEffect(()=>{localStorage.setItem('luxie-cart',JSON.stringify(items))},[items]);
const value=useMemo(()=>({items,add:(x:CartItem)=>setItems(old=>{const found=old.find(i=>i.id===x.id&&i.size===x.size);return found?old.map(i=>i.id===x.id&&i.size===x.size?{...i,qty:i.qty+x.qty}:i):[...old,x]}),remove:(id:string,size:string)=>setItems(old=>old.filter(i=>!(i.id===id&&i.size===size))),qty:(id:string,size:string,n:number)=>setItems(old=>old.map(i=>i.id===id&&i.size===size?{...i,qty:Math.max(1,n)}:i)),count:items.reduce((a,i)=>a+i.qty,0),total:items.reduce((a,i)=>a+i.price*i.qty,0)}),[items]);return <CartContext.Provider value={value}>{children}</CartContext.Provider>}
export function useCart(){const c=useContext(CartContext);if(!c)throw new Error('CartProvider missing');return c}
