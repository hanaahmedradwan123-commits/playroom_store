"""Check rendered empty-field hints on the three portals in a disposable schema."""
import os,re,sys
from html.parser import HTMLParser
from pathlib import Path
assert re.fullmatch(r'boardgame_haven_test_[A-Za-z0-9_]+',os.environ.get('DB_NAME',''))
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'website'))
from app import app
app.config['TESTING']=True

class Fields(HTMLParser):
    def __init__(self):
        super().__init__()
        self.fields=[]
    def handle_starttag(self,tag,attrs):
        attrs=dict(attrs)
        if tag=='textarea' or (tag=='input' and attrs.get('type','text') not in ('hidden','checkbox','radio','file','button','submit','reset')):
            self.fields.append((tag,attrs))

def check(c,path):
    r=c.get(path)
    assert r.status_code==200,(path,r.status_code)
    parser=Fields();parser.feed(r.get_data(as_text=True))
    for tag,attrs in parser.fields:
        assert attrs.get('placeholder','').strip(), (path,attrs.get('name'),tag)
    print(f'PASS {path}: {len(parser.fields)} editable/display input hints')
    return len(parser.fields)

def login(role,email):
    c=app.test_client()
    path={'customer':'/login','admin':'/admin/login','supplier':'/supplier/login'}[role]
    c.get(path)
    with c.session_transaction() as s:token=s['csrf']
    r=c.post(path,data=dict(csrf=token,email=email,password='HavenDemo!2026'))
    assert r.status_code==302,(role,r.status_code)
    c.get({'customer':'/','admin':'/admin/','supplier':'/supplier/'}[role])
    return c
public=app.test_client()
total=sum(check(public,path) for path in ('/','/shop','/login','/register','/admin/login','/supplier/login','/product/1'))
a=login('admin','admin@haven.test')
s=login('supplier','supplier1@haven.test')
c=login('customer','customer@haven.test')
total+=sum(check(a,path) for path in ('/admin/','/admin/products','/admin/products/new','/admin/products/1/edit','/admin/inventory','/admin/inventory/1/adjust','/admin/categories/new','/admin/brands/new','/admin/suppliers/new','/admin/suppliers/1/edit','/admin/suppliers/1/account','/admin/supplier-orders/new?supplier_id=1','/admin/promos/new','/admin/promos/1/edit'))
for name in ('sales','customers','products','pending','promos'):
    path=f'/admin/reports/{name}'
    total+=check(a,path)
    response=a.get(path)
    assert f'report-visual-{name}'.encode() in response.data
total+=sum(check(s,path) for path in ('/supplier/','/supplier/items/new','/supplier/items/1/price','/supplier/items/1/stock'))
with c.session_transaction() as session:token=session['csrf']
assert c.post('/cart',data={'csrf':token,'product_id':1,'quantity':1,'action':'add'}).status_code==302
total+=sum(check(c,path) for path in ('/product/1','/cart','/checkout','/account'))
print(f'PASS {total} rendered text/number/date input and textarea instances across 34 pages.')
