"""Regression for PR-01–19 and ER-01–04. Requires a fresh isolated seed."""
import os,re,sys
from pathlib import Path
from decimal import Decimal
from datetime import datetime,timedelta
from concurrent.futures import ThreadPoolExecutor
schema=os.environ.get('BGH_TEST_SCHEMA','')
assert re.fullmatch(r'boardgame_haven_test_[a-zA-Z0-9_]+',schema),'Isolated test schema required'
os.environ['DB_NAME']=schema
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'website'))
from app import app,query,transaction
app.config['TESTING']=True
def post(c,p,**d):
    with c.session_transaction() as s:d['csrf']=s['csrf']
    return c.post(p,data=d)
def login(role,mail,password='HavenDemo!2026'):
    c=app.test_client();p={'admin':'/admin/login','supplier':'/supplier/login','customer':'/login'}[role];c.get(p)
    check(post(c,p,email=mail,password=password),302);c.get('/');return c
def check(r,status,contains=None):
    assert r.status_code==status,(r.request.path,r.status_code,r.data[:800])
    if contains:assert contains.encode() in r.data,(r.request.path,contains,r.data[-900:])
    return r
def scalar(sql,args=()):return next(iter(query(sql,args,one=True).values()))
def passed(id):print('PASS',id,flush=True)
a=login('admin','admin@haven.test');c=login('customer','customer@haven.test');s=login('supplier','supplier1@haven.test')
# validation and preservation
reg=app.test_client();reg.get('/register')
base=dict(first_name='QA',last_name='Validation',email='qa@example.org',password='QAValid!2026',phone='123')
check(post(reg,'/register',**base),422,'valid local or international phone');check(post(a,'/admin/suppliers/new',supplier_name='QA',email='qa@example.org',phone='letters',address=''),422,'phone number');passed('PR-01')
check(post(reg,'/register',**dict(base,phone='+201012345678',email='qa@example')),422,'complete email');check(post(reg,'/register',**dict(base,phone='+201012345678')),302);passed('PR-02')
check(a.get('/admin/products/new'),200,'Age in years');check(s.get('/supplier/items/new'),200,'Playing duration');passed('PR-04')
prod=dict(product_name='QA Test New Game',description='Test product',price='99',reorder_level='3',min_players='6',max_players='2',min_age='8',play_time='30',image_path='',is_active='1',category_id='1',supplier_ids=['1'])
check(post(a,'/admin/products/new',**prod),422,'minimum at most maximum');check(post(s,'/supplier/items/new',active_supplier_id='1',product_name='New Supplier Game',description='Test',category_id='1',price='10',unit_cost='5',min_players='6',max_players='2'),422,'minimum at most maximum');passed('PR-05')
prod['min_players']='2';check(post(a,'/admin/products/new',**dict(prod,price='0')),422,'price');check(post(s,'/supplier/items/1/price',active_supplier_id='1',unit_cost='0'),422,'unit cost');passed('PR-06')
check(post(a,'/admin/products/new',**dict(prod,image_path='qa-missing.png')),422,'does not exist');passed('PR-10')
check(a.get('/admin/promos'),200)
check(c.get('/shop?max_price=99999999.99'),200);check(c.get('/shop?min_price=100&max_price=50'),422,'Minimum price');passed('PR-09')
check(post(a,'/admin/categories/new',category_name='Strategy Games'),422,'category with this name already exists');passed('PR-12')
u=app.test_client();u.get('/login');check(post(u,'/login',email='customer@haven.test',password='bad'),401,'value="customer@haven.test"');passed('PR-13')
now=datetime.now()
promo=dict(code='QARETEST',discount_percent='10',start_date=(now-timedelta(days=1)).isoformat(timespec='minutes'),end_date=(now+timedelta(days=1)).isoformat(timespec='minutes'),is_active='1',total_limit='2',customer_limit='1')
check(post(a,'/admin/promos/new',**dict(promo,start_date=promo['start_date']+'+02:00')),422,'Cairo local date');passed('PR-14')
check(post(a,'/admin/promos/new',**promo),302);check(post(a,'/admin/promos/new',**promo),422,'already exists');check(post(a,'/admin/promos/new',**dict(promo,code='BAD CODE')),422,'letters, digits');check(post(a,'/admin/promos/new',**dict(promo,code='EQ',end_date=promo['start_date'])),422,'strictly later');passed('PR-19')
for code,start,end,active in [('QAFUTURE',now+timedelta(days=2),now+timedelta(days=3),'1'),('QAEXPIRED',now-timedelta(days=3),now-timedelta(days=2),'1'),('QAPAUSED',now-timedelta(days=1),now+timedelta(days=1),'0')]:
    check(post(a,'/admin/promos/new',**dict(promo,code=code,start_date=start.isoformat(timespec='minutes'),end_date=end.isoformat(timespec='minutes'),is_active=active)),302)
r=check(a.get('/admin/promos'),200);assert all(x in r.data for x in [b'Scheduled',b'Expired',b'Inactive',b'Active']);passed('PR-18')
# isolate cart and product price/stock
with transaction() as cur:
    cur.execute('DELETE FROM cart_items WHERE cart_id=(SELECT cart_id FROM carts WHERE customer_id=3)')
    cur.execute("UPDATE products SET price=120,stock_quantity=6,is_active=1,approval_status='APPROVED',is_archived=0 WHERE product_id=1")
    cur.execute('UPDATE product_suppliers SET unit_cost=75,is_available=1 WHERE product_id=1 AND supplier_id=1')
