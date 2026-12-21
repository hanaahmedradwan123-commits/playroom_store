// Staff portal micro-interactions are strictly visual; data and forms stay server-driven.
(() => {
 if(!document.body.matches('.admin-portal,.supplier-portal'))return;
 const motion=matchMedia('(prefers-reduced-motion: reduce)');
 if(!motion.matches && 'IntersectionObserver' in window){
   const observer=new IntersectionObserver(entries=>{
     for(const entry of entries){
       if(!entry.isIntersecting)continue;
       entry.target.animate?.([{opacity:.65,transform:'translateY(8px)'},{opacity:1,transform:'translateY(0)'}],{duration:350,easing:'cubic-bezier(.2,.85,.25,1)'});
       observer.unobserve(entry.target);
     }
   },{threshold:.06});
   document.querySelectorAll('.metric-card,.staff-chart,.staff-hero').forEach(e=>observer.observe(e));
 }
 // Keyboard-scrollable table containers where columns exceed viewport.
 const tables=[...document.querySelectorAll('.table-wrap')];
 const fit=()=>{
   tables.forEach(el=>{
     if(el.scrollWidth>el.clientWidth+2){el.tabIndex=0;el.setAttribute('role','region');el.setAttribute('aria-label','Scrollable data table')}
     else{el.removeAttribute('tabindex');el.removeAttribute('role');el.removeAttribute('aria-label')}
   });
 };
 fit(); window.addEventListener('resize',fit,{passive:true});
})();
/* Client-side search only over rows already authorized by the existing backend. */
(() => {
 if(!document.body.matches('.admin-portal,.supplier-portal'))return;
 document.querySelectorAll('[data-staff-filter]').forEach(box=>{
  const table=document.getElementById(box.dataset.staffFilter);
  if(!table)return;
  const rows=[...table.querySelectorAll('tbody tr')];
  const input=box.querySelector('[data-staff-search]'),count=box.querySelector('[data-staff-count]');
  const apply=()=>{const q=input.value.trim().toLocaleLowerCase();let shown=0;rows.forEach(row=>{row.hidden=!row.textContent.toLocaleLowerCase().includes(q);if(!row.hidden)shown++});count.textContent=shown+' of '+rows.length+' records';};
  box.hidden=false;input.addEventListener('input',apply);
  box.querySelector('[data-staff-clear]').addEventListener('click',()=>{input.value='';apply();input.focus()});apply();
 });
 document.querySelectorAll('[data-staff-thumb]').forEach(img=>{
  const fallback=()=>{const mark=document.createElement('span');mark.textContent='▧';img.replaceWith(mark)};
  img.addEventListener('error',fallback,{once:true});if(img.complete&&!img.naturalWidth)fallback();
 });
 document.querySelectorAll('.table-wrap').forEach(w=>{
  const hint=document.createElement('p');hint.className='staff-scroll-hint';hint.textContent='Scroll horizontally to see all columns.';w.before(hint);
  const fit=()=>{hint.hidden=w.scrollWidth<=w.clientWidth+2;};fit();window.addEventListener('resize',fit,{passive:true});
 });
})();
/* Optional compact record cards; same data, links, and forms as the table. */
(() => {
 if(!document.body.matches('.admin-portal,.supplier-portal'))return;
 const mobile=matchMedia('(max-width: 760px)');
 document.querySelectorAll('.staff-data-panel .table-wrap').forEach(w=>{
   const table=w.querySelector(':scope > table');
   if(!table || !table.tHead || table.tHead.rows.length!==1 || !table.tBodies.length)return;
   const headers=[...table.tHead.rows[0].cells],rows=[...table.tBodies[0].rows];
   if(!rows.length || rows.some(r=>r.cells.length!==headers.length || [...r.cells].some(c=>c.colSpan!==1 || c.rowSpan!==1)))return;
   table.setAttribute('role','table');
   table.tHead.setAttribute('role','rowgroup');
   table.tHead.rows[0].setAttribute('role','row');
   table.tBodies[0].setAttribute('role','rowgroup');
   headers.forEach(h=>h.setAttribute('role','columnheader'));
   rows.forEach(r=>{
     r.setAttribute('role','row');
     [...r.cells].forEach((c,i)=>{c.dataset.column=headers[i].textContent.trim();c.setAttribute('role',c.tagName==='TH'?'rowheader':'cell');});
   });
   const switcher=document.createElement('div');
   switcher.className='staff-view-switch';
   switcher.setAttribute('role','group');
   switcher.setAttribute('aria-label','Record layout');
   const buttons=['Table','Cards'].map(label=>{
     const b=document.createElement('button');b.type='button';b.textContent=label;switcher.append(b);return b;
   });
   w.before(switcher);
   let preferred=null;
   const set=cards=>{
     w.classList.toggle('staff-card-mode',cards);
     buttons.forEach((b,i)=>b.setAttribute('aria-pressed',String(i===Number(cards))));
     if(cards){w.removeAttribute('tabindex');w.removeAttribute('role');w.removeAttribute('aria-label');}
     window.dispatchEvent(new Event('resize'));
   };
   buttons.forEach((b,i)=>b.addEventListener('click',()=>{preferred=Boolean(i);set(preferred)}));
   mobile.addEventListener('change',()=>{if(preferred===null)set(mobile.matches)});
   set(mobile.matches);
 });
})();
