"""Extra isolated fixture checks, including adversarial validation."""
from integration import *
from werkzeug.security import check_password_hash
from uuid import uuid4
tag=uuid4().hex[:8]
counts={'PASS':0,'FAIL':0}
def check(name, fn):
    try:
        fn()
    except Exception as e:
        counts['FAIL']+=1
        print(f'FAIL {name}: {type(e).__name__}: {str(e)[:200]}')
    else:
        counts['PASS']+=1
        print(f'PASS {name}')
def eq(a,b): assert a==b, (a,b)
a=login('admin@haven.test')
c=app.test_client()
c.get('/register')
fields=dict(first_name=' Boundary ',last_name='Tester',email=f'qa-{tag}@haven.test',password=PASSWORD)
for name, changes in [('blank first name',{'first_name':'  '}),('long name',{'first_name':'x'*51}),('invalid email',{'email':'bad@host'}),('short password',{'password':'1234567'}),('long password',{'password':'a'*129}),('long phone',{'phone':'x'*21})]:
    check('customer registration '+name,lambda d=changes:status(post(c,'/register',**dict(fields,**d)),422))
check('customer register and normalize email',lambda:status(post(c,'/register',**dict(fields,email=fields['email'].upper())),302))
account=login(fields['email'])
check('customer profile duplicate email',lambda:status(post(account,'/account',**dict(fields,email='admin@haven.test')),409))
check('customer invalid category filter',lambda:status(account.get('/shop?category=0'),422))
for q in ['players=100','age=-1','duration=0','min_price=NaN','max_price=abc']:
    check('customer invalid filter '+q,lambda q=q:status(account.get('/shop?'+q),422))
check('customer literal SQL injection search',lambda:status(account.get('/shop?q=%27%20OR%201%3D1%20--'),200))
check('customer max valid catalogue price filter',lambda:status(account.get('/shop?max_price=99999999.99'),200))
check('customer cart zero quantity',lambda:status(cart(account,1,0),422))
check('customer cart unknown action',lambda:status(cart(account,1,1,'bad'),422))
check('customer cart nonexistent product',lambda:status(cart(account,999999),422))
check('customer add valid product',lambda:status(cart(account,2),302))
check('customer stale reviewed total',lambda:status(buy(account,'1.00'),422))
check('customer empty shipping address',lambda:status(post(account,'/checkout',shipping_address=' ',action='pay',reviewed_total='1.00'),422))
check('customer review does not create order',lambda: (lambda n: (status(post(account,'/checkout',shipping_address='QA address',action='review'),200),eq(scalar('SELECT COUNT(*) FROM orders'),n)))(scalar('SELECT COUNT(*) FROM orders')))
check('customer inactive after cart addition',lambda: (execute('UPDATE products SET is_active=0 WHERE product_id=2'),status(buy(account,'980.00'),422),execute('UPDATE products SET is_active=1 WHERE product_id=2')))
sname='QA Supplier '+tag
check('admin supplier create',lambda:status(post(a,'/admin/suppliers/new',supplier_name=sname,email='qa@example.test'),302))
sid=scalar('SELECT supplier_id FROM suppliers WHERE supplier_name=%s',(sname,))
p=f'/admin/suppliers/{sid}/account'
check('admin supplier invalid email',lambda:status(post(a,p,email='bad',password=PASSWORD),422))
check('admin supplier duplicate account email',lambda:status(post(a,p,email='admin@haven.test',password=PASSWORD),409))
check('admin supplier short password',lambda:status(post(a,p,email='supplier'+tag+'@haven.test',password='short'),422))
se='supplier'+tag+'@haven.test'
check('admin supplier account provision',lambda:status(post(a,p,email=se,password=PASSWORD),302))
check('supplier password stored hashed',lambda: eq(check_password_hash(scalar('SELECT password_hash FROM users WHERE email=%s',(se,)),PASSWORD),True))
s=login(se)
check('supplier home correctly scoped',lambda: eq(sname.encode() in status(s.get('/supplier/'),200).data,True))
check('supplier switch without permission',lambda:status(post(s,'/supplier/switch-company',supplier_id=1),403))
check('admin grant supplier company access',lambda:status(post(a,f'/admin/suppliers/{sid}/access',supplier_ids=['1']),302))
check('supplier switch granted company',lambda:status(post(s,'/supplier/switch-company',supplier_id=1),302))
check('supplier stale company form',lambda:status(post(s,'/supplier/items/new',active_supplier_id=sid),422))
check('admin revoke supplier company access',lambda:status(post(a,f'/admin/suppliers/{sid}/access'),302))
check('supplier revoked company fallback',lambda:eq(sname.encode() in status(s.get('/supplier/'),200).data,True))
check('admin supplier reset login password',lambda:status(post(a,p,email=se,password=PASSWORD+'!'),302))
def supplier_login(password,expect):
    t=app.test_client();t.get('/supplier/login');return status(post(t,'/supplier/login',email=se,password=password),expect)
