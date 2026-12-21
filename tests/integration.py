"""Destructive fixtures for a separately seeded boardgame_haven_test schema only."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import os
import sys
from threading import Barrier
from decimal import Decimal

test_schema = os.environ.get('BGH_TEST_SCHEMA', 'boardgame_haven_test')
import re
if not re.fullmatch(r'boardgame_haven_test(?:_[a-zA-Z0-9_]+)?', test_schema):
    raise RuntimeError('Refusing to use an unapproved test schema.')
os.environ['DB_NAME'] = test_schema
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'website'))
from app import REPORTS, app, query, transaction
from pymysql import MySQLError

app.config['TESTING'] = True
PASSWORD = 'HavenDemo!2026'


def post(client, path, **values):
    with client.session_transaction() as session:
        values['csrf'] = session['csrf']
    if path=='/admin/supplier-orders/new' and 'supplier_id' in values:
        for field in list(values):
            if field.startswith('qty_') and str(values[field]):
                pid=int(field[4:])
                quote=query('SELECT quoted_unit_cost FROM supplier_price_estimates WHERE product_id=%s AND supplier_id=%s',(pid,values['supplier_id']),one=True)
                if quote:values.setdefault('quote_'+str(pid),str(quote['quoted_unit_cost']))
    return client.post(path, data=values)


def login(email='customer@haven.test'):
    client = app.test_client()
    path = '/login'
    if email.startswith('admin'):
        path = '/admin/login'
    elif email.startswith('supplier'):
        path = '/supplier/login'
    assert client.get(path).status_code == 200
    assert post(client, path, email=email, password=PASSWORD).status_code == 302
    client.get('/')
    return client


def scalar(sql, args=()):
    with transaction() as cursor:
        cursor.execute(sql, args)
        return next(iter(cursor.fetchone().values()))


def execute(sql, args=()):
    with transaction() as cursor:
        cursor.execute(sql, args)
        return cursor.lastrowid


def reject(name, sql, args=()):
    try:
        execute(sql, args)
    except MySQLError as error:
        assert error.args[0] in (1048, 1062, 1216, 1452, 1644, 3105, 3819), error
        print(f'PASS DB {name}: MySQL {error.args[0]}')
    else:
        raise AssertionError(name)


def status(response, expected):
    assert response.status_code == expected, (response.request.path,response.status_code,response.data[:500])
    return response


def stock(product):
    return scalar('SELECT stock_quantity FROM products WHERE product_id=%s', (product,))


def cart(client, product, quantity=1, action='add'):
    return post(client, '/cart', product_id=product, quantity=quantity, action=action)


def buy(client, amount, code=''):
    return post(client, '/checkout', shipping_address='18 Demo Street, Alexandria',
                promo_code=code, reviewed_code=code, action='pay', reviewed_total=amount)


def check_database():
    cases = [
      ('unique email', "INSERT INTO users(first_name,last_name,email,password_hash) VALUES('A','B','admin@haven.test','x')"),
      ('unique category', "INSERT INTO categories(category_name) VALUES('Strategy Games')"),
      ('unique promo', "INSERT INTO promo_codes(code,discount_percent,start_date,end_date) VALUES('HAVEN10',10,NOW(),NOW())"),
      ('required values', 'UPDATE products SET product_name=NULL WHERE product_id=1'),
      ('foreign key', 'UPDATE products SET category_id=99999 WHERE product_id=1'),
      ('nonnegative price', 'UPDATE products SET price=-1 WHERE product_id=1'),
      ('nonnegative stock', 'UPDATE products SET stock_quantity=-1 WHERE product_id=1'),
      ('nonnegative reorder level', 'UPDATE products SET reorder_level=-1 WHERE product_id=1'),
      ('positive quantity', 'INSERT INTO cart_items VALUES(1,1,0)'),
      ('player range', 'UPDATE products SET min_players=8,max_players=2 WHERE product_id=1'),
      ('positive age', 'UPDATE products SET min_age=0 WHERE product_id=1'),
      ('positive duration', 'UPDATE products SET play_time=0 WHERE product_id=1'),
      ('promo percentage', 'UPDATE promo_codes SET discount_percent=101 WHERE promo_id=1'),
      ('promo dates', 'UPDATE promo_codes SET end_date=start_date-INTERVAL 1 DAY WHERE promo_id=1'),
      ('unique cart', 'INSERT INTO carts(customer_id) VALUES(3)'),
      ('unique cart line', 'INSERT INTO cart_items VALUES(2,1,1)'),
      ('unique order line', 'INSERT INTO order_items SELECT * FROM order_items WHERE order_id=1 LIMIT 1'),
      ('unique payment', 'INSERT INTO payments(order_id,amount) VALUES(1,10)'),
      ('customer role cart', 'INSERT INTO carts(customer_id) VALUES(1)'),
      ('customer role order', "INSERT INTO orders(customer_id,shipping_address) VALUES(1,'A')"),
      ('wrong supplier', 'INSERT INTO supplier_order_items(supplier_order_id,product_id,quantity) VALUES(1,2,1)'),
      ('invalid supplier state', "UPDATE supplier_orders SET status='CANCEL' WHERE supplier_order_id=1"),
      ('received on creation', 'INSERT INTO supplier_orders(supplier_id,created_by_admin_id,received_by_admin_id,received_date) VALUES(1,1,2,NOW())'),
      ('double receiving', "UPDATE supplier_orders SET received_date=NOW(),received_by_admin_id=2 WHERE supplier_order_id=3"),
    ]
    for name, sql in cases:
        reject(name, sql)


def check_customer():
    guest = app.test_client()
    status(guest.get('/register'), 200)
    status(guest.post('/register',data={}), 400)
    status(guest.post('/register',data={'csrf':'غير صالح'}), 400)
    fields = dict(first_name='Test',last_name='Shopper',email='integration@haven.test',password=PASSWORD,role='ADMIN')
    status(post(guest,'/register',**dict(fields,email='bad')),422)
    status(post(guest,'/register',**fields),302)
    duplicate = status(post(guest,'/register',**fields),409)
    assert b'An account already exists with this email address.' in duplicate.data
    assert b'Sign in to your existing account' in duplicate.data
    assert PASSWORD.encode() not in duplicate.data
    assert scalar("SELECT role FROM users WHERE email='integration@haven.test'") == 'CUSTOMER'
    status(post(guest,'/login',email='integration@haven.test',password='bad'),401)
    account = login('integration@haven.test')
    status(post(account,'/account',first_name='Updated',last_name='Shopper',email='integration@haven.test'),302)
    assert b'Updated' in status(account.get('/account'),200).data
    status(post(account,'/logout'),302)
    status(account.get('/account'),302)
    client = login()
    status(client.get('/admin/'),403)
    status(client.get('/checkout'),422)
    search = status(client.get('/shop?q=Terra&players=3&age=14&duration=90&min_price=1000&max_price=1300&available=1&category=1'),200)
    assert b'Terra Nova' in search.data and b'Mistwood Tales' not in search.data
    status(client.get('/product/22'),404)
    status(cart(client,22),422)
    status(cart(client,6),422)
    status(cart(client,4,3),422)
    before = stock(1)
    status(cart(client,1,2),302)
    status(cart(client,1,1,'update'),302)
    status(cart(client,5),302)
    status(cart(client,5,1,'remove'),302)
    status(cart(client,2),302)
    for code in ('NOTACODE','PAST15','NEXT20','PAUSED5'):
        status(buy(client,'2230.00',code),422)
    assert stock(1) == before
    response = status(buy(client,'2007.00','HAVEN10'),302)
    assert b'Order confirmed' in status(client.get(response.location),200).data
    assert stock(1) == before-1
    order_id = int(response.location.split('/')[-2])
    execute("UPDATE products SET product_name='Renamed Demo',price=1260 WHERE product_id=1")
    execute("UPDATE promo_codes SET code='EDITED10',discount_percent=15 WHERE promo_id=1")
    detail = status(client.get(f'/orders/{order_id}'),200).data
    assert b'Terra Nova' in detail and b'HAVEN10' in detail and b'2,007.00' in detail
    status(client.get('/orders'),200)
    status(login('customer2@haven.test').get(f'/orders/{order_id}'),404)
    status(client.get('/checkout'),422)
    status(cart(client,5),302)
    status(buy(client,'760.00'),302)
    print('PASS C1–C5: accounts, access, search filters, cart operations, four invalid promos, two successful checkouts and historical snapshots')


def check_admin():
    guest = app.test_client()
    assert status(guest.get('/admin/'), 302).location == '/admin/login'
    status(guest.get('/admin/login'), 200)
    status(post(guest, '/admin/login', email='customer@haven.test', password=PASSWORD), 401)
    status(guest.get('/login'), 200)
    status(post(guest, '/login', email='admin@haven.test', password=PASSWORD), 401)
    client = login('admin@haven.test')
    for page in ('','products','inventory?level=low','inventory?level=out','categories','suppliers','promos','supplier-orders'):
        status(client.get('/admin/'+page),200)
    fields = dict(product_name='Integration Game',description='Temporary test item',price='12.50',
                  reorder_level=1,is_active=1,category_id=1,supplier_ids=[1,2],min_players=1,max_players=4)
    status(post(client,'/admin/products/new',**dict(fields,price='-1')),422)
    status(post(client,'/admin/products/new',**fields),302)
    product_id = scalar("SELECT product_id FROM products WHERE product_name='Integration Game'")
    assert scalar('SELECT COUNT(*) FROM product_suppliers WHERE product_id=%s',(product_id,)) == 2
    status(post(client,f'/admin/products/{product_id}/edit',**dict(fields,is_active=0)),302)
    assert scalar('SELECT is_active FROM products WHERE product_id=%s',(product_id,)) == 0
    status(post(client,'/admin/suppliers/new',supplier_name='Integration Supply'),302)
    supplier = scalar("SELECT supplier_id FROM suppliers WHERE supplier_name='Integration Supply'")
    status(post(client,f'/admin/suppliers/{supplier}/edit',supplier_name='Integration Supply Edited'),302)
    status(post(client,'/admin/categories/new',category_name='Integration Category'),302)
    status(post(client,'/admin/supplier-orders/new',supplier_id=1,qty_2=3),422)
    quote_page = status(client.get('/admin/supplier-orders/new?supplier_id=1'),200).data
    assert b'Supplier range per unit' in quote_page and b'name="cost_' not in quote_page
    before = stock(1)
    response = status(post(client,'/admin/supplier-orders/new',supplier_id=1,qty_1=3,cost_1='7.00',qty_3=2),302)
    assert stock(1) == before
    supply_id = int(response.location.rsplit('/',1)[-1])
    quote = scalar('SELECT quoted_unit_cost FROM supplier_price_estimates WHERE supplier_id=1 AND product_id=1')
    assert quote != 7 and scalar('SELECT unit_cost FROM supplier_order_items WHERE supplier_order_id=%s AND product_id=1',
                                (supply_id,)) == quote
    assert b'Simulated supplier quote' in status(client.get(response.location),200).data
    reject('manual supplier quote edit', """
        UPDATE supplier_order_items SET unit_cost=1 WHERE supplier_order_id=%s AND product_id=1
        """, (supply_id,))
    status(post(client,response.location),422)
    status(post(login('supplier1@haven.test'), f'/supplier/orders/{supply_id}/approve'),302)
    status(post(client,response.location),302)
    assert stock(1) == before+3
    status(post(client,response.location),422)
    empty = execute('INSERT INTO supplier_orders(supplier_id,created_by_admin_id) VALUES(1,1)')
    status(post(client,f'/admin/supplier-orders/{empty}'),422)
    fields = dict(code='INTEGRATION',discount_percent='7.50',start_date='2026-01-01T09:00',end_date='2027-01-01T09:00',is_active=1)
    status(post(client,'/admin/promos/new',**fields),302)
    promo_id = scalar("SELECT promo_id FROM promo_codes WHERE code='INTEGRATION'")
    status(post(client,f'/admin/promos/{promo_id}/edit',**dict(fields,is_active=0)),302)
    status(post(client,f'/admin/promos/{promo_id}/edit',**dict(fields,is_active=1)),302)
    for report in ('sales','customers','products','pending','promos'):
        assert f'/admin/reports/{report}'.encode() in status(client.get(f'/admin/reports/{report}'),200).data
    print('PASS A1–A5: product edits, stock views, suppliers, multi-line order and receipt, code edits, five live report routes')


def race(actions):
    barrier = Barrier(len(actions))
    def run(action):
        barrier.wait(timeout=10)
        return action().status_code
    with ThreadPoolExecutor(max_workers=len(actions)) as worker:
        return sorted(worker.map(run,actions))


def check_transactions():
    one, two = login('customer8@haven.test'), login('customer9@haven.test')
    assert stock(21) == 1
    for client in (one,two):
        status(cart(client,21),302)
    order_count = scalar('SELECT COUNT(*) FROM orders')
    assert race([lambda: buy(one,'510.00'), lambda: buy(two,'510.00')]) == [302,422]
    assert stock(21) == 0 and scalar('SELECT COUNT(*) FROM orders') == order_count+1
    print('PASS TX1 parallel checkout: one payment and no overselling')
    admin1, admin2 = login('admin@haven.test'), login('admin2@haven.test')
    status(post(login('supplier3@haven.test'), '/supplier/orders/2/approve'),302)
    before = stock(6)
    assert race([lambda: post(admin1,'/admin/supplier-orders/2'),
                 lambda: post(admin2,'/admin/supplier-orders/2')]) == [302,422]
    assert stock(6) == before+12
    print('PASS TX2 parallel receipt: exactly one replenishment')
    client = login('customer10@haven.test')
    status(cart(client,3),302)
    before = stock(3)
    orders = scalar('SELECT COUNT(*) FROM orders')
    payments = scalar('SELECT COUNT(*) FROM payments')
    # The isolated test setup installs a failpoint that rejects one late payment.
    status(buy(client,'1400.00'),409)
    assert stock(3) == before
    assert scalar('SELECT COUNT(*) FROM orders') == orders
    assert scalar('SELECT COUNT(*) FROM payments') == payments
    assert b'Empire Builders' in status(client.get('/cart'),200).data
    print('PASS TX3 late payment rejection: order, lines and stock rolled back; cart retained')


def check_paid_sales():
    reports = [REPORTS[name][1] for name in ('sales', 'customers', 'products', 'promos')]
    before = [query(sql) for sql in reports]
    with transaction() as cursor:
        for order_status, payment_status in [('COMPLETED', 'FAILED'), ('PENDING', 'PENDING'),
                                             ('CANCELLED', 'PAID')]:
            cursor.execute("""
                INSERT INTO orders(customer_id,promo_id,shipping_address,order_status,applied_discount_percent,applied_code)
                VALUES(3,1,'Report test address',%s,10,'HAVEN10')
                """, (order_status,))
            order_id = cursor.lastrowid
            cursor.execute('INSERT INTO order_items VALUES(%s,1,100,12.50,\'Terra Nova\')', (order_id,))
            cursor.execute('INSERT INTO payments(order_id,amount,payment_status) VALUES(%s,123.45,%s)',
                           (order_id,payment_status))
    assert [query(sql) for sql in reports] == before
    print('PASS A5 settled sales: failed and pending payments and cancelled orders leave all four sales reports unchanged')


def check_supplier_portal():
    supplier = login('supplier1@haven.test')
    other = login('supplier2@haven.test')
    admin = login('admin@haven.test')
    customer = login()
    status(customer.get('/supplier/'), 403)
    status(supplier.get('/admin/'), 403)
    for route in ('/', '/shop', '/login', '/register'):
        html = status(app.test_client().get(route), 200).data
        assert b'href="/admin/login"' not in html and b'href="/supplier/login"' not in html
    status(post(other, '/supplier/switch-company', supplier_id=1), 403)
    status(post(supplier, '/supplier/switch-company', supplier_id=3), 302)
    assert b'Orbit Distribution' in status(supplier.get('/supplier/'), 200).data
    status(supplier.get('/supplier/orders/1'), 404)
    status(post(supplier, '/supplier/items/new', active_supplier_id=1), 422)
    status(post(supplier, '/supplier/switch-company', supplier_id=1), 302)
    status(post(supplier, '/supplier/items/new', active_supplier_id=1, category_id=1, product_name='Supplier test game',
                description='A supplier listing', price='100.00', unit_cost='62.50'), 302)
    product_id = scalar("SELECT product_id FROM products WHERE product_name='Supplier test game'")
    status(customer.get(f'/product/{product_id}'),404)
    status(post(admin,f'/admin/products/{product_id}/edit',product_name='Supplier test game',description='A supplier listing',price='100.00',reorder_level=3,is_active=1,category_id=1,supplier_ids=[1],approval_status='APPROVED'),302)
    assert b'Supplier test game' in status(customer.get(f'/product/{product_id}'), 200).data
    assert stock(product_id) == 0
    status(post(other, f'/supplier/items/{product_id}/price', active_supplier_id=2, unit_cost='1.00'), 404)
    fields = {'supplier_id': 1, f'qty_{product_id}': 2}
    first = status(post(admin, '/admin/supplier-orders/new', **fields), 302)
    order_id = int(first.location.rsplit('/', 1)[-1])
    status(post(supplier, f'/supplier/items/{product_id}/price', active_supplier_id=1, unit_cost='71.00'), 302)
    assert scalar('SELECT unit_cost FROM supplier_order_items WHERE supplier_order_id=%s', (order_id,)) == Decimal('62.50')
    second = status(post(admin, '/admin/supplier-orders/new', **fields), 302)
    later_id = int(second.location.rsplit('/', 1)[-1])
    assert scalar('SELECT unit_cost FROM supplier_order_items WHERE supplier_order_id=%s', (later_id,)) == Decimal('71.00')
    status(post(supplier, f'/supplier/items/{product_id}/availability', active_supplier_id=1, available=0), 302)
    status(post(admin, '/admin/supplier-orders/new', **fields), 422)
    status(post(admin, first.location), 422)
    status(post(other, f'/supplier/orders/{order_id}/approve'), 404)
    reject('wrong supplier approval', """
        UPDATE supplier_orders SET approved_at=NOW(),
        approved_by_supplier_id=(SELECT user_id FROM users WHERE supplier_id=2)
        WHERE supplier_order_id=%s
        """, (order_id,))
    status(post(supplier, f'/supplier/orders/{order_id}/approve'), 302)
    status(post(supplier, f'/supplier/orders/{order_id}/approve'), 422)
    assert stock(product_id) == 0
    status(post(admin, first.location), 302)
    assert stock(product_id) == 2
    status(post(supplier, f'/supplier/items/{product_id}/availability', active_supplier_id=1, available=1), 302)
    denied = status(post(admin, '/admin/supplier-orders/new', **fields), 302)
    denied_id = int(denied.location.rsplit('/', 1)[-1])
    denial_path = f'/supplier/orders/{denied_id}'
    assert f'Deny order #{denied_id}'.encode() in status(supplier.get('/supplier/'), 200).data
    assert f'action="{denial_path}/deny"'.encode() in status(supplier.get(denial_path), 200).data
    status(post(supplier, denial_path), 422)
    status(post(other, denial_path + '/deny'), 404)
    status(post(supplier, denial_path + '/deny', decision='approve'), 302)
    assert b'Denied' in status(supplier.get(denial_path), 200).data
    assert b'Denied' in status(admin.get(denied.location), 200).data
    assert scalar('SELECT status FROM supplier_orders WHERE supplier_order_id=%s', (denied_id,)) == 'DENIED'
    status(post(supplier, denial_path + '/approve'), 422)
    status(post(admin, denied.location), 422)
    replacement_path = f'/supplier/orders/{later_id}'
    status(post(supplier, replacement_path + '/approve'), 302)
    status(post(other, replacement_path + '/deny'), 404)
    status(post(supplier, replacement_path + '/deny'), 302)
    corrected = query('SELECT status,approved_at,denied_at FROM supplier_orders WHERE supplier_order_id=%s',
                      (later_id,), one=True)
    assert corrected['status'] == 'DENIED' and corrected['denied_at'] >= corrected['approved_at']
    status(post(admin, second.location), 422)
    assert stock(product_id) == 2
    alternate = status(post(admin, '/admin/supplier-orders/new', supplier_id=3, qty_6=1), 302)
    alternate_id = alternate.location.rsplit('/', 1)[-1]
    status(post(supplier, '/supplier/switch-company', supplier_id=3), 302)
    status(post(supplier, f'/supplier/orders/{alternate_id}/approve'), 302)
    status(admin.get('/admin/suppliers/1/access'), 200)
    status(post(admin, '/admin/suppliers/1/access', supplier_ids=['2']), 302)
    assert b'Delta Tabletop' in status(supplier.get('/supplier/'), 200).data
    status(post(supplier, '/supplier/switch-company', supplier_id=3), 403)
    print('PASS supplier portal: role isolation, listing, prices, removal, approval and receipt')


if __name__ == '__main__':
    check_database()
    check_customer()
    check_admin()
    check_transactions()
    check_paid_sales()
    check_supplier_portal()
