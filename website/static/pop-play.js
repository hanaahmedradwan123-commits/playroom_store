// A real category discovery interaction; no pricing, stock, or order is changed.
(() => {
  const button = document.querySelector('[data-roll]');
  if (!button) return;
  const die = document.querySelector('[data-die]');
  const panel = document.querySelector('[data-roll-result]');
  const name = panel.querySelector('[data-roll-name]');
  const link = panel.querySelector('[data-roll-link]');
  const choices = [...document.querySelectorAll('[data-roll-category]')];
  if (!choices.length) { button.disabled = true; return; }
  let last = -1;
  button.addEventListener('click', () => {
    let next = Math.floor(Math.random() * choices.length);
    if (choices.length > 1 && next === last) next = (next + 1) % choices.length;
    last = next;
    die.textContent = ['⚀','⚁','⚂','⚃','⚄','⚅'][Math.floor(Math.random()*6)];
    die.classList.remove('rolling');
    void die.offsetWidth;
    die.classList.add('rolling');
    name.textContent = choices[next].dataset.rollCategory;
    link.href = choices[next].href;
    panel.hidden = false;
    button.firstChild.textContent = 'Roll again ';
  });
})();

// Progressive viewport entrance effects: content always remains visible and usable.
(() => {
    if (!document.body.classList.contains('customer-portal') ||
        matchMedia('(prefers-reduced-motion: reduce)').matches ||
        !('IntersectionObserver' in window)) return;
    const elements=document.querySelectorAll('.category-tile, .collection-tile, .mood-card, .pop-discovery, .cards .card, .cart-item, .cart-summary');
    const observer=new IntersectionObserver((entries)=>{
        for(const entry of entries){
            if(!entry.isIntersecting) continue;
            if(typeof entry.target.animate==='function'){
                entry.target.animate(
                    [{opacity:.6,transform:'translateY(9px)'},{opacity:1,transform:'translateY(0)'}],
                    {duration:400,easing:'cubic-bezier(.2,.85,.25,1)',fill:'none'}
                );
            }
            observer.unobserve(entry.target);
        }
    },{rootMargin:'0px 0px -20px 0px',threshold:.08});
    elements.forEach(node=>observer.observe(node));
})();

// Optional motion is pausable and follows the OS reduced-motion preference.
(() => {
  if (!document.body.classList.contains('customer-portal')) return;
  const button=document.querySelector('[data-motion-toggle]');
  const motion=matchMedia('(prefers-reduced-motion: reduce)');
  let paused=false;
  try{paused=sessionStorage.getItem('playroomMotion')==='paused'}catch{}
  document.body.classList.toggle('motion-paused',paused||motion.matches);
  if(button){
    const sync=()=>{
      document.body.classList.toggle('motion-paused',paused||motion.matches);
      button.hidden=motion.matches;
      button.setAttribute('aria-pressed',String(paused));
      button.textContent=paused?'Resume motion':'Pause motion';
    };
    sync();
    button.addEventListener('click',()=>{paused=!paused;try{sessionStorage.setItem('playroomMotion',paused?'paused':'playing')}catch{}sync()});
    motion.addEventListener?.('change',sync);
  }

  // Fast preview populated from the rendered, database-backed product card.
  // Real forms, CSRF tokens, stock status and product links remain unchanged.
  const dialog=document.querySelector('[data-game-preview]');
  if(dialog && typeof dialog.showModal==='function'){
    let trigger;
    const slot=(name)=>dialog.querySelector('[data-preview-'+name+']');
    for(const control of document.querySelectorAll('[data-quick-view]')){
      control.hidden=false;
      control.addEventListener('click',()=>{
        const card=control.closest('.card');
        const art=card.querySelector('.art');
        if(!art)return;
        trigger=control;
        slot('title').textContent=card.querySelector('h3').textContent.trim();
        slot('art').replaceChildren(...[...art.children].map(el=>el.cloneNode(true)));
        const image=slot('art').querySelector('img');if(image)image.loading='eager';
        slot('info').replaceChildren(card.querySelector('.card-info').cloneNode(true));
        slot('actions').replaceChildren(card.querySelector('.card-actions').cloneNode(true));
        slot('link').href=art.href;
        dialog.showModal();
      });
    }
    dialog.querySelector('[data-preview-close]').addEventListener('click',()=>dialog.close());
    dialog.addEventListener('click',event=>{if(event.target===dialog)dialog.close()});
    dialog.addEventListener('close',()=>trigger?.focus({preventScroll:true}));
  }
  const toast=[...document.querySelectorAll('.toast')].find(e=>/cart updated/i.test(e.textContent));
  if(toast)document.querySelectorAll('.cart-link,.mobile-shop-nav a:last-child').forEach(e=>e.classList.add('cart-feedback'));
})();

// Mystery game — use existing visible catalog cards as the recommendation pool.
(() => {
  const button=document.querySelector('[data-surprise]');
  const result=document.querySelector('[data-surprise-result]');
  const pool=[...document.querySelectorAll('.featured-products .card')];
  if(!button||!result||!pool.length)return;
  button.hidden=false;
  let last=-1;
  button.addEventListener('click',()=>{
    let index=Math.floor(Math.random()*pool.length);
    if(index===last&&pool.length>1)index=(index+1)%pool.length;
    last=index;
    const card=pool[index],art=card.querySelector('.art');
    result.querySelector('[data-surprise-link]').href=art.href;
    result.querySelector('[data-surprise-name]').textContent=card.querySelector('h3').textContent.trim();
    result.querySelector('[data-surprise-photo]').replaceChildren(...[...art.children].map(el=>el.cloneNode(true)));
    const img=result.querySelector('img');if(img)img.loading='eager';
    result.hidden=false;
    result.classList.remove('flipping');void result.offsetWidth;result.classList.add('flipping');
    button.textContent='Pick another game ↗';
  });
})();

// Native quantity input remains functional without JS; step buttons respect
// real stock bounds and never change the server-confirmed subtotal.
(() => {
  for (const form of document.querySelectorAll('[data-cart-quantity]')) {
    const input=form.elements.namedItem('quantity');
    const update=form.querySelector('button[value="update"]');
    const status=form.querySelector('[data-quantity-status]');
    const original=input.value;
    const buttons=[...form.querySelectorAll('[data-step]')];
    const sync=()=>{
      const n=input.valueAsNumber,min=Number(input.min),max=Number(input.max);
      for(const btn of buttons){
        btn.disabled=update.disabled||!Number.isFinite(n)||(Number(btn.dataset.step)<0?n<=min:n>=max);
      }
      status.textContent=input.value===original?'':input.validity.valid?'Select Update to save your quantity.':'Enter an available quantity.';
    };
    buttons.forEach(btn=>{btn.hidden=false;btn.addEventListener('click',()=>{
      const newValue=input.valueAsNumber+Number(btn.dataset.step);
      if(newValue>=Number(input.min)&&newValue<=Number(input.max)){input.value=String(newValue);sync()}
    })});
    input.addEventListener('input',sync);
    sync();
  }
  const updated=[...document.querySelectorAll('.toast')].some(el=>/cart updated/i.test(el.textContent));
  if(updated)document.querySelectorAll('[data-cart-item]').forEach(el=>el.classList.add('just-changed'));
})();