check('supplier old password rejected',lambda:supplier_login(PASSWORD,401))
check('supplier new password accepted',lambda:supplier_login(PASSWORD+'!',302))
check('supplier existing session invalidated after password reset',lambda:status(s.get('/supplier/'),302))
check('admin category blank rejected',lambda:status(post(a,'/admin/categories/new',category_name=' '),422))
cat='QA Category '+tag
check('admin category add',lambda:status(post(a,'/admin/categories/new',category_name=cat),302))
cid=scalar('SELECT category_id FROM categories WHERE category_name=%s',(cat,))
check('admin duplicate category rejected',lambda:status(post(a,'/admin/categories/new',category_name=cat.upper()),409))
check('admin category edit',lambda:status(post(a,f'/admin/categories/{cid}/edit',category_name=cat+' Edited'),302))
prod=dict(product_name='QA Product '+tag,description='QA description',price='100.00',reorder_level=1,is_active=1,category_id=cid,supplier_ids=[sid],min_players=1,max_players=4)
for name,d in [('blank name',{'product_name':' '}),('negative price',{'price':'-0.01'}),('fractional cents',{'price':'1.001'}),('invalid players',{'min_players':5}),('one player field',{'max_players':''}),('zero age',{'min_age':0}),('zero duration',{'play_time':0}),('negative reorder',{'reorder_level':-1}),('invalid status',{'is_active':2}),('nonexistent category',{'category_id':999999}),('no supplier',{'supplier_ids':[]}),('unknown supplier',{'supplier_ids':[999999]}),('path traversal image',{'image_path':'../secret.png'})]:
    check('admin product '+name,lambda d=d:status(post(a,'/admin/products/new',**dict(prod,**d)),422))
check('admin product image file existence',lambda:status(post(a,'/admin/products/new',**dict(prod,product_name='Missing image '+tag,image_path='does-not-exist-'+tag+'.png')),422))
promo=dict(code='QA'+tag,discount_percent='10',start_date='2026-01-01T00:00',end_date='2027-01-01T00:00',is_active=1)
for name,d in [('zero percent',{'discount_percent':'0'}),('over 100 percent',{'discount_percent':'100.01'}),('bad code',{'code':'QA !'}),('reverse dates',{'end_date':'2025-01-01T00:00'}),('bad date',{'start_date':'nonsense'}),('mixed timezone dates',{'start_date':'2026-01-01T00:00+02:00'})]:
    check('admin promo '+name,lambda d=d:status(post(a,'/admin/promos/new',**dict(promo,**d)),422))
check('admin promo valid creation',lambda:status(post(a,'/admin/promos/new',**promo),302))
check('admin promo lowercase duplicate',lambda:status(post(a,'/admin/promos/new',**dict(promo,code=promo['code'].lower())),409))
# New supplier session uses its own primary company.
s=app.test_client();s.get('/supplier/login');post(s,'/supplier/login',email=se,password=PASSWORD+'!');s.get('/supplier/')
item=dict(active_supplier_id=sid,category_id=cid,product_name='QA Supplier Item '+tag,description='QA item',price='100',unit_cost='60')
for name,d in [('missing name',{'product_name':' '}),('invalid price',{'price':'-1'}),('invalid cost',{'unit_cost':'-1'}),('invalid cents',{'unit_cost':'1.001'}),('missing category',{'category_id':''})]:
    check('supplier item '+name,lambda d=d:status(post(s,'/supplier/items/new',**dict(item,**d)),422))
check('supplier item creates zero inventory',lambda:status(post(s,'/supplier/items/new',**item),302))
pid=scalar('SELECT product_id FROM products WHERE product_name=%s',(item['product_name'],))
check('supplier stock remains zero',lambda:eq(stock(pid),0))
check('admin PO invalid quantity',lambda:status(post(a,'/admin/supplier-orders/new',supplier_id=sid,**{f'qty_{pid}':0}),422))
def lifecycle():
    response=status(post(a,'/admin/supplier-orders/new',supplier_id=sid,**{f'qty_{pid}':3}),302)
    order_id=int(response.location.rsplit('/',1)[-1])
    eq(stock(pid),0)
    status(post(s,f'/supplier/orders/{order_id}/approve'),302)
    eq(stock(pid),0)
    status(post(a,response.location),302)
    eq(stock(pid),3)
    status(cart(account,2,1,'remove'),302)
    status(cart(account,pid),302)
    status(buy(account,'100.00'),302)
    eq(stock(pid),2)
    page=status(a.get(f'/admin/inventory/{pid}/movements'),200).data
    assert b'Supplier receipt' in page and b'Customer sale' in page and b'+3' in page and b'-1' in page
check('end-to-end supplier item → PO → approval → receipt → customer sale → movement history',lifecycle)
print('TOTAL',counts)
