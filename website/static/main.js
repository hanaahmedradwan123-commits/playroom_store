for (const image of document.querySelectorAll('[data-fallback]')) {
    const fallback = () => {
        const replacement = document.createElement('div');
        replacement.className = 'box fallback';
        replacement.textContent = image.alt;
        image.replaceWith(replacement);
    };
    image.addEventListener('error', fallback, {once: true});
    if (image.complete && image.naturalWidth === 0) fallback();
}

for (const form of document.querySelectorAll('[data-confirm]')) {
    form.addEventListener('submit', event => {
        if (!window.confirm(form.dataset.confirm)) event.preventDefault();
    });
}

for (const form of document.querySelectorAll('[data-validate]')) {
    for (const [startName, endName] of [['min_players', 'max_players'], ['start_date', 'end_date'], ['min_price','max_price']]) {
        const start = form.elements.namedItem(startName);
        const end = form.elements.namedItem(endName);
        if (!start || !end) continue;
        const validate = () => {
            const a = start.type === 'number' ? start.valueAsNumber : start.value;
            const b = end.type === 'number' ? end.valueAsNumber : end.value;
            const missing = startName==='min_players' && Boolean(start.value) !== Boolean(end.value);
            end.setCustomValidity(missing || (start.value && end.value && (startName==='start_date' ? a >= b : a > b))
                ? (startName==='start_date'?'End time must be strictly later than start time.':'Enter a matching range with the first value at or below the second.') : '');
        };
        start.addEventListener('input', validate);
        end.addEventListener('input', validate);
        validate();
    }
}

const filters = document.querySelector('details.filters');
if (filters && !filters.querySelector('[role=alert]') && matchMedia('(max-width: 760px)').matches) filters.open = false;

const supplierSelect = document.querySelector('[data-load-supplier]');
if (supplierSelect) {
    supplierSelect.addEventListener('change', () => {
        const submit = document.querySelector('[data-send-supplier-order]');
        if (submit) submit.disabled = true;
        if (supplierSelect.value) {
            supplierSelect.form.requestSubmit();
        } else {
            window.location.assign(supplierSelect.form.action);
        }
    });
}

const menuToggle=document.querySelector('.menu-toggle'), portalMenu=document.querySelector('.portal-menu'), menuShade=document.querySelector('.menu-shade');
if(menuToggle&&portalMenu&&menuShade){
    const animatedPortal=document.body.matches('.customer-portal,.admin-portal,.supplier-portal');
    let closeTimer;
    const completeClose=()=>{portalMenu.hidden=true;menuShade.hidden=true;portalMenu.classList.remove('menu-leaving');menuShade.classList.remove('menu-leaving');};
    const close=()=>{
        menuToggle.setAttribute('aria-expanded','false');
        menuToggle.focus({preventScroll:true});
        clearTimeout(closeTimer);
        if(animatedPortal&&!matchMedia('(prefers-reduced-motion: reduce)').matches&&!portalMenu.hidden){
            portalMenu.classList.add('menu-leaving');menuShade.classList.add('menu-leaving');
            closeTimer=setTimeout(completeClose,230);
        }else completeClose();
    };
    menuToggle.addEventListener('click',()=>{
        clearTimeout(closeTimer);portalMenu.classList.remove('menu-leaving');menuShade.classList.remove('menu-leaving');
        portalMenu.hidden=false;menuShade.hidden=false;menuToggle.setAttribute('aria-expanded','true');
        portalMenu.querySelector('.menu-close').focus({preventScroll:true});
    });
    portalMenu.querySelector('.menu-close').addEventListener('click',close);menuShade.addEventListener('click',close);
    portalMenu.querySelectorAll('a').forEach(a=>a.addEventListener('click',close));
    document.addEventListener('keydown',e=>{
        if(e.key==='Escape'&&!portalMenu.hidden)close();
        if(e.key==='Tab'&&!portalMenu.hidden&&menuToggle.getAttribute('aria-expanded')==='true'){
            const items=[...portalMenu.querySelectorAll('button:not([disabled]), a[href]')];
            if(!items.length)return;
            if(e.shiftKey&&document.activeElement===items[0]){e.preventDefault();items.at(-1).focus()}
            else if(!e.shiftKey&&document.activeElement===items.at(-1)){e.preventDefault();items[0].focus()}
        }
    });
}

for(const field of document.querySelectorAll('input[type=tel]')){
 const check=()=>{const digits=field.value.replace(/[ ()-]/g,'');field.setCustomValidity(!digits||/^(?:\+?[1-9][0-9]{6,14}|0[0-9]{8,10})$/.test(digits)?'':'Enter a valid local or international number (7–15 digits).')};
 field.addEventListener('input',check);check();
}

const poTotal=document.querySelector('[data-po-total]');
if(poTotal){
 const form=poTotal.closest('form');
 const calculate=()=>{
   let cents=0;
   for(const input of form.querySelectorAll('input[name^=qty_]')){
     const quote=form.elements.namedItem('quote_'+input.name.slice(4));
     if(quote&&input.valueAsNumber>0)cents+=Math.round(Number(quote.value)*100)*input.valueAsNumber;
   }
   poTotal.textContent=new Intl.NumberFormat('en-EG',{style:'currency',currency:'EGP'}).format(cents/100);
 };
 form.addEventListener('input',calculate);calculate();
}

// A reason and confirmation are mandatory only for a manual stock reduction.
const stockTarget=document.querySelector('#target_stock'), stockCurrent=document.querySelector('#expected_stock');
if(stockTarget && stockCurrent){
    const form=stockTarget.form, reason=form.elements.namedItem('reason'), confirm=form.elements.namedItem('confirm_adjustment');
    const status=document.querySelector('#stock-reason-status');
    const update=()=>{
        const reducing=Number.isFinite(stockTarget.valueAsNumber) && stockTarget.valueAsNumber>=0 && stockTarget.valueAsNumber<stockCurrent.valueAsNumber;
        reason.required=reducing;
        confirm.required=reducing;
        if(status) status.textContent=reducing?'Required':'Not required';
        reason.setCustomValidity(reducing && !reason.value.trim()?'Enter a reason for reducing stock.':'');
        if(!reducing) confirm.checked=false;
    };
    stockTarget.addEventListener('input',update);
    reason.addEventListener('input',update);
    update();
}
