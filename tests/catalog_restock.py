"""Restocking integration on a disposable schema only."""
import os,re,sys
from pathlib import Path
if not re.fullmatch(r'boardgame_haven_test_[A-Za-z0-9_]+',os.environ.get('DB_NAME','')):
    raise RuntimeError('Use a disposable test schema')
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'website'))
from app import app,query
app.config['TESTING']=True
def check(label,result):
    assert result,label
    print('PASS',label)
def post(client,path,**data):
    with client.session_transaction() as s:data['csrf']=s['csrf']
    return client.post(path,data=data)
def login(role,email):
    c=app.test_client(); c.get('/'+role+'/login'); assert post(c,'/'+role+'/login',email=email,password='HavenDemo!2026').status_code==302; return c
a=login('admin','admin@haven.test'); s=login('supplier','supplier1@haven.test'); m=login('supplier','market-demo@haven.test')
a.get('/admin/');s.get('/supplier/');m.get('/supplier/')
stock=lambda:query('SELECT stock_quantity FROM products WHERE product_id=1',one=True)['stock_quantity']
before=stock()
r=post(a,'/admin/supplier-orders/new',supplier_id=1,qty_1=3)
check('Admin requests replenishment',r.status_code==302)
path=r.headers['Location']; oid=int(path.rsplit('/',1)[-1]); sp=f'/supplier/orders/{oid}'
check('Supplier sees assigned purchase order',s.get(sp).status_code==200)
check('Other supplier cannot see request',m.get(sp).status_code==404)
check('Unapproved receipt rejected',post(a,path).status_code==422)
check('Supplier approves order',post(s,sp+'/approve',active_supplier_id=1).status_code==302)
check('Approval does not alter store stock',stock()==before)
check('Admin receives delivery',post(a,path).status_code==302)
check('Receipt increments store stock exactly once',stock()==before+3)
check('Duplicate receipt rejected',post(a,path).status_code==422 and stock()==before+3)
