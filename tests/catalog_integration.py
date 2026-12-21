"""Database-integrated catalog tests, only on a disposable test schema."""
import os,sys,re
from pathlib import Path
schema=os.environ.get('DB_NAME','')
if not re.fullmatch(r'boardgame_haven_test_[A-Za-z0-9_]+',schema):raise RuntimeError('Use a disposable test schema')
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'website'))
sys.path.insert(0,str(root/'catalog'))
from app import app,query,transaction
app.config['TESTING']=True
from seed import seed
from attach_packaged_photos import attach
seed()
attach()
assert all(r['image_path'] and (root/'website/static/images/products'/r['image_path']).is_file() for r in query('SELECT image_path FROM products')), 'Fresh catalog contains products without photos'
def check(label,cond):
    if not cond:raise AssertionError(label)
    print('PASS',label,flush=True)
def post(client,path,**data):
    with client.session_transaction() as ss:data['csrf']=ss['csrf']
    return client.post(path,data=data)
def login(email,role='customer'):
    client=app.test_client()
    path='/login' if role=='customer' else '/'+role+'/login'
    check('login page '+role,client.get(path).status_code==200)
    check('sign in '+role,post(client,path,email=email,password='HavenDemo!2026').status_code==302)
    client.get({'admin':'/admin/','supplier':'/supplier/','customer':'/'}[role])
    return client
def getrow(sql,args=()):return query(sql,args,one=True)
# Public browsing
public=app.test_client()
check('catalog landing',public.get('/').status_code==200)
check('catalog pagination',public.get('/shop?page=2').status_code==200)
check('English search exact source product',b'UNO Flex' in public.get('/shop?q=UNO+Flex').data)
check('Arabic search',b'2ool Aw E3mel' in public.get('/shop?q='+__import__('urllib.parse',fromlist=['quote']).quote('قول أو اعمل')).data)
check('price range validation',public.get('/shop?min_price=900&max_price=100').status_code==422)
check('player, duration, age filter',public.get('/shop?players=4&duration=30&age=10').status_code==200)
check('language and difficulty filter',public.get('/shop?game_language=Arabic&difficulty=Easy').status_code==200)
check('sort and availability',public.get('/shop?available=1&sort=popular').status_code==200)
card=getrow("SELECT * FROM products WHERE product_name='UNO Flex'")
check('active product detail',public.get('/product/'+str(card['product_id'])).status_code==200)
check('unique name and SKU',getrow('SELECT COUNT(*) n,COUNT(DISTINCT product_name) names,COUNT(DISTINCT sku) skus FROM products')['n']==getrow('SELECT COUNT(DISTINCT sku) n FROM products')['n'])
check('no invented inventory',getrow("SELECT COUNT(*) n FROM products WHERE data_origin IN ('MARKET_VERIFIED','UNVERIFIED') AND stock_quantity<>0")['n']==0)
customer=login('customer@haven.test')
admin=login('admin@haven.test','admin')
supplier=login('supplier1@haven.test','supplier')
market=login('market-demo@haven.test','supplier')
check('customer cannot access admin',customer.get('/admin/products').status_code==403)
check('supplier cannot access admin',supplier.get('/admin/products').status_code==403)
check('admin cannot use customer wishlist',admin.get('/wishlist').status_code==403)
check('admin catalog and review filter',admin.get('/admin/products?review=PENDING').status_code==200)
check('admin charts',admin.get('/admin/').status_code==200)
check('admin brands',admin.get('/admin/brands').status_code==200)
check('admin inventory',admin.get('/admin/inventory').status_code==200)
check('admin new product form',admin.get('/admin/products/new').status_code==200)
check('market supplier sees assigned catalog',b'UNO Flex' in market.get('/supplier/').data)
check('other supplier cannot access imported item',supplier.get('/supplier/items/'+str(card['product_id'])+'/stock').status_code==404)
check('wishlist add',post(customer,'/wishlist',product_id=card['product_id'],action='add').status_code==302)
check('wishlist persisted',b'UNO Flex' in customer.get('/wishlist').data)
check('wishlist remove',post(customer,'/wishlist',product_id=card['product_id'],action='remove').status_code==302)
check('cannot buy out of stock',post(customer,'/cart',product_id=card['product_id'],quantity=1,action='add').status_code==422)
market.get('/supplier/')
sid=getrow('SELECT supplier_id FROM suppliers WHERE supplier_name LIKE %s',('Playroom Market Catalog%',))['supplier_id']
check('supplier stock separate',post(market,'/supplier/items/'+str(card['product_id'])+'/stock',active_supplier_id=sid,supplier_stock=15).status_code==302)
check('store stock unchanged',getrow('SELECT stock_quantity FROM products WHERE product_id=%s',(card['product_id'],))['stock_quantity']==0)
category=getrow("SELECT category_id FROM categories WHERE category_name='Card Games'")['category_id']
name='QA Catalog Approval Disposable Game'
check('supplier submit product',post(market,'/supplier/items/new',active_supplier_id=sid,category_id=category,product_name=name,description='QA disposable record',price='120',unit_cost='80').status_code==302)
new=getrow('SELECT * FROM products WHERE product_name=%s',(name,))
check('submission pending',new['approval_status']=='PENDING' and new['is_active']==0)
pid=new['product_id']
check('pending detail inaccessible',public.get('/product/'+str(pid)).status_code==404)
check('cannot buy pending',post(customer,'/cart',product_id=pid,quantity=1,action='add').status_code==422)
check('supplier duplicate rejected',post(market,'/supplier/items/new',active_supplier_id=sid,category_id=category,product_name=name,description='duplicate',price='120',unit_cost='80').status_code in (409,422))
check('supplier cannot edit another assigned company',post(supplier,'/supplier/items/'+str(pid)+'/stock',active_supplier_id=1,supplier_stock=2).status_code==404)
check('admin edit submission form',admin.get(f'/admin/products/{pid}/edit').status_code==200)
fields=dict(product_name=name,description='QA disposable record',price='120.00',reorder_level=5,min_players=2,max_players=4,min_age=8,play_time=30,image_path='',is_active=1,category_id=category,supplier_ids=sid,approval_status='APPROVED',is_archived=0)
check('admin approve and publish',post(admin,f'/admin/products/{pid}/edit',**fields).status_code==302)
check('published product visible',public.get(f'/product/{pid}').status_code==200)
check('admin archive',post(admin,f'/admin/products/{pid}/edit',**dict(fields,is_archived=1)).status_code==302)
check('archive removes public visibility',public.get(f'/product/{pid}').status_code==404)
# Existing order flow on fresh demo seed
before=getrow('SELECT stock_quantity FROM products WHERE product_id=1')['stock_quantity']
check('existing game add to cart',post(customer,'/cart',product_id=1,quantity=1,action='add').status_code==302)
check('checkout page',customer.get('/checkout').status_code==200)
check('simulated checkout with promo',post(customer,'/checkout',shipping_address='QA Demo, Alexandria',promo_code='HAVEN10',reviewed_code='HAVEN10',action='pay',reviewed_total='1125.00').status_code==302)
check('checkout decrements real stock in test schema',getrow('SELECT stock_quantity FROM products WHERE product_id=1')['stock_quantity']==before-1)
print('Catalog integration complete.')
