"""Period reuse regression; run only on a fresh disposable database."""
import os,re,sys
from pathlib import Path
from datetime import timedelta
from threading import Barrier
from concurrent.futures import ThreadPoolExecutor
assert re.fullmatch(r'boardgame_haven_test_[A-Za-z0-9_]+',os.environ.get('DB_NAME',''))
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'website'))
from app import app,query,transaction
app.config['TESTING']=True

def post(c,path,status=302,**data):
    with c.session_transaction() as session:data['csrf']=session['csrf']
    r=c.post(path,data=data)
    assert r.status_code==status,(path,r.status_code,r.data[:600])
    return r

def login(role,email):
    c=app.test_client()
    path='/admin/login' if role=='admin' else '/login'
    c.get(path)
    post(c,path,email=email,password='HavenDemo!2026')
    c.get('/admin/' if role=='admin' else '/')
    return c

def check(msg):
    print('PASS',msg,flush=True)
def campaigns(code):
    return query('SELECT * FROM promo_codes WHERE code=%s ORDER BY start_date',(code,))

a=login('admin','admin@haven.test')
a2=login('admin','admin2@haven.test')
c=login('customer','customer@haven.test')
now=query('SELECT NOW() t',one=True)['t']
def fields(code,start,end,discount='10',active=1,limit='1'):
    return dict(code=code,discount_percent=discount,start_date=start.isoformat(),end_date=end.isoformat(),total_limit='',customer_limit=limit,is_active=active)
def create(data,status=302):return post(a,'/admin/promos/new',status,**data)
def edit(pid,data,status=302):return post(a,f'/admin/promos/{pid}/edit',status,**data)
day=timedelta(days=1)
old=fields('PERIOD10',now-3*day,now-2*day)
current=fields('period10',now-day,now+day)
future=fields('PERIOD10',now+day,now+2*day,discount='20')
for row in (old,current,future):create(row)
rows=campaigns('PERIOD10');assert len(rows)==3 and all(r['code']=='PERIOD10' for r in rows)
check('Same code allowed in expired, current and adjacent future periods; normalized case')
for start,end in [(now-2*day,now), (now,now+day), (now-2*day,now+2*day), (now-day,now+day)]:
    assert b'overlapping date period' in create(fields('period10',start,end),422).data
create(fields('PERIOD10',now,now+day,active=0),422)
create(fields('OTHER10',now-day,now+day))
check('Partial, contained, containing, exact and inactive overlap rejected; different code allowed')
edit(rows[1]['promo_id'],current)
edit(rows[1]['promo_id'],fields('PERIOD10',now-day,now+2*day),422)
check('Editing unchanged period succeeds; overlapping edit rejected')
listing=a.get('/admin/promos'); assert listing.status_code==200 and listing.data.count(b'PERIOD10')>=3
assert a.get('/admin/reports/promos').status_code==200
assert c.get('/').data.count(b'PERIOD10')==1
check('Admin lists each campaign and storefront advertises only current campaign')

with transaction() as cur:
    cur.execute('DELETE FROM cart_items WHERE cart_id=(SELECT cart_id FROM carts WHERE customer_id=3)')
    cur.execute('UPDATE products SET price=100,stock_quantity=10 WHERE product_id=1')
post(c,'/cart',product_id=1,quantity=1,action='add')
review=post(c,'/checkout',200,shipping_address='QA Alexandria',promo_code='PERIOD10',action='review')
assert f'name="reviewed_promo_id" value="{rows[1]["promo_id"]}"'.encode() in review.data
post(c,'/checkout',422,shipping_address='QA Alexandria',promo_code='PERIOD10',reviewed_code='PERIOD10',reviewed_promo_id=rows[0]['promo_id'],reviewed_total='90.00',action='pay')
post(c,'/checkout',shipping_address='QA Alexandria',promo_code='PERIOD10',reviewed_code='PERIOD10',reviewed_promo_id=rows[1]['promo_id'],reviewed_total='90.00',action='pay')
assert query("SELECT promo_id,applied_discount_percent FROM orders WHERE applied_code='PERIOD10' ORDER BY order_id DESC LIMIT 1",one=True)['promo_id']==rows[1]['promo_id']
post(c,'/cart',product_id=1,quantity=1,action='add')
assert b'redemption limit' in post(c,'/checkout',422,shipping_address='QA Alexandria',promo_code='PERIOD10',action='review').data
check('Checkout selects current campaign ID; stale campaign blocked; per-campaign redemption enforced')
# Simulate the transition to the next campaign by moving both windows together
# through the admin UI. Existing paid order remains attached to original ID.
mid=query('SELECT NOW() t',one=True)['t']
edit(rows[1]['promo_id'],fields('PERIOD10',now-day,mid))
edit(rows[2]['promo_id'],fields('PERIOD10',mid,now+2*day,discount='20'))
post(c,'/checkout',200,shipping_address='QA Alexandria',promo_code='PERIOD10',action='review')
post(c,'/checkout',shipping_address='QA Alexandria',promo_code='PERIOD10',reviewed_code='PERIOD10',reviewed_promo_id=rows[2]['promo_id'],reviewed_total='80.00',action='pay')
orders=query("SELECT promo_id,applied_discount_percent FROM orders WHERE applied_code='PERIOD10' ORDER BY order_id")
assert [r['promo_id'] for r in orders]==[rows[1]['promo_id'],rows[2]['promo_id']]
assert [int(r['applied_discount_percent']) for r in orders]==[10,20]
check('Adjacent campaign starts at prior end; redemption resets and old orders retain their campaign')

race_fields=fields('RACEPERIOD',now,now+day)
barrier=Barrier(2,timeout=10)
def race(client):
    with client.session_transaction() as s:token=s['csrf']
    barrier.wait()
    return client.post('/admin/promos/new',data=dict(race_fields,csrf=token)).status_code
with ThreadPoolExecutor(max_workers=2) as executor:
    results=list(executor.map(race,[a,a2]))
assert sorted(results)==[302,422],results
assert len(campaigns('RACEPERIOD'))==1
check('Concurrent overlapping campaign creation allows only one submission')