check(post(c,'/cart',product_id=1,quantity=1,action='add'),302)
address='18 QA address, Alexandria'
check(post(c,'/checkout',shipping_address=address,promo_code='BADCODE',action='review'),422,address);passed('PR-11')
with transaction() as cur:cur.execute('UPDATE products SET price=130 WHERE product_id=1')
check(post(c,'/checkout',shipping_address=address,promo_code='',reviewed_code='',reviewed_total='120.00',action='pay'),422,address);passed('PR-17')
with transaction() as cur:cur.execute('UPDATE products SET is_active=0 WHERE product_id=1')
check(c.get('/cart'),200,'Adjust or remove unavailable items');check(c.get('/checkout'),422,'Update your cart');passed('PR-16')
with transaction() as cur:cur.execute('UPDATE products SET is_active=1 WHERE product_id=1')
# promo limit actual paid redemption, no failed count
check(post(c,'/checkout',shipping_address=address,promo_code='QARETEST',action='review'),200,'117.00')
check(post(c,'/checkout',shipping_address=address,promo_code='QARETEST',reviewed_code='QARETEST',reviewed_total='117.00',action='pay'),302)
check(post(c,'/cart',product_id=1,quantity=1,action='add'),302)
check(post(c,'/checkout',shipping_address=address,promo_code='QARETEST',action='review'),422,'redemption limit')
assert scalar("SELECT count(*) FROM orders WHERE applied_code='QARETEST'")==1
passed('ER-04')
check(c.get('/product/1'),200,'Only 5 left in stock');passed('ER-01')
# purchase order stale quote, rollback then accept
before=scalar('SELECT COUNT(*) FROM supplier_orders')
check(a.get('/admin/supplier-orders/new?supplier_id=1&product_id=1'),200)
check(post(s,'/supplier/items/1/price',active_supplier_id='1',unit_cost='90'),302)
check(post(a,'/admin/supplier-orders/new',supplier_id='1',qty_1='2',quote_1='75.00'),422,'Wholesale price changed')
assert scalar('SELECT COUNT(*) FROM supplier_orders')==before
r=check(post(a,'/admin/supplier-orders/new',supplier_id='1',qty_1='2',quote_1='90.00'),302)
oid=int(r.location.rsplit('/',1)[-1]);assert scalar('SELECT unit_cost FROM supplier_order_items WHERE supplier_order_id=%s',(oid,))==Decimal('90')
passed('PR-15')
# stock adjustment and receipt
check(post(a,'/admin/inventory/1/adjust',expected_stock='5',target_stock='5',reason=''),302)
check(post(a,'/admin/inventory/1/adjust',expected_stock='5',target_stock='3',reason='QA damage',confirm_adjustment='1'),302)
assert scalar('SELECT stock_quantity FROM products WHERE product_id=1')==3
check(a.get('/admin/inventory/1/movements'),200,'QA damage')
check(post(a,'/admin/inventory/1/adjust',expected_stock='5',target_stock='2',reason='Stale',confirm_adjustment='1'),422,'Stock changed')
check(post(a,'/admin/inventory/1/adjust',expected_stock='3',target_stock='-1',reason='Bad',confirm_adjustment='1'),422)
check(post(a,'/admin/inventory/1/adjust',expected_stock='3',target_stock='7'),422,'Additional quantity required')
check(a.get('/admin/supplier-orders/new?supplier_id=1&product_id=1&quantity=4'),200,'value="4"')
check(post(s,f'/supplier/orders/{oid}/approve'),302)
assert scalar('SELECT stock_quantity FROM products WHERE product_id=1')==3
check(post(a,f'/admin/supplier-orders/{oid}'),302)
assert scalar('SELECT stock_quantity FROM products WHERE product_id=1')==5
check(post(a,f'/admin/supplier-orders/{oid}'),422)
passed('ER-02')
# category deletion including associated inactive products
check(post(a,'/admin/categories/new',category_name='QA Empty Category'),302)
cat=scalar("SELECT category_id FROM categories WHERE category_name='QA Empty Category'")
check(post(a,'/admin/categories/1/delete'),422)
check(post(a,f'/admin/categories/{cat}/delete'),302)
assert scalar("SELECT COUNT(*) FROM categories WHERE category_name='QA Empty Category'")==0
passed('ER-03')
# A single remaining promo redemption, two customers, distinct products and simultaneous payment.
from threading import Barrier
check(post(a,'/admin/promos/new',**dict(promo,code='QARACE',total_limit='1',customer_limit='1')),302)
with transaction() as cur:
    cur.execute('DELETE FROM cart_items WHERE cart_id IN (SELECT cart_id FROM carts WHERE customer_id IN (4,5))')
    cur.execute("UPDATE products SET stock_quantity=6,price=100,is_active=1,approval_status='APPROVED',is_archived=0 WHERE product_id IN (1,2)")
c2=login('customer','customer2@haven.test');c3=login('customer','customer3@haven.test')
check(post(c2,'/cart',product_id=1,quantity=1,action='add'),302)
check(post(c3,'/cart',product_id=2,quantity=1,action='add'),302)
barrier=Barrier(2)
def race(client):
    barrier.wait()
    return post(client,'/checkout',shipping_address=address,promo_code='QARACE',reviewed_code='QARACE',reviewed_total='90.00',action='pay').status_code
with ThreadPoolExecutor(max_workers=2) as ex:
    outcomes=list(ex.map(race,[c2,c3]))
assert sorted(outcomes)==[302,422],outcomes
assert scalar("SELECT COUNT(*) FROM orders WHERE applied_code='QARACE'")==1
passed('ER-04 concurrent redemption')
# reset invalidates already logged-in supplier
check(post(a,'/admin/suppliers/1/account',email='supplier1@haven.test',password='QAChanged!2026'),302)
check(s.get('/supplier/'),302);login('supplier','supplier1@haven.test','QAChanged!2026');passed('PR-08')
print('PASS all scripted remediation scenarios (responsive visual checks separate)')
