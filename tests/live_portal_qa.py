"""Read-only HTTP checks against each running portal, apart from session login/switch/logout."""
from urllib.request import build_opener, HTTPCookieProcessor, HTTPRedirectHandler, Request
from urllib.error import HTTPError
from urllib.parse import urlencode, urlsplit, urljoin
from http.cookiejar import CookieJar
from html.parser import HTMLParser
from pathlib import Path
import sys,re
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'website'))
from app import query
PASSWORD='HavenDemo!2026'
class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self,*args,**kwargs): return None
class Markup(HTMLParser):
    def __init__(self,body):
        super().__init__(); self.csrf=None; self.assets=set(); self.feed(body)
    def handle_starttag(self,tag,attrs):
        d=dict(attrs)
        if tag=='input' and d.get('name')=='csrf': self.csrf=d.get('value')
        if tag in ('img','script') and d.get('src','').startswith('/static/'): self.assets.add(d['src'])
        if tag=='link' and d.get('href','').startswith('/static/'): self.assets.add(d['href'])
results=[]; assets={}
class Client:
    def __init__(self,role):
        self.role=role; self.base='http://127.0.0.1:'+{'customer':'5101','admin':'5102','supplier':'5103'}[role]
        self.opener=build_opener(NoRedirect(), HTTPCookieProcessor(CookieJar())); self.csrf=None
    def request(self,path,data=None):
        if data is not None:
            data=urlencode(data,doseq=True).encode()
        try: r=self.opener.open(Request(self.base+path,data=data),timeout=12)
        except HTTPError as exc: r=exc
        with r:
            body=r.read()
            if 'text/html' in r.headers.get('Content-Type',''):
                html=body.decode('utf8','replace')
                markup=Markup(html)
                if markup.csrf: self.csrf=markup.csrf
                assets.setdefault(self.role,set()).update(markup.assets)
            return r.status,body,r.headers
    def check(self,path,expected=200,data=None,contains=None,label=None):
        try:
            status,body,headers=self.request(path,data)
            ok=status==expected and headers.get('X-Playroom-Portal')==self.role and (contains is None or contains.encode() in body)
            results.append(ok); print(('PASS' if ok else 'FAIL'),self.role,label or path,'expected',expected,'actual',status,flush=True)
            return ok
        except Exception as exc:
            results.append(False); print('FAIL',self.role,label or path,type(exc).__name__,str(exc),flush=True); return False
    def login(self,email):
        path={'customer':'/login','admin':'/admin/login','supplier':'/supplier/login'}[self.role]
        self.check(path)
        return self.check(path,302,data={'email':email,'password':PASSWORD,'csrf':self.csrf},label='demo login '+email)
    def post(self,path,expected=302,**data):
        return self.check(path,expected,data={**data,'csrf':self.csrf})
def ids(sql,args=()): return [next(iter(r.values())) for r in query(sql,args)]
c=Client('customer')
for path in ['/','/shop','/login','/register','/shop?sort=price','/shop?sort=new','/shop?sort=popular','/shop?available=1','/shop?q=zz-no-match']:
    c.check(path)
for cat in ids('SELECT category_id FROM categories'): c.check('/shop?category='+str(cat))
for product in ids('SELECT product_id FROM products WHERE is_active=1'): c.check('/product/'+str(product))
for path in ['/shop?min_price=-1','/shop?players=100','/shop?category=abc']: c.check(path,422)
for path in ['/admin/','/supplier/','/admin/login','/supplier/login','/product/2147483647']: c.check(path,404)
for path in ['/cart','/checkout','/orders','/account']: c.check(path,302)
if c.login('customer@haven.test'):
    for path in ['/cart','/orders','/account']: c.check(path)
    for oid in ids("SELECT order_id FROM orders JOIN users ON customer_id=user_id WHERE email='customer@haven.test'"): c.check('/orders/'+str(oid))
    c.check('/orders/2147483647',404)
    c.check('/admin/products',404); c.check('/supplier/',404)
    c.post('/logout'); c.check('/account',302)
a=Client('admin'); a.check('/admin/',302)
for path in ['/shop','/supplier/','/register','/login']: a.check(path,404)
if a.login('admin@haven.test'):
    for path in ['/admin/','/admin/workspace','/admin/products','/admin/products/new','/admin/products?q=Alpha','/admin/inventory','/admin/inventory?level=low','/admin/inventory?level=out','/admin/inventory?level=available','/admin/inventory?q=zz-no-match','/admin/categories','/admin/categories/new','/admin/suppliers','/admin/suppliers/new','/admin/supplier-orders','/admin/supplier-orders/new','/admin/promos','/admin/promos/new','/account']:
        a.check(path,302 if path.endswith('/workspace') else 200)
    for id in ids('SELECT product_id FROM products'):
        a.check(f'/admin/products/{id}/edit'); a.check(f'/admin/inventory/{id}/movements')
    for id in ids('SELECT category_id FROM categories'): a.check(f'/admin/categories/{id}/edit')
    for id in ids('SELECT supplier_id FROM suppliers'):
        for path in [f'/admin/suppliers/{id}/edit',f'/admin/suppliers/{id}/account',f'/admin/supplier-orders/new?supplier_id={id}']: a.check(path)
    for id in ids("SELECT supplier_id FROM users WHERE role='SUPPLIER'"): a.check(f'/admin/suppliers/{id}/access')
    for id in ids('SELECT promo_id FROM promo_codes'): a.check(f'/admin/promos/{id}/edit')
    for id in ids('SELECT supplier_order_id FROM supplier_orders'): a.check(f'/admin/supplier-orders/{id}')
    for name in ['sales','customers','products','pending','promos']: a.check('/admin/reports/'+name)
    for path in ['/admin/inventory/999999/movements','/admin/products/999999/edit','/admin/suppliers/999999/account','/admin/reports/no-such-report']: a.check(path,404)
    a.post('/logout'); a.check('/admin/products',302)
s=Client('supplier'); s.check('/supplier/',302)
for path in ['/shop','/admin/','/login','/register']: s.check(path,404)
if s.login('supplier1@haven.test'):
    s.check('/supplier/')  # Sign-in rotates the CSRF token; load the authenticated form.
    companies=ids("""SELECT supplier_id FROM suppliers WHERE supplier_id=(SELECT supplier_id FROM users WHERE email='supplier1@haven.test') OR supplier_id IN (SELECT supplier_id FROM supplier_account_access WHERE user_id=(SELECT user_id FROM users WHERE email='supplier1@haven.test'))""")
    for sid in companies:
        s.post('/supplier/switch-company',supplier_id=sid)
        s.check('/supplier/'); s.check('/supplier/items/new'); s.check('/account')
        for pid in ids('SELECT product_id FROM product_suppliers WHERE supplier_id=%s',(sid,)): s.check(f'/supplier/items/{pid}/price')
        for oid in ids('SELECT supplier_order_id FROM supplier_orders WHERE supplier_id=%s',(sid,)): s.check(f'/supplier/orders/{oid}')
    s.post('/supplier/switch-company',403,supplier_id=2147483647)
    s.check('/supplier/orders/999999',404); s.check('/supplier/items/999999/price',404)
    s.post('/logout'); s.check('/supplier/',302)
for role,paths in assets.items():
    client=Client(role)
    for path in sorted(paths): client.check(path)
print('TOTAL',len(results),'PASS',sum(results),'FAIL',len(results)-sum(results))
sys.exit(not all(results))
