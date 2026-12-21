"""Three-role inventory integration regression on an isolated schema."""
import os,re,sys
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
from threading import Barrier
assert re.fullmatch(r'boardgame_haven_test_[A-Za-z0-9_]+',os.environ.get('DB_NAME',''))
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'website'))
sys.path.insert(0,str(root/'catalog'))
from app import app,query,transaction
from seed import seed
from demo_inventory import seed as demo_seed
app.config['TESTING']=True

def post(client,path,status=302,**data):
    with client.session_transaction() as s:data['csrf']=s['csrf']
    r=client.post(path,data=data)
    assert r.status_code==status,(path,r.status_code,r.data[:500])
    return r
def login(role,email):
    client=app.test_client()
    path={'admin':'/admin/login','supplier':'/supplier/login','customer':'/login'}[role]
    client.get(path)
    post(client,path,email=email,password='HavenDemo!2026')
    return client
def scalar(sql,args=()):
    return next(iter(query(sql,args,one=True).values()))
def report(message):
    print('PASS',message,flush=True)

seed()
counts=demo_seed()
assert counts['in_stock']>0 and counts['out_of_stock']>0 and counts['low_stock']>0
assert demo_seed()['initialized']==0
report('Seed adds realistic demo stock, remains idempotent, and retains unavailable titles')
sid=scalar("SELECT supplier_id FROM suppliers WHERE supplier_name LIKE 'Playroom Market Catalog%%'")
pid=scalar("SELECT product_id FROM products WHERE data_origin='MARKET_VERIFIED' AND stock_quantity>5 ORDER BY product_id LIMIT 1")
price=scalar('SELECT price FROM products WHERE product_id=%s',(pid,))
quote=scalar('SELECT quoted_unit_cost FROM supplier_price_estimates WHERE product_id=%s AND supplier_id=%s',(pid,sid))
store=lambda:scalar('SELECT stock_quantity FROM products WHERE product_id=%s',(pid,))
vendor=lambda:scalar('SELECT supplier_stock FROM product_suppliers WHERE product_id=%s AND supplier_id=%s',(pid,sid))
a=login('admin','admin@haven.test')
s=login('supplier','market-demo@haven.test')
other=login('supplier','supplier1@haven.test')
c=login('customer','customer@haven.test')
assert a.get('/admin/inventory').status_code==200
assert s.get('/supplier/').status_code==200
assert c.get(f'/product/{pid}').status_code==200
assert b'Demonstration inventory' in c.get(f'/product/{pid}').data
assert c.get('/shop?available=1').status_code==200
report('Admin inventory, supplier portal and customer product/availability render')
before=store()
post(s,f'/supplier/items/{pid}/stock',active_supplier_id=sid,supplier_stock=12)
assert store()==before and vendor()==12
def po(qty):
    result=post(a,'/admin/supplier-orders/new',supplier_id=sid,**{f'qty_{pid}':qty,f'quote_{pid}':str(quote)})
    return result.location, '/supplier/orders/'+result.location.rsplit('/',1)[-1]
ap,sp=po(13)
post(s,sp+'/approve',422)
post(a,ap,422)
assert vendor()==12 and store()==before
assert other.get(sp).status_code==404
report('Over-stock approval, premature receipt and unauthorized supplier access rejected')
ap,sp=po(8)
post(s,sp+'/approve')
assert vendor()==12 and store()==before
post(s,f'/supplier/items/{pid}/stock',422,active_supplier_id=sid,supplier_stock=7)
post(s,f'/supplier/items/{pid}/stock',422,active_supplier_id=sid,supplier_stock='')
ap2,sp2=po(5)
post(s,sp2+'/approve',422)
report('Approved request reserves stock and blocks conflicting approval or inventory reduction')
post(s,sp+'/deny')
post(s,sp2+'/approve')
post(a,ap2)
assert store()==before+5 and vendor()==7
post(a,ap2,422)
assert store()==before+5 and vendor()==7
report('Withdrawal releases reservation; receipt transfers units exactly once')
# Customer pays for two items; this does not alter supplier physical stock.
with transaction() as cursor:
    cursor.execute('DELETE FROM cart_items WHERE cart_id=(SELECT cart_id FROM carts WHERE customer_id=3)')
post(c,'/cart',product_id=pid,quantity=2,action='add')
assert store()==before+5
post(c,'/checkout',shipping_address='QA address Alexandria',promo_code='',reviewed_code='',reviewed_total=str(price*2),action='pay')
assert store()==before+3 and vendor()==7
report('Cart does not reserve store stock; paid checkout deducts store only')
# Race two approvals for the last seven supplier units.
paths=[po(5)[1],po(5)[1]]
s2=login('supplier','market-demo@haven.test')
s2.get('/supplier/')

barrier=Barrier(2, timeout=10)
pairs=[]
for client,path in zip([s,s2],paths):
    with client.session_transaction() as ses: pairs.append((client,path,ses['csrf']))
def approve(pair):
    client,path,csrf=pair
    barrier.wait()
    return client.post(path+'/approve',data={'csrf':csrf}).status_code
with ThreadPoolExecutor(max_workers=2) as pool:
    tasks=[pool.submit(approve,pair) for pair in pairs]
    results=[task.result(timeout=30) for task in tasks]
assert sorted(results)==[302,422],results
report('Concurrent approval cannot oversell supplier inventory')
