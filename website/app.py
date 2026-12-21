import argparse
import hmac
import os
import re
import secrets
import hashlib
import socket
import subprocess
import sys
import time
from contextlib import contextmanager
from datetime import datetime
from decimal import Decimal, InvalidOperation, ROUND_HALF_UP
from functools import wraps
from pathlib import Path
from urllib.request import urlopen

import pymysql
from dotenv import load_dotenv
from flask import Blueprint, Flask, abort, flash, g, redirect, render_template, request, session, url_for
from pymysql import err
from werkzeug.security import check_password_hash, generate_password_hash


load_dotenv(Path(__file__).resolve().with_name('.env'))

PORTAL_PORTS = {'customer': 5101, 'admin': 5102, 'supplier': 5103}
PORTAL_HOME = {'customer': 'shop.landing', 'admin': 'admin.dashboard', 'supplier': 'supplier.portal'}
PORTAL_ENDPOINTS = {
    'customer': {'auth.login', 'auth.register'},
    'admin': {'auth.admin_login'},
    'supplier': {'auth.supplier_login'},
}

app = Flask(__name__)
app.config.update(SECRET_KEY=os.environ['SECRET_KEY'], SESSION_COOKIE_HTTPONLY=True,
                  SESSION_COOKIE_SAMESITE='Lax', MAX_CONTENT_LENGTH=65536, PORTAL='combined')


def configure_portal(portal):
    app.config.update(
        PORTAL=portal,
        SESSION_COOKIE_NAME=f'playroom_{portal}',
        SECRET_KEY=hmac.digest(os.environ['SECRET_KEY'].encode(), portal.encode(), 'sha256'),
    )


# Database access and validation

def connect():
    return pymysql.connect(
        host=os.getenv('DB_HOST', '127.0.0.1'), port=int(os.getenv('DB_PORT', '3306')),
        user=os.getenv('DB_USER', 'boardgame_app'), password=os.getenv('DB_PASSWORD', ''),
        database=os.getenv('DB_NAME', 'boardgame_haven'), charset='utf8mb4',
        cursorclass=pymysql.cursors.DictCursor, init_command="SET time_zone = '+02:00'",
    )


@contextmanager
def transaction():
    with connect() as connection:
        try:
            with connection.cursor() as cursor:
                yield cursor
            connection.commit()
        except Exception:
            connection.rollback()
            raise


def query(sql, args=(), *, one=False):
    with transaction() as cursor:
        cursor.execute(sql, args)
        return cursor.fetchone() if one else cursor.fetchall()


class Invalid(ValueError):
    def __init__(self, message, field=None):
        super().__init__(message)
        self.field = field


def password_stamp(password_hash):
    return hmac.new(app.config['SECRET_KEY'] if isinstance(app.config['SECRET_KEY'], bytes) else app.config['SECRET_KEY'].encode(), password_hash.encode(), hashlib.sha256).hexdigest()


def phone_value(name='phone', optional=True):
    entry = value(name, 20, optional=optional)
    if entry:
        digits = re.sub(r'[ ()-]', '', entry)
        if not re.fullmatch(r'(?:\+?[1-9][0-9]{6,14}|0[0-9]{8,10})', digits):
            raise Invalid('Enter a valid local or international phone number (7–15 digits).', name)
    return entry


def form_context(**context):
    g.validation_form = context


def submitted_record(fields):
    result = {}
    for name, label, kind, limit, *optional in fields:
        if kind == 'password':
            continue
        if kind == 'multiselect':
            result[name] = [key for key, _ in limit if str(key) in request.form.getlist(name)]
        elif kind == 'select':
            result[name] = next((key for key, _ in limit if str(key)==request.form.get(name)), '')
        else:
            result[name] = request.form.get(name, '')
    return result



def require(role=None):
    def decorate(view):
        @wraps(view)
        def protected(*args, **kwargs):
            if not g.user:
                endpoints = {'ADMIN': 'auth.admin_login', 'SUPPLIER': 'auth.supplier_login'}
                return redirect(url_for(endpoints.get(role, 'auth.login')))
            if role and g.user['role'] != role:
                abort(403)
            return view(*args, **kwargs)
        return protected
    return decorate


def value(name, maximum, *, optional=False):
    entry = request.form.get(name, '').strip()
    if len(entry) > maximum or (not entry and not optional):
        raise Invalid(f'Enter a valid {name.replace("_", " ")} (up to {maximum} characters).', name)
    return entry or None


def email(name='email', *, optional=False):
    entry = value(name, 100, optional=optional)
    if entry and not re.fullmatch(r"[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,63}", entry):
        raise Invalid('Enter a complete email address, such as name@example.com.', name)
    if entry and (entry.startswith('.') or '..' in entry or '.@' in entry):
        raise Invalid('Enter a valid email address.', name)
    return entry.lower() if entry else None


def number(name, minimum, maximum, *, money=False, optional=False, source=None):
    source = request.form if source is None else source
    raw = source.get(name, '').strip()
    if optional and not raw:
        return None
    try:
        parsed = Decimal(raw) if money else int(raw)
        if not (Decimal(str(minimum)) <= parsed <= Decimal(str(maximum))) or (money and parsed != parsed.quantize(Decimal('.01'))):
            raise ValueError
        return parsed
    except (ValueError, InvalidOperation):
        raise Invalid(f'Enter a valid {name.replace("_", " ")} between {minimum} and {maximum}.', name) from None


# Request handling

@app.before_request
def prepare_request():
    if request.endpoint == 'static':
        return
    portal = app.config['PORTAL']
    if portal != 'combined' and request.endpoint:
        if request.endpoint == 'shop.landing' and portal != 'customer':
            return redirect(url_for(PORTAL_HOME[portal]))
        blueprint = 'shop' if portal == 'customer' else portal
        if (request.blueprint != blueprint and request.endpoint not in PORTAL_ENDPOINTS[portal]
                and request.endpoint not in ('auth.profile', 'auth.logout')):
            abort(404)
    token = session.setdefault('csrf', secrets.token_urlsafe(32))
    submitted = request.form.get('csrf', '') if request.method == 'POST' else token
    if not hmac.compare_digest(token.encode(), submitted.encode()):
        abort(400, 'The form expired. Reload the page and try again.')
    g.user = None
    g.cart_count = 0
    if session.get('user_id'):
        g.user = query('SELECT * FROM users WHERE user_id=%s', (session['user_id'],), one=True)
        if g.user and (session.get('auth_stamp') != password_stamp(g.user['password_hash']) or (portal != 'combined' and g.user['role'] != portal.upper())):
            session.clear()
            g.user = None
        if g.user and g.user['role'] == 'CUSTOMER':
            result = query("""
                SELECT COALESCE(SUM(i.quantity),0) AS count FROM carts c
                JOIN cart_items i USING(cart_id) WHERE c.customer_id=%s
                """, (g.user['user_id'],), one=True)
            g.cart_count = result['count']


@app.after_request
def identify_portal(response):
    response.headers['X-Playroom-Portal'] = app.config['PORTAL']
    return response


@app.context_processor
def portal_layout():
    return {'portal_home': PORTAL_HOME.get(app.config['PORTAL'], 'shop.landing')}


@app.errorhandler(Invalid)
def invalid(error):
    context = getattr(g, 'validation_form', None)
    if request.method == 'POST' and context:
        return render_template('form.html', **context, error=str(error), error_field=error.field,
                               record=submitted_record(context['fields'])), 422
    return render_template('error.html', title='Check your input', message=str(error)), 422


@app.errorhandler(err.IntegrityError)
def integrity(error):
    context=getattr(g,'validation_form',None)
    if context and error.args[0]==1062:
        field={'admin.category_form':'category_name','admin.promo_form':'code','auth.profile':'email','admin.supplier_account':'email'}.get(request.endpoint)
        if field:
            message={'category_name':'A category with this name already exists.','code':'This promo code already exists.','email':'This email address is already in use.'}[field]
            return render_template('form.html',**context,error=message,error_field=field,record=submitted_record(context['fields'])),409
    return render_template('error.html', title='Change could not be saved',
                           message='A record already exists or a database constraint rejected the change.'), 409


@app.errorhandler(err.OperationalError)
def database_error(error):
    if error.args[0] == 1644:
        return render_template('error.html', title='Change could not be saved', message=error.args[1]), 409
    app.logger.error('MySQL request failed with error code %s', error.args[0])
    if error.args[0] in (2002, 2003, 2006, 2013):
        return render_template('error.html', title='Database temporarily unavailable',
                               message='Playroom could not connect to MySQL. Please try again shortly.'), 503
    message = 'The change was rolled back. Try again.' if request.method == 'POST' else 'The page could not load its data. Try again.'
    return render_template('error.html', title='Database request failed',
                           message=message), 503


@app.errorhandler(400)
@app.errorhandler(403)
@app.errorhandler(404)
def http_error(error):
    return render_template('error.html', title=error.name, message=error.description), error.code


@app.template_filter('egp')
def egp(amount):
    return f'EGP {amount:,.2f}' if amount is not None else 'Price to be confirmed'


# Account and sign-in

auth = Blueprint('auth', __name__)
PROFILE = [('first_name', 'First name', 'text', 50), ('last_name', 'Last name', 'text', 50),
           ('email', 'Email address', 'email', 100), ('phone', 'Phone (optional)', 'tel', 20, True)]
PASSWORD = [('password', 'Password', 'password', 128)]


@auth.route('/register', methods=['GET', 'POST'])
def register():
    form = dict(title='Create an account', fields=PROFILE + PASSWORD, password_min=8)
    if request.method == 'POST':
        form_context(**form)
        first, last, address, phone = profile_values()
        password = request.form.get('password', '')
        if not 8 <= len(password) <= 128:
            raise Invalid('Use a password of 8 to 128 characters.')
        password_hash = generate_password_hash(password)
        try:
            with transaction() as cursor:
                cursor.execute('INSERT INTO users(first_name,last_name,email,phone,password_hash) VALUES(%s,%s,%s,%s,%s)',
                               (first, last, address, phone, password_hash))
                cursor.execute('INSERT INTO carts(customer_id) VALUES(%s)', (cursor.lastrowid,))
        except err.IntegrityError as error:
            if error.args[0] != 1062 or not query('SELECT user_id FROM users WHERE email=%s', (address,), one=True):
                raise
            return render_template('form.html', **form,
                                   error='An account already exists with this email address.', error_field='email',
                                   duplicate_email=True,
                                   record=dict(first_name=first, last_name=last, email=address, phone=phone)), 409
        flash('Account created. Sign in to start shopping.')
        return redirect(url_for('auth.login'))
    return render_template('form.html', **form)


@auth.route('/login', methods=['GET', 'POST'])
def login():
    return sign_in('CUSTOMER', 'Sign in', 'shop.home')


@auth.route('/admin/login', methods=['GET', 'POST'])
def admin_login():
    return sign_in('ADMIN', 'Admin sign in', 'admin.dashboard')


@auth.route('/supplier/login', methods=['GET', 'POST'])
def supplier_login():
    return sign_in('SUPPLIER', 'Supplier sign in', 'supplier.portal')


def sign_in(role, title, destination):
    template = 'form.html' if role == 'CUSTOMER' else 'staff_sign_in.html'
    form = dict(title=title, fields=PROFILE[2:3] + PASSWORD, login=True, role=role)
    if request.method == 'POST':
        try:
            address = email()
        except Invalid:
            return render_template(template, **form, login_email=request.form.get('email',''),
                                   error='Enter a complete email address.', record={'email':request.form.get('email','')} if role=='CUSTOMER' else None),422
        user = query('SELECT user_id, password_hash FROM users WHERE email=%s AND role=%s',
                     (address, role), one=True)
        password = request.form.get('password', '')
        if not user or len(password) > 128 or not check_password_hash(user['password_hash'], password):
            return render_template(template, **form, login_email=address,
                                   error='Email or password is incorrect.', record={'email': address} if role=='CUSTOMER' else None), 401
        session.clear()
        session['user_id'] = user['user_id']
        session['auth_stamp'] = password_stamp(user['password_hash'])
        return redirect(url_for(destination))
    return render_template(template, **form)


@auth.post('/logout')
@require()
def logout():
    endpoints = {'ADMIN': 'auth.admin_login', 'SUPPLIER': 'auth.supplier_login'}
    destination = endpoints.get(g.user['role'], 'shop.home')
    session.clear()
    return redirect(url_for(destination))


def profile_values():
    return value('first_name', 50), value('last_name', 50), email(), phone_value()


@auth.route('/account', methods=['GET', 'POST'])
@require()
def profile():
    if request.method == 'POST':
        form_context(title='Your account', fields=PROFILE)
        with transaction() as cursor:
            cursor.execute('UPDATE users SET first_name=%s,last_name=%s,email=%s,phone=%s WHERE user_id=%s',
                           (*profile_values(), g.user['user_id']))
        flash('Profile saved.')
        return redirect(url_for('auth.profile'))
    return render_template('form.html', title='Your account', fields=PROFILE, record=g.user)


# Storefront, cart, and checkout

shop = Blueprint('shop', __name__)
PRODUCTS = 'SELECT p.*, category_name, b.brand_name FROM products p JOIN categories USING(category_id) LEFT JOIN brands b USING(brand_id)'
PUBLIC_PRODUCT = "p.is_active=1 AND p.approval_status='APPROVED' AND p.is_archived=0"

def product_name_key(name):
    return re.sub(r'[^\w]+','',name.casefold())

def product_sku(name):
    slug=re.sub(r'[^A-Z0-9]+','-',name.upper()).strip('-')[:42]
    return 'PLAY-'+slug+'-'+hashlib.sha256(re.sub(r'[^\w]+','',name.casefold()).encode()).hexdigest()[:8].upper()
CART_LINES = """
SELECT p.*, i.quantity FROM cart_items i JOIN products p USING(product_id)
WHERE i.cart_id=%s ORDER BY p.product_id
"""


@shop.get('/')
def landing():
    return home()


@shop.get('/shop')
def home():
    filters, args = [PUBLIC_PRODUCT], []
    filter_error = None
    name = request.args.get('q', '').strip()[:100]
    if name:
        filters.append("(p.product_name LIKE %s OR p.arabic_name LIKE %s OR b.brand_name LIKE %s OR p.sku LIKE %s)")
        args.extend([f'%{name}%']*4)
    for field, clause, ceiling, money in (
        ('category', '(p.category_id=%s OR EXISTS(SELECT 1 FROM product_categories pc WHERE pc.product_id=p.product_id AND pc.category_id=%s))', 2147483647, False),
        ('min_price', 'p.price >= %s', Decimal('99999999.99'), True),
        ('max_price', 'p.price <= %s', Decimal('99999999.99'), True),
        ('players', '%s BETWEEN p.min_players AND p.max_players', 99, False),
        ('age', 'p.min_age <= %s', 99, False),
        ('duration', 'p.play_time <= %s', 9999, False),
    ):
        try:
            entry = number(field, 0 if money else 1, ceiling, money=money, optional=True, source=request.args)
        except Invalid as error:
            filter_error = str(error)
            entry = None
        if entry is not None:
            filters.append(clause)
            args.extend([entry,entry] if field=='category' else [entry])
    if not filter_error:
        minimum=number('min_price',0,Decimal('99999999.99'),money=True,optional=True,source=request.args)
        maximum=number('max_price',0,Decimal('99999999.99'),money=True,optional=True,source=request.args)
        if minimum is not None and maximum is not None and minimum>maximum:
            filter_error='Minimum price must not exceed maximum price.'
    if filter_error:
        filters.append('1=0')
    for field in ('difficulty','game_language'):
        entry=request.args.get(field,'').strip()[:80]
        if entry:
            filters.append('p.'+field+'=%s')
            args.append(entry)
    if request.args.get('available') == '1':
        filters.append('p.stock_quantity > 0 AND p.price > 0')
    order = {'price': 'p.price IS NULL,p.price', 'price_desc':'p.price IS NULL,p.price DESC',
             'name':'p.product_name','new': 'p.product_id DESC',
             'popular': """(SELECT COALESCE(SUM(i.quantity),0)
                FROM order_items i JOIN orders o USING(order_id) JOIN payments pm USING(order_id)
                WHERE i.product_id=p.product_id AND o.order_status='COMPLETED' AND pm.payment_status='PAID') DESC"""
             }.get(request.args.get('sort'), "p.data_origin='MARKET_VERIFIED' DESC,p.product_id DESC")
    landing_page = request.endpoint == 'shop.landing' and not request.args
    where=' WHERE '+' AND '.join(filters)
    total=query('SELECT COUNT(*) n FROM products p JOIN categories USING(category_id) LEFT JOIN brands b USING(brand_id)'+where,args,one=True)['n']
    page=max(1,request.args.get('page',1,type=int) or 1);size=24
    pages=max(1,(total+size-1)//size);page=min(page,pages)
    products=query(PRODUCTS+where+' ORDER BY '+order+',p.product_id LIMIT %s OFFSET %s',(*args,8 if landing_page else size,0 if landing_page else (page-1)*size))
    # Mix photographed titles across collections on the homepage only.
    if landing_page:
        photographed=query("""SELECT * FROM (
            SELECT p.*,c.category_name,b.brand_name,
                   ROW_NUMBER() OVER(PARTITION BY p.category_id ORDER BY p.product_id) AS category_rank
            FROM products p JOIN categories c USING(category_id) LEFT JOIN brands b USING(brand_id)
            WHERE """+PUBLIC_PRODUCT+""" AND p.image_path LIKE %s
        ) AS shelf ORDER BY category_rank,product_id LIMIT 8""", ('market-%',))
        if photographed:
            selected={p['product_id'] for p in photographed}
            products=(photographed+[p for p in products if p['product_id'] not in selected])[:8]
    hero_games=query(PRODUCTS+' WHERE '+PUBLIC_PRODUCT+' AND p.image_path IS NOT NULL ORDER BY p.product_id LIMIT 3') if landing_page else []
    categories=query('SELECT c.*,(SELECT COUNT(DISTINCT p.product_id) FROM products p LEFT JOIN product_categories pc ON p.product_id=pc.product_id WHERE '+PUBLIC_PRODUCT+' AND (p.category_id=c.category_id OR pc.category_id=c.category_id)) AS product_count FROM categories c ORDER BY category_name')
    languages=query("SELECT DISTINCT game_language FROM products p WHERE "+PUBLIC_PRODUCT+" AND game_language IS NOT NULL ORDER BY game_language")
    saved=set()
    if g.user and g.user['role']=='CUSTOMER':
        saved={r['product_id'] for r in query('SELECT product_id FROM customer_wishlist WHERE customer_id=%s',(g.user['user_id'],))}
    return render_template('shop.html', title='Board games for every table' if landing_page else 'Shop all games',
                           products=products, hero_games=hero_games,categories=categories,languages=languages,
                           promotions=query("SELECT code,discount_percent FROM promo_codes pc WHERE is_active=1 AND NOW()>=start_date AND NOW()<end_date AND (total_limit IS NULL OR total_limit>(SELECT COUNT(*) FROM orders o JOIN payments p USING(order_id) WHERE o.promo_id=pc.promo_id AND o.order_status='COMPLETED' AND p.payment_status='PAID'))"),
                           home=landing_page,total=total,page=page,pages=pages,saved=saved,filter_error=filter_error), 422 if filter_error else 200


@shop.get('/product/<int:product_id>')
def product(product_id):
    row = query(PRODUCTS + ' WHERE p.product_id=%s AND '+PUBLIC_PRODUCT, (product_id,), one=True)
    if not row:
        abort(404)
    related=query(PRODUCTS+' WHERE '+PUBLIC_PRODUCT+' AND p.product_id<>%s AND (p.category_id=%s OR EXISTS(SELECT 1 FROM product_categories pc JOIN product_categories rc USING(category_id) WHERE pc.product_id=p.product_id AND rc.product_id=%s)) ORDER BY p.stock_quantity>0 DESC,p.product_id DESC LIMIT 4',(product_id,row['category_id'],product_id))
    saved=bool(g.user and g.user['role']=='CUSTOMER' and query('SELECT 1 FROM customer_wishlist WHERE customer_id=%s AND product_id=%s',(g.user['user_id'],product_id),one=True))
    tags=query('SELECT category_name FROM product_categories JOIN categories USING(category_id) WHERE product_id=%s ORDER BY category_name',(product_id,))
    return render_template('product.html', title=row['product_name'], product=row, related=related,saved=saved,tags=tags)


@shop.route('/wishlist',methods=['GET','POST'])
@require('CUSTOMER')
def wishlist():
    if request.method=='POST':
        pid=number('product_id',1,2147483647)
        action=request.form.get('action')
        with transaction() as c:
            if action=='remove':
                c.execute('DELETE FROM customer_wishlist WHERE customer_id=%s AND product_id=%s',(g.user['user_id'],pid))
            elif action=='add':
                c.execute('SELECT 1 FROM products p WHERE p.product_id=%s AND '+PUBLIC_PRODUCT,(pid,))
                if not c.fetchone():abort(404)
                c.execute('INSERT IGNORE INTO customer_wishlist(customer_id,product_id) VALUES(%s,%s)',(g.user['user_id'],pid))
            else:raise Invalid('Select a wishlist action.')
        flash('Wishlist updated.')
        if request.form.get('return_to')=='product':return redirect(url_for('shop.product',product_id=pid))
        return redirect(url_for('shop.wishlist'))
    rows=query(PRODUCTS+' JOIN customer_wishlist w USING(product_id) WHERE w.customer_id=%s AND '+PUBLIC_PRODUCT+' ORDER BY w.created_at DESC',(g.user['user_id'],))
    return render_template('wishlist.html',title='Your wishlist',products=rows)



def lock_cart(cursor, customer_id):
    cursor.execute('SELECT cart_id FROM carts WHERE customer_id=%s FOR UPDATE', (customer_id,))
    cart = cursor.fetchone()
    if not cart:
        raise Invalid('Your account has no shopping cart.')
    return cart['cart_id']


@shop.route('/cart', methods=['GET', 'POST'])
@require('CUSTOMER')
def cart():
    with transaction() as cursor:
        cart_id = lock_cart(cursor, g.user['user_id'])
        if request.method == 'POST':
            product_id = number('product_id', 1, 2147483647)
            action = request.form.get('action')
            if action == 'remove':
                cursor.execute('DELETE FROM cart_items WHERE cart_id=%s AND product_id=%s', (cart_id, product_id))
            else:
                quantity = number('quantity', 1, 2147483647)
                if action == 'add':
                    cursor.execute('SELECT quantity FROM cart_items WHERE cart_id=%s AND product_id=%s', (cart_id, product_id))
                    existing = cursor.fetchone()
                    quantity += existing['quantity'] if existing else 0
                elif action != 'update':
                    raise Invalid('Choose a valid cart action.')
                cursor.execute('SELECT stock_quantity,is_active,approval_status,is_archived,price FROM products WHERE product_id=%s FOR UPDATE', (product_id,))
                product = cursor.fetchone()
                if not product or not product['is_active'] or product['approval_status']!='APPROVED' or product['is_archived'] or not product['price'] or quantity > product['stock_quantity']:
                    raise Invalid('This quantity is no longer available.')
                cursor.execute("""
                    INSERT INTO cart_items(cart_id,product_id,quantity) VALUES(%s,%s,%s)
                    ON DUPLICATE KEY UPDATE quantity=%s
                    """, (cart_id, product_id, quantity, quantity))
            flash('Cart updated.')
            return redirect(url_for('shop.cart'))
        cursor.execute(CART_LINES, (cart_id,))
        items = cursor.fetchall()
    return render_template('cart.html', title='Your cart', items=items, subtotal=subtotal(items), blocked=any(not sellable(i) for i in items))


def sellable(i):
    return bool(i['is_active'] and i['approval_status']=='APPROVED' and not i['is_archived'] and i['price'] and i['quantity']<=i['stock_quantity'])


def subtotal(items):
    return sum((item['quantity'] * (item['price'] or Decimal(0)) for item in items), Decimal(0))


def promo_status(promo):
    now=promo['now_cairo']
    if not promo['is_active']:return 'Inactive'
    if now<promo['start_date']:return 'Scheduled'
    if now>=promo['end_date']:return 'Expired'
    return 'Active'


def checkout_totals(cursor, items, code, customer_id):
    promo = None
    if code:
        # A code may have multiple periods; select the currently valid one first.
        # Otherwise report the upcoming or most recent expired campaign.
        cursor.execute("""SELECT *, NOW() AS now_cairo FROM promo_codes WHERE code=%s
            ORDER BY CASE WHEN NOW()>=start_date AND NOW()<end_date THEN 0
                          WHEN NOW()<start_date THEN 1 ELSE 2 END,
                     CASE WHEN NOW()<start_date THEN start_date END ASC,
                     end_date DESC,promo_id DESC FOR UPDATE""", (code,))
        promo = cursor.fetchone()
        if not promo:
            raise Invalid('This promo code is unavailable.', 'promo_code')
        state=promo_status(promo)
        if state!='Active':
            raise Invalid('This promo code is '+state.lower()+'.', 'promo_code')
        cursor.execute("""SELECT o.customer_id FROM orders o JOIN payments p USING(order_id)
            WHERE o.promo_id=%s AND o.order_status='COMPLETED' AND p.payment_status='PAID' FOR SHARE""",(promo['promo_id'],))
        uses=cursor.fetchall()
        if promo['total_limit'] is not None and len(uses)>=promo['total_limit']:
            raise Invalid('This promo code has reached its total redemption limit.', 'promo_code')
        if promo['customer_limit'] is not None and sum(r['customer_id']==customer_id for r in uses)>=promo['customer_limit']:
            raise Invalid('You have reached the redemption limit for this promo code.', 'promo_code')
    gross = subtotal(items)
    percent = promo['discount_percent'] if promo else Decimal(0)
    total = (gross * (100 - percent) / 100).quantize(Decimal('.01'), rounding=ROUND_HALF_UP)
    return promo, gross, percent, total


def complete_order(cursor, customer_id, cart_id, shipping, items, promo, percent, total):
    cursor.execute('INSERT INTO orders(customer_id,shipping_address,promo_id,applied_code,applied_discount_percent) VALUES(%s,%s,%s,%s,%s)',
                   (customer_id, shipping, promo['promo_id'] if promo else None, promo['code'] if promo else None, percent))
    order_id = cursor.lastrowid
    for item in items:
        cursor.execute('INSERT INTO order_items VALUES(%s,%s,%s,%s,%s)',
                       (order_id, item['product_id'], item['quantity'], item['price'], item['product_name']))
        cursor.execute('UPDATE products SET stock_quantity=stock_quantity-%s WHERE product_id=%s',
                       (item['quantity'], item['product_id']))
    cursor.execute('INSERT INTO payments(order_id,amount) VALUES(%s,%s)', (order_id, total))
    cursor.execute('DELETE FROM cart_items WHERE cart_id=%s', (cart_id,))
    return order_id


@shop.route('/checkout', methods=['GET', 'POST'])
@require('CUSTOMER')
def checkout():
    customer_id = g.user['user_id']
    shipping = code = None
    error = error_field = None
    blocked = False
    with transaction() as cursor:
        cart_id = lock_cart(cursor, customer_id)
        cursor.execute(CART_LINES + (' FOR UPDATE' if request.method == 'POST' else ''), (cart_id,))
        items = cursor.fetchall()
        if not items:
            raise Invalid('Add a product before checking out.')
        blocked = any(not sellable(i) for i in items)
        if blocked:
            error='Some cart items are unavailable. Update your cart before placing an order.'
        if request.method == 'POST':
            shipping=request.form.get('shipping_address','')
            code=request.form.get('promo_code','')
        promo=None
        gross=subtotal(items)
        percent=Decimal(0)
        total=gross.quantize(Decimal('.01'))
        if not blocked:
            try:
                if request.method=='POST':
                    shipping=value('shipping_address',255)
                    code=value('promo_code',30,optional=True)
                promo,gross,percent,total=checkout_totals(cursor,items,code,customer_id)
                if request.method=='POST' and request.form.get('action')=='pay':
                    if request.form.get('reviewed_total')!=str(total) or request.form.get('reviewed_code','')!=(code or '') or ('reviewed_promo_id' in request.form and request.form['reviewed_promo_id'] != (str(promo['promo_id']) if promo else '')):
                        raise Invalid('The price or promotion changed. Review the updated total before placing your order.')
                    order_id=complete_order(cursor,customer_id,cart_id,shipping,items,promo,percent,total)
                    return redirect(url_for('shop.confirmation',order_id=order_id))
            except Invalid as exc:
                error,error_field=str(exc),exc.field
        return render_template('checkout.html',title='Checkout',items=items,subtotal=gross,
                               discount=gross-total,percent=percent,total=total,shipping=shipping,code=code,
                               checkout_error=error,error_field=error_field,blocked=blocked,
                               promo_invalid=error_field=='promo_code',reviewed_promo_id=promo['promo_id'] if promo else ''),422 if error else 200


@shop.get('/orders')
@require('CUSTOMER')
def orders():
    rows = query("""
        SELECT o.order_id,o.order_date,o.order_status,p.payment_status,p.amount
        FROM orders o LEFT JOIN payments p USING(order_id)
        WHERE o.customer_id=%s ORDER BY o.order_date DESC,o.order_id DESC
        """, (g.user['user_id'],))
    return render_template('orders.html', title='Order history', orders=rows)


@shop.get('/orders/<int:order_id>')
@require('CUSTOMER')
def order(order_id):
    return order_page(order_id, False)


@shop.get('/orders/<int:order_id>/confirmation')
@require('CUSTOMER')
def confirmation(order_id):
    return order_page(order_id, True)


def order_page(order_id, confirmed):
    row = query("""
        SELECT o.*,p.amount,p.payment_method,p.payment_date,p.payment_status
        FROM orders o LEFT JOIN payments p USING(order_id)
        WHERE o.order_id=%s AND o.customer_id=%s
        """, (order_id, g.user['user_id']), one=True)
    if not row or (confirmed and (row['order_status'] != 'COMPLETED' or row['payment_status'] != 'PAID')):
        abort(404)
    items = query('SELECT *,unit_price AS price FROM order_items WHERE order_id=%s ORDER BY product_id', (order_id,))
    return render_template('order.html', title='Order confirmed' if confirmed else f'Order #{order_id}',
                           order=row, items=items, subtotal=subtotal(items))


# Administration and reports

admin = Blueprint('admin', __name__, url_prefix='/admin')
OPTIONS = ('active', 'inactive')
PRODUCT_FIELDS = [
    ('product_name','Name','text',100), ('description','Description','textarea',3000),
    ('price','Store price (EGP; blank if unverified)','decimal',Decimal('99999999.99'),True), ('reorder_level','Reorder threshold','number',2147483647),
    ('min_players','Minimum players','positive',99,True), ('max_players','Maximum players','positive',99,True),
    ('min_age','Minimum age','positive',99,True), ('play_time','Minutes','positive',9999,True),
    ('image_path','Authorized local image filename (optional)','text',255,True), ('is_active','Status','select',[(1,'Active'),(0,'Inactive')]),
    ('arabic_name','Arabic name','text',150,True),('subcategory','Subcategory','text',100,True),
    ('short_description','Short description','textarea',500,True),('gameplay_instructions','Gameplay instructions','textarea',3000,True),
    ('difficulty','Difficulty','choice',[('Easy','Easy'),('Medium','Medium'),('Hard','Hard')],True),
    ('game_language','Game language','text',80,True),('source_url','Exact product source URL','url',1000,True),
    ('source_note','Research / verification notes','textarea',3000,True),
    ('approval_status','Approval status','choice',[('APPROVED','Approved'),('PENDING','Pending review'),('REJECTED','Rejected')],True),
    ('is_archived','Archive status','select',[(0,'Not archived'),(1,'Archived')],True),
]
SUPPLIER_FIELDS = [('supplier_name','Name','text',100),('email','Email','email',100,True),
                   ('phone','Phone','tel',20,True),('address','Address','text',255,True)]
PROMO_FIELDS = [('code','Code','text',30),('discount_percent','Discount (%)','percent',100),
                ('start_date','Starts (Cairo time)','datetime-local',None),('end_date','Ends (Cairo time)','datetime-local',None),
                ('total_limit','Total redemption limit (optional)','positive',2147483647,True),
                ('customer_limit','Per-customer redemption limit (optional)','positive',2147483647,True),
                ('is_active','Status','select',[(1,'Active'),(0,'Inactive')])]
PAID_SALE = "o.order_status='COMPLETED' AND p.payment_status='PAID'"
REPORTS = {
    'sales': ('Sales', f"""
       SELECT DATE(order_date) AS Sale_day,COUNT(*) AS Orders,SUM(amount) AS Revenue_EGP,
              AVG(amount) AS Average_EGP,MIN(amount) AS Smallest_EGP,MAX(amount) AS Largest_EGP
       FROM orders o JOIN payments p USING(order_id) WHERE {PAID_SALE}
       GROUP BY DATE(order_date) ORDER BY Sale_day DESC"""),
    'customers': ('Top customers', f"""
       SELECT u.user_id AS Customer_ID,CONCAT(u.first_name,' ',u.last_name) AS Customer,
              COUNT(*) AS Orders,SUM(p.amount) AS Total_EGP
       FROM users u JOIN orders o ON o.customer_id=u.user_id JOIN payments p USING(order_id)
       WHERE {PAID_SALE}
       GROUP BY u.user_id,u.first_name,u.last_name ORDER BY Total_EGP DESC,Customer_ID LIMIT 10"""),
    'products': ('Best sellers', f"""
       SELECT game.product_name AS Product,SUM(i.quantity) AS Units
       FROM products game JOIN order_items i USING(product_id)
       JOIN orders o USING(order_id) JOIN payments p USING(order_id)
       WHERE {PAID_SALE}
       GROUP BY game.product_id,game.product_name ORDER BY Units DESC,game.product_id LIMIT 10"""),
    'pending': ('Pending supplier orders', """
       SELECT o.supplier_order_id AS Order_ID,s.supplier_name AS Supplier,o.order_date AS Ordered,
              COUNT(i.product_id) AS Line_count,COALESCE(SUM(i.quantity),0) AS Units
       FROM supplier_orders o JOIN suppliers s USING(supplier_id) LEFT JOIN supplier_order_items i USING(supplier_order_id)
       WHERE o.status='PENDING' GROUP BY o.supplier_order_id,s.supplier_name,o.order_date ORDER BY Ordered"""),
    'promos': ('Promo code usage', f"""
       SELECT promo.promo_id AS Campaign_ID,promo.code AS Current_code,promo.start_date AS Starts,promo.end_date AS Ends,
              sale.applied_code AS Code_at_sale,COUNT(sale.order_id) AS Uses,
              COALESCE(SUM(sale.amount),0) AS Paid_EGP
       FROM promo_codes promo LEFT JOIN (
           SELECT o.promo_id,o.applied_code,o.order_id,p.amount
           FROM orders o JOIN payments p USING(order_id) WHERE {PAID_SALE}
       ) sale USING(promo_id)
       GROUP BY promo.promo_id,promo.code,promo.start_date,promo.end_date,sale.applied_code ORDER BY Uses DESC,Current_code,Starts DESC"""),
}


def table(title, rows, **context):
    return render_template('admin/table.html', title=title, rows=rows, **context)


@admin.get('/workspace')
@require('ADMIN')
def owner_workspace():
    return redirect(url_for('admin.dashboard'))


@admin.get('/')
@require('ADMIN')
def dashboard():
    stats = query(f"""
      SELECT (SELECT COUNT(*) FROM products) AS Products,
             (SELECT COUNT(*) FROM products WHERE approval_status='PENDING') AS Pending_review,
             (SELECT COUNT(*) FROM products WHERE stock_quantity<=reorder_level) AS Needs_reorder,
             (SELECT COUNT(*) FROM supplier_orders WHERE status='PENDING') AS Pending_deliveries,
             (SELECT COALESCE(SUM(p.amount),0) FROM orders o JOIN payments p USING(order_id)
              WHERE {PAID_SALE}) AS Sales_EGP
      """, one=True)
    orders = query("""
      SELECT o.order_id, o.order_date, o.order_status, u.first_name, u.last_name, p.amount, p.payment_status
      FROM orders o
      JOIN users u ON u.user_id = o.customer_id
      LEFT JOIN payments p ON p.order_id = o.order_id
      ORDER BY o.order_id ASC
      """)
    category_counts=query("""SELECT c.category_name,COUNT(DISTINCT p.product_id) AS n
        FROM categories c JOIN products p ON p.category_id=c.category_id
        OR EXISTS(SELECT 1 FROM product_categories pc WHERE pc.product_id=p.product_id AND pc.category_id=c.category_id)
        GROUP BY c.category_id,c.category_name ORDER BY n DESC,c.category_name""")
    inventory_counts=query("SELECT CASE WHEN is_archived THEN 'Archived' WHEN approval_status<>'APPROVED' THEN 'Review' WHEN stock_quantity=0 THEN 'Out of stock' WHEN stock_quantity<=reorder_level THEN 'Low stock' ELSE 'In stock' END AS state,COUNT(*) n FROM products GROUP BY state")
    # Reports share the same paid-sale definition as the existing sales total.
    sales_days=list(reversed(query(REPORTS['sales'][1])[:7]))
    sales_max=max((r['Revenue_EGP'] for r in sales_days), default=0) or 1
    return render_template('admin/dashboard.html', title='Store dashboard', stats=stats,
                           reports=REPORTS, orders=orders,category_counts=category_counts,inventory_counts=inventory_counts,
                           sales_days=sales_days,sales_max=sales_max)


@admin.get('/products')
@require('ADMIN')
def products():
    name = request.args.get('q', '')[:100].strip()
    review=request.args.get('review','')
    if review not in ('APPROVED','PENDING','REJECTED'):review=''
    rows = query("""
        SELECT p.product_id AS ID,p.sku AS SKU, product_name AS Product,p.arabic_name AS Arabic, category_name AS Category,
               (SELECT GROUP_CONCAT(s.supplier_name ORDER BY s.supplier_name SEPARATOR ', ')
                FROM product_suppliers ps JOIN suppliers s USING(supplier_id)
                WHERE ps.product_id=p.product_id) AS Suppliers,
               price AS Price_EGP, stock_quantity AS Stock, p.image_path AS _image_path,
               approval_status AS Review,data_origin AS Source,CASE WHEN is_archived THEN 'Archived' WHEN is_active THEN 'Active' ELSE 'Inactive' END AS Listing
        FROM products p JOIN categories USING(category_id)
        WHERE (product_name LIKE %s OR p.arabic_name LIKE %s OR p.sku LIKE %s) AND (%s='' OR p.approval_status=%s) ORDER BY product_name, p.product_id
        """, (f'%{name}%',)*3+(review,review))
    return table('Products', rows, search=True, create=url_for('admin.product_form'),
                 edit='admin.product_form',review_filter=True,secondary=(url_for('admin.brands'),'Manage brands'))


@admin.get('/inventory')
@require('ADMIN')
def inventory():
    name = request.args.get('q', '')[:100].strip()
    states = {'': 'All stock states', 'out': 'Out of stock', 'low': 'Low stock',
              'available': 'Available'}
    level = request.args.get('level', '')
    if level not in states:
        level = ''
    rows = query("""
        SELECT product_id, product_name, stock_quantity, reorder_level, is_active, image_path,
               CASE WHEN stock_quantity=0 THEN 'out'
                    WHEN stock_quantity<=reorder_level THEN 'low' ELSE 'available' END AS state
        FROM products WHERE product_name LIKE %s
        ORDER BY stock_quantity, product_name, product_id
        """, (f'%{name}%',))
    counts = {key: sum(row['state'] == key for row in rows) for key in states if key}
    counts[''] = len(rows)
    suppliers = {}
    for entry in query("""
        SELECT ps.product_id, s.supplier_id, s.supplier_name
        FROM product_suppliers ps JOIN suppliers s USING(supplier_id)
        JOIN products p USING(product_id)
        WHERE ps.is_available=TRUE AND p.is_active=TRUE AND p.approval_status='APPROVED' AND p.is_archived=0 AND p.price>0 AND p.product_name LIKE %s
        ORDER BY s.supplier_name
        """, (f'%{name}%',)):
        suppliers.setdefault(entry['product_id'], []).append(entry)
    return render_template('admin/inventory.html', title='Inventory', q=name, level=level,
                           states=states, counts=counts, suppliers=suppliers,
                           rows=[r for r in rows if not level or r['state'] == level])


@admin.route('/inventory/<int:record_id>/adjust',methods=['GET','POST'])
@require('ADMIN')
def adjust_stock(record_id):
    product=query('SELECT * FROM products WHERE product_id=%s',(record_id,),one=True)
    if not product:abort(404)
    fields=[('expected_stock','Current quantity','number',2147483647),('target_stock','Target quantity','number',2147483647),('reason','Reason for reduction','textarea',255,True)]
    title='Adjust stock · '+product['product_name']
    if request.method=='POST':
        form_context(title=title,fields=fields)
        expected=number('expected_stock',0,2147483647);target=number('target_stock',0,2147483647)
        with transaction() as cursor:
            cursor.execute('SELECT stock_quantity FROM products WHERE product_id=%s FOR UPDATE',(record_id,))
            current=cursor.fetchone()['stock_quantity']
            if current!=expected:
                return render_template('form.html',title=title,fields=fields,record={'expected_stock':current,'target_stock':target,'reason':request.form.get('reason')},error='Stock changed since you opened this form. Review the current quantity.',error_field='target_stock'),422
            if target>current:
                suppliers=query('SELECT s.* FROM product_suppliers ps JOIN suppliers s USING(supplier_id) WHERE ps.product_id=%s AND ps.is_available=1',(record_id,))
                return render_template('admin/stock_increase.html',title='Request more stock',product=product,suppliers=suppliers,quantity=target-current),422
            if target<current:
                reason=value('reason',255,optional=True)
                if not reason:raise Invalid('A reason is required when reducing stock.','reason')
                if request.form.get('confirm_adjustment')!='1':raise Invalid('Confirm the stock reduction before saving.', 'confirm_adjustment')
                cursor.execute('UPDATE products SET stock_quantity=%s WHERE product_id=%s',(target,record_id))
                cursor.execute('INSERT INTO stock_adjustments(product_id,admin_id,old_quantity,new_quantity,reason) VALUES(%s,%s,%s,%s,%s)',(record_id,g.user['user_id'],current,target,reason))
        flash('Stock adjustment saved.' if target<current else 'No stock change needed.')
        return redirect(url_for('admin.inventory'))
    return render_template('form.html',title=title,fields=fields,record={'expected_stock':product['stock_quantity'],'target_stock':product['stock_quantity']})


@admin.get('/inventory/<int:record_id>/movements')
@require('ADMIN')
def stock_movements(record_id):
    product = query('SELECT product_name FROM products WHERE product_id=%s', (record_id,), one=True)
    if not product:
        abort(404)
    rows = query(f"""
        SELECT so.received_date AS Event_date, 'Supplier receipt' AS Movement,
               so.supplier_order_id AS Order_ID, i.quantity AS Units,NULL AS Old_quantity,NULL AS New_quantity,NULL AS Reason,NULL AS Adjusted_by
        FROM supplier_orders so JOIN supplier_order_items i USING(supplier_order_id)
        WHERE i.product_id=%s AND so.received_date IS NOT NULL
        UNION ALL
        SELECT o.order_date, 'Customer sale', o.order_id, -i.quantity,NULL,NULL,NULL,NULL
        FROM orders o JOIN order_items i USING(order_id) JOIN payments p USING(order_id)
        WHERE i.product_id=%s AND {PAID_SALE}
        UNION ALL
        SELECT a.created_at,'Manual reduction',a.adjustment_id,a.new_quantity-a.old_quantity,a.old_quantity,a.new_quantity,a.reason,CONCAT(u.first_name,' ',u.last_name)
        FROM stock_adjustments a JOIN users u ON u.user_id=a.admin_id WHERE a.product_id=%s
        ORDER BY Event_date DESC, Movement, Order_ID DESC
        """, (record_id, record_id, record_id))
    for row in rows:
        row['Units'] = f"{row['Units']:+d}"
    return table('Stock movements · ' + product['product_name'], rows,
                 secondary=(url_for('admin.inventory', q=request.args.get('q', '')[:100],
                                    level=request.args.get('level', '')), 'Back to inventory'))


def select_fields():
    return [('category_id','Category','select',[(r['category_id'],r['category_name']) for r in query('SELECT * FROM categories ORDER BY category_name')]),
            ('supplier_ids','Suppliers','multiselect',[(r['supplier_id'],r['supplier_name']) for r in query('SELECT * FROM suppliers ORDER BY supplier_name')],True),
            ('additional_categories','Additional categories','multiselect',[(r['category_id'],r['category_name']) for r in query('SELECT * FROM categories ORDER BY category_name')],True),
            ('brand_id','Brand','select',[(0,'Unverified / none')]+[(r['brand_id'],r['brand_name']) for r in query('SELECT * FROM brands ORDER BY brand_name')],True)]


def save_product_suppliers(cursor, product_id, selected):
    cursor.execute('SELECT supplier_id FROM product_suppliers WHERE product_id=%s FOR UPDATE', (product_id,))
    existing = {row['supplier_id'] for row in cursor.fetchall()}
    removed = sorted(existing - selected)
    if removed:
        cursor.execute("""
            SELECT o.supplier_id FROM supplier_order_items i JOIN supplier_orders o USING(supplier_order_id)
            WHERE i.product_id=%s AND o.status='PENDING'
            """, (product_id,))
        if any(row['supplier_id'] in removed for row in cursor.fetchall()):
            raise Invalid('Receive pending supplier orders before removing their supplier.')
        cursor.executemany('DELETE FROM product_suppliers WHERE product_id=%s AND supplier_id=%s',
                           [(product_id, supplier_id) for supplier_id in removed])
    added = sorted(selected - existing)
    if added:
        cursor.executemany('INSERT INTO product_suppliers(product_id,supplier_id) VALUES(%s,%s)',
                           [(product_id, supplier_id) for supplier_id in added])


def date_value(name):
    try:
        parsed = datetime.fromisoformat(value(name, 30))
        if parsed.tzinfo is not None:
            raise ValueError('Use Cairo local time')
        return parsed
    except ValueError:
        raise Invalid('Enter a valid Cairo local date and time without a timezone offset.', name) from None


def edit_record(table_name, key, record_id, fields, title, endpoint):
    # Identifiers come exclusively from the route's fixed field definitions.
    record = query(f'SELECT * FROM {table_name} WHERE {key}=%s', (record_id,), one=True) if record_id else {}
    if record is None:
        abort(404)
    if request.method == 'GET':
        if table_name == 'products':
            record['supplier_ids'] = [r['supplier_id'] for r in query(
                'SELECT supplier_id FROM product_suppliers WHERE product_id=%s', (record_id,))]
        if table_name=='products':
            record['additional_categories']=[r['category_id'] for r in query('SELECT category_id FROM product_categories WHERE product_id=%s',(record_id,))]
            record['brand_id']=record.get('brand_id') or 0
            record.setdefault('approval_status','APPROVED')
            record.setdefault('is_archived',0)
        return render_template('form.html', title=title, fields=fields, record=record)
    form_context(title=title, fields=fields)
    payload = {}
    for name, label, kind, limit, *option in fields:
        optional = bool(option and option[0])
        if kind == 'multiselect':
            selected = set(request.form.getlist(name))
            choices = {str(key): key for key, _ in limit}
            if (not selected and not optional) or not selected.issubset(choices):
                raise Invalid(f'Select at least one valid option for {label.lower()}.')
            entry = {choices[key] for key in selected}
        elif kind == 'select':
            entry = number(name, 0, 2147483647,optional=optional)
            if entry is not None and entry not in {pair[0] for pair in limit}:
                raise Invalid(f'Select a valid {label.lower()}.')
        elif kind=='choice':
            entry=value(name,80,optional=optional)
            if entry is not None and entry not in {pair[0] for pair in limit}:raise Invalid(f'Select a valid {label.lower()}.')
        elif kind in ('number','positive','decimal','percent'):
            entry = number(name, .01 if kind in ('percent','decimal') else int(kind == 'positive'), limit,
                           money=kind in ('decimal','percent'), optional=optional)
        elif kind == 'email':
            entry = email(name, optional=optional)
        elif kind == 'tel':
            entry = phone_value(name, optional=optional)
        elif kind == 'datetime-local':
            entry = date_value(name)
        else:
            entry = value(name, limit, optional=optional)
        # Older clients may omit newly added optional metadata; preserve it on edit.
        if table_name=='products' and name in {'arabic_name','subcategory','short_description','gameplay_instructions','difficulty','game_language','source_url','source_note','approval_status','is_archived','additional_categories','brand_id'} and name not in request.form and request.form.get('catalog_form')!='1':
            continue
        payload[name] = entry
    if table_name == 'products':
        if payload.get('price') is not None and payload['price']<=0:raise Invalid('Store price must be greater than zero, or blank when unknown.')
        if payload.get('source_url') and not re.fullmatch(r'https://[^\s]+',payload['source_url']):raise Invalid('Use an HTTPS product source URL.')
        if 'brand_id' in payload:payload['brand_id']=payload['brand_id'] or None
        review=payload.get('approval_status') or record.get('approval_status','APPROVED')
        archived=payload.get('is_archived') if payload.get('is_archived') is not None else record.get('is_archived',0)
        payload['approval_status']=review;payload['is_archived']=archived
        if review!='APPROVED' or archived:payload['is_active']=0
        if not record_id:payload['sku']=product_sku(payload['product_name']);payload['data_origin']='ADMIN_ENTERED'
        minimum, maximum = payload['min_players'], payload['max_players']
        if (minimum is None) != (maximum is None) or minimum is not None and minimum > maximum:
            raise Invalid('Enter both player counts with minimum at most maximum, or leave both blank.', 'max_players')
        if payload['image_path'] and not re.fullmatch(r'[A-Za-z0-9_-]+\.(?:jpg|jpeg|png|webp)', payload['image_path']):
            raise Invalid('Use a local JPG, PNG or WebP filename.', 'image_path')
        if payload['image_path'] and not (Path(app.static_folder)/'images/products'/payload['image_path']).is_file():
            raise Invalid('This image file does not exist in the product images folder.', 'image_path')
    if table_name == 'promo_codes':
        payload['code'] = payload['code'].upper()
        if not re.fullmatch(r'[A-Z0-9_-]+', payload['code']):
            raise Invalid('Use letters, digits, underscores or hyphens (up to 30 characters).', 'code')
        if payload['start_date'] >= payload['end_date']:
            raise Invalid('End time must be strictly later than start time.', 'end_date')
        if payload['total_limit'] and payload['customer_limit'] and payload['customer_limit']>payload['total_limit']:
            raise Invalid('Per-customer limit cannot exceed total limit.', 'customer_limit')
    supplier_ids = payload.pop('supplier_ids', None)
    additional_categories=payload.pop('additional_categories',None)
    keys = list(payload)
    with transaction() as cursor:
        unique_field={'categories':'category_name'}.get(table_name)
        if unique_field:
            cursor.execute(f'SELECT {key} FROM {table_name} WHERE {unique_field}=%s AND {key}<>%s FOR UPDATE',(payload[unique_field],record_id or 0))
            if cursor.fetchone():
                raise Invalid('A category with this name already exists.',unique_field)
        if table_name=='promo_codes':
            # Serialize all campaign writes, then use a locking read to see the
            # most recently committed intervals even in a concurrent request.
            cursor.execute('SELECT lock_id FROM promo_campaign_write_lock WHERE lock_id=1 FOR UPDATE')
            if not cursor.fetchone():
                raise RuntimeError('Promo campaign write lock is missing.')
            cursor.execute("""SELECT start_date,end_date FROM promo_codes
                WHERE code=%s AND promo_id<>%s AND start_date<%s AND end_date>%s
                ORDER BY start_date FOR UPDATE""",
                (payload['code'],record_id or 0,payload['end_date'],payload['start_date']))
            conflict=cursor.fetchone()
            if conflict:
                raise Invalid('This promo code already exists for an overlapping date period '
                    f"({conflict['start_date']:%d %b %Y %H:%M} – {conflict['end_date']:%d %b %Y %H:%M}, Cairo time). "
                    'Choose dates outside that period.', 'code')
        if table_name=='products':
            cursor.execute('SELECT product_id,product_name FROM products WHERE product_id<>%s',(record_id or 0,))
            if any(product_name_key(r['product_name'])==product_name_key(payload['product_name']) for r in cursor.fetchall()):
                raise Invalid('A product with this name already exists. Edit that product instead.')
        if record_id:
            cursor.execute(f'SELECT * FROM {table_name} WHERE {key}=%s FOR UPDATE', (record_id,))
            current = cursor.fetchone()
            if not current:
                abort(404)
            cursor.execute(f'UPDATE {table_name} SET ' + ','.join(k + '=%s' for k in keys) + f' WHERE {key}=%s',
                           (*payload.values(), record_id))
        else:
            cursor.execute(f'INSERT INTO {table_name} (' + ','.join(keys) + ') VALUES (' + ','.join(['%s']*len(keys)) + ')',
                           tuple(payload.values()))
            record_id = cursor.lastrowid
        if supplier_ids is not None:
            save_product_suppliers(cursor, record_id, supplier_ids)
        if table_name=='products':
            if additional_categories is not None:
                cursor.execute('DELETE FROM product_categories WHERE product_id=%s',(record_id,))
                ids=set(additional_categories)|{payload['category_id']}
                cursor.executemany('INSERT INTO product_categories(product_id,category_id) VALUES(%s,%s)',[(record_id,cid) for cid in ids])
            else:cursor.execute('INSERT IGNORE INTO product_categories(product_id,category_id) VALUES(%s,%s)',(record_id,payload['category_id']))
    flash('Saved successfully.')
    return redirect(url_for(endpoint))


@admin.route('/products/new', methods=['GET','POST'])
@admin.route('/products/<int:record_id>/edit', methods=['GET','POST'])
@require('ADMIN')
def product_form(record_id=None):
    return edit_record('products','product_id',record_id,PRODUCT_FIELDS + select_fields(),
                       'Edit product' if record_id else 'Add product','admin.products')

@admin.get('/brands')
@require('ADMIN')
def brands():
    return table('Brands',query('SELECT brand_id AS ID,brand_name AS Brand FROM brands ORDER BY brand_name'),create=url_for('admin.brand_form'),edit='admin.brand_form')

@admin.route('/brands/new',methods=['GET','POST'])
@admin.route('/brands/<int:record_id>/edit',methods=['GET','POST'])
@require('ADMIN')
def brand_form(record_id=None):
    return edit_record('brands','brand_id',record_id,[('brand_name','Brand name','text',120)],'Edit brand' if record_id else 'Add brand','admin.brands')


@admin.get('/suppliers')
@require('ADMIN')
def suppliers():
    return table('Suppliers', query("""
        SELECT s.supplier_id AS ID,s.supplier_name AS Supplier,s.email AS Email,s.phone AS Phone,
               s.address AS Address,u.email AS Portal_login
        FROM suppliers s LEFT JOIN users u USING(supplier_id) ORDER BY supplier_name
        """), create=url_for('admin.supplier_form'), edit='admin.supplier_form',
                 detail='admin.supplier_account', detail_label='Portal account')


@admin.route('/suppliers/new', methods=['GET','POST'])
@admin.route('/suppliers/<int:record_id>/edit', methods=['GET','POST'])
@require('ADMIN')
def supplier_form(record_id=None):
    return edit_record('suppliers','supplier_id',record_id,SUPPLIER_FIELDS,'Edit supplier' if record_id else 'Add supplier','admin.suppliers')


@admin.route('/suppliers/<int:record_id>/account', methods=['GET', 'POST'])
@require('ADMIN')
def supplier_account(record_id):
    company = query("""
        SELECT s.supplier_name,u.user_id,u.email AS account_email
        FROM suppliers s LEFT JOIN users u USING(supplier_id) WHERE s.supplier_id=%s
        """, (record_id,), one=True)
    if not company:
        abort(404)
    title = f"Portal account for {company['supplier_name']}"
    fields = PROFILE[2:3] + PASSWORD
    if request.method == 'POST':
        form_context(title=title,fields=fields,password_min=8)
        address = email()
        password = request.form.get('password', '')
        if not 8 <= len(password) <= 128:
            raise Invalid('Use a password of 8 to 128 characters.')
        password_hash = generate_password_hash(password)
        if company['user_id']:
            query('UPDATE users SET email=%s,password_hash=%s WHERE user_id=%s AND supplier_id=%s',
                  (address, password_hash, company['user_id'], record_id))
        else:
            query("""
                INSERT INTO users(first_name,last_name,email,password_hash,role,supplier_id)
                VALUES('Supplier',%s,%s,%s,'SUPPLIER',%s)
                """, (company['supplier_name'][:50], address, password_hash, record_id))
        flash('Supplier portal account saved.')
        return redirect(url_for('admin.suppliers'))
    return render_template('form.html', title=title, fields=fields, password_min=8,
                           record={'email': company['account_email']},
                           supplier_access=url_for('admin.supplier_access', record_id=record_id) if company['user_id'] else None)


@admin.route('/suppliers/<int:record_id>/access', methods=['GET', 'POST'])
@require('ADMIN')
def supplier_access(record_id):
    account = query("""
        SELECT u.user_id,u.email,s.supplier_name FROM users u JOIN suppliers s USING(supplier_id)
        WHERE u.supplier_id=%s AND u.role='SUPPLIER'
        """, (record_id,), one=True)
    if not account:
        abort(404)
    companies = query('SELECT supplier_id,supplier_name FROM suppliers WHERE supplier_id<>%s ORDER BY supplier_name',
                      (record_id,))
    if request.method == 'POST':
        allowed = {str(company['supplier_id']): company['supplier_id'] for company in companies}
        requested = request.form.getlist('supplier_ids')
        if any(entry not in allowed for entry in requested):
            raise Invalid('Select existing supplier companies.')
        selected = {allowed[entry] for entry in requested}
        with transaction() as cursor:
            cursor.execute('SELECT user_id FROM users WHERE user_id=%s FOR UPDATE', (account['user_id'],))
            cursor.execute('DELETE FROM supplier_account_access WHERE user_id=%s', (account['user_id'],))
            if selected:
                cursor.executemany('INSERT INTO supplier_account_access(user_id,supplier_id) VALUES(%s,%s)',
                                   [(account['user_id'], company_id) for company_id in sorted(selected)])
        flash('Supplier company access updated.')
        return redirect(url_for('admin.supplier_access', record_id=record_id))
    granted = {entry['supplier_id'] for entry in query(
        'SELECT supplier_id FROM supplier_account_access WHERE user_id=%s', (account['user_id'],))}
    return render_template('admin/supplier_access.html', title='Manage supplier access', account=account,
                           companies=companies, granted=granted)


@admin.get('/categories')
@require('ADMIN')
def categories():
    return table('Categories', query('''SELECT c.category_id AS ID,c.category_name AS Category,(SELECT COUNT(DISTINCT p.product_id) FROM products p LEFT JOIN product_categories pc USING(product_id) WHERE p.category_id=c.category_id OR pc.category_id=c.category_id) AS Products FROM categories c ORDER BY category_name'''),
                 create=url_for('admin.category_form'), edit='admin.category_form')


@admin.post('/categories/<int:record_id>/delete')
@require('ADMIN')
def delete_category(record_id):
    with transaction() as cursor:
        cursor.execute('SELECT category_id FROM categories WHERE category_id=%s FOR UPDATE',(record_id,))
        if not cursor.fetchone():abort(404)
        cursor.execute('SELECT product_id FROM products WHERE category_id=%s FOR SHARE',(record_id,))
        primary=cursor.fetchall()
        cursor.execute('SELECT product_id FROM product_categories WHERE category_id=%s FOR SHARE',(record_id,))
        if primary or cursor.fetchone():raise Invalid('Only empty categories can be deleted.')
        cursor.execute('DELETE FROM categories WHERE category_id=%s',(record_id,))
    flash('Empty category deleted.')
    return redirect(url_for('admin.categories'))


@admin.route('/categories/new', methods=['GET','POST'])
@admin.route('/categories/<int:record_id>/edit', methods=['GET','POST'])
@require('ADMIN')
def category_form(record_id=None):
    return edit_record('categories','category_id',record_id,[('category_name','Category','text',50)],
                       'Edit category' if record_id else 'Add category','admin.categories')


@admin.get('/promos')
@require('ADMIN')
def promos():
    return table('Promo codes', query("""
      SELECT promo_id AS ID,code AS Code,discount_percent AS Discount_percent,start_date AS Starts,
             end_date AS Ends,CASE WHEN NOT is_active THEN 'Inactive' WHEN NOW()<start_date THEN 'Scheduled'
             WHEN NOW()>=end_date THEN 'Expired' ELSE 'Active' END AS Status,
             total_limit AS Total_limit,customer_limit AS Per_customer_limit,
             (SELECT COUNT(*) FROM orders o JOIN payments p USING(order_id) WHERE o.promo_id=promo_codes.promo_id AND o.order_status='COMPLETED' AND p.payment_status='PAID') AS Uses
      FROM promo_codes ORDER BY code,start_date DESC,promo_id DESC"""), create=url_for('admin.promo_form'), edit='admin.promo_form',
      secondary=(url_for('admin.reports',name='promos'),'View usage'))


@admin.route('/promos/new', methods=['GET','POST'])
@admin.route('/promos/<int:record_id>/edit', methods=['GET','POST'])
@require('ADMIN')
def promo_form(record_id=None):
    return edit_record('promo_codes','promo_id',record_id,PROMO_FIELDS,'Edit promo code' if record_id else 'Add promo code','admin.promos')


@admin.get('/supplier-orders')
@require('ADMIN')
def supplies():
    return table('Supplier orders', query("""
        SELECT o.supplier_order_id AS ID,s.supplier_name AS Supplier,o.order_date AS Ordered,
               CASE WHEN o.received_date IS NOT NULL THEN 'Received'
                    WHEN o.denied_at IS NOT NULL THEN 'Denied'
                    WHEN o.approved_at IS NOT NULL THEN 'Approved'
                    ELSE 'Awaiting approval' END AS Status,
               CONCAT(creator.first_name,' ',creator.last_name) AS Created_by,
               o.received_date AS Received,CONCAT(receiver.first_name,' ',receiver.last_name) AS Received_by
        FROM supplier_orders o JOIN suppliers s USING(supplier_id)
        LEFT JOIN users creator ON o.created_by_admin_id=creator.user_id
        LEFT JOIN users receiver ON o.received_by_admin_id=receiver.user_id
        ORDER BY o.order_date DESC,o.supplier_order_id DESC
        """), create=url_for('admin.new_supply'), detail='admin.supply')


# A supplier's physical stock is separate from Playroom stock. Approved,
# unreceived orders reserve units; denied/received orders no longer reserve them.
RESERVED_SQL = """SELECT COALESCE(SUM(ri.quantity),0) FROM supplier_order_items ri
    JOIN supplier_orders ro USING(supplier_order_id)
    WHERE ro.supplier_id=ps.supplier_id AND ri.product_id=ps.product_id
    AND ro.approved_at IS NOT NULL AND ro.denied_at IS NULL AND ro.received_date IS NULL"""


def reserved_supplier_units(cursor, supplier_id, product_id):
    # Call only after locking the relevant product_suppliers row(s).
    cursor.execute("""SELECT COALESCE(SUM(i.quantity),0) AS reserved
        FROM supplier_order_items i JOIN supplier_orders o USING(supplier_order_id)
        WHERE o.supplier_id=%s AND i.product_id=%s AND o.approved_at IS NOT NULL
        AND o.denied_at IS NULL AND o.received_date IS NULL""", (supplier_id, product_id))
    return int(cursor.fetchone()['reserved'])


def lock_supplier_order_lines(cursor, order):
    cursor.execute("""SELECT i.product_id,i.quantity,ps.supplier_id,ps.supplier_stock,ps.is_available
        FROM supplier_order_items i LEFT JOIN product_suppliers ps
        ON ps.product_id=i.product_id AND ps.supplier_id=%s
        WHERE i.supplier_order_id=%s ORDER BY i.product_id FOR UPDATE""",
        (order['supplier_id'], order['supplier_order_id']))
    lines = cursor.fetchall()
    if not lines or any(line['supplier_id'] != order['supplier_id'] for line in lines):
        raise Invalid('The supplier order must have valid linked products.')
    return lines


@admin.route('/supplier-orders/new', methods=['GET','POST'])
@require('ADMIN')
def new_supply():
    suppliers = query('SELECT * FROM suppliers ORDER BY supplier_name')
    supplier_id = (number('supplier_id', 1, 2147483647) if request.method == 'POST'
                   else number('supplier_id', 1, 2147483647, optional=True, source=request.args))
    selected_supplier = next((entry for entry in suppliers if entry['supplier_id'] == supplier_id), None)
    if supplier_id and not selected_supplier:
        abort(404)
    products = query(f"""
        SELECT p.*,q.min_unit_cost,q.max_unit_cost,q.quoted_unit_cost,q.cost_source,ps.supplier_stock,({RESERVED_SQL}) AS reserved
        FROM products p JOIN product_suppliers ps USING(product_id)
        JOIN supplier_price_estimates q ON q.product_id=ps.product_id AND q.supplier_id=ps.supplier_id
        WHERE ps.supplier_id=%s AND ps.is_available=TRUE AND p.is_active=TRUE AND p.approval_status='APPROVED' AND p.is_archived=0 AND p.price>0 ORDER BY p.product_name
        """, (supplier_id,))
    if request.method == 'POST':
        allowed = {p['product_id'] for p in products}
        lines = []
        for field in request.form:
            if field.startswith('qty_') and request.form[field].strip():
                if not re.fullmatch(r'qty_[0-9]+', field) or int(field[4:]) not in allowed:
                    raise Invalid('Select products from the chosen supplier.')
                product_id = int(field[4:])
                lines.append((product_id,number(field,1,2147483647)))
        if not lines:
            raise Invalid('Enter a quantity for at least one product.')
        try:
            with transaction() as cursor:
                cursor.execute('INSERT INTO supplier_orders(supplier_id,created_by_admin_id) VALUES(%s,%s)',
                               (supplier_id,g.user['user_id']))
                order_id = cursor.lastrowid
                for product_id, quantity in sorted(lines):
                    cursor.execute("""SELECT ps.product_id FROM product_suppliers ps JOIN products p USING(product_id)
                                   WHERE ps.product_id=%s AND ps.supplier_id=%s
                                   AND ps.is_available=TRUE AND p.is_active=TRUE AND p.approval_status='APPROVED' AND p.is_archived=0 AND p.price>0 FOR UPDATE""",
                                   (product_id,supplier_id))
                    if not cursor.fetchone():
                        raise Invalid('The product supplier changed. Reload the order form.')
                    cursor.execute('SELECT quoted_unit_cost FROM supplier_price_estimates WHERE product_id=%s AND supplier_id=%s FOR SHARE',(product_id,supplier_id))
                    quote=cursor.fetchone()['quoted_unit_cost']
                    reviewed=number('quote_'+str(product_id),0,Decimal('99999999.99'),money=True,optional=True)
                    if reviewed is None or reviewed!=quote:
                        raise Invalid('Wholesale price changed or was not reviewed. Review the current quotes and send again.')
                    cursor.execute('INSERT INTO supplier_order_items(supplier_order_id,product_id,quantity) VALUES(%s,%s,%s)',
                                   (order_id,product_id,quantity))
                    cursor.execute('SELECT unit_cost FROM supplier_order_items WHERE supplier_order_id=%s AND product_id=%s',(order_id,product_id))
                    if cursor.fetchone()['unit_cost']!=reviewed:raise Invalid('Wholesale price changed. Review updated quotes before sending.')
        except Invalid as exc:
            products=query(f"""SELECT p.*,q.min_unit_cost,q.max_unit_cost,q.quoted_unit_cost,q.cost_source,ps.supplier_stock,({RESERVED_SQL}) AS reserved FROM products p JOIN product_suppliers ps USING(product_id)
                JOIN supplier_price_estimates q ON q.product_id=ps.product_id AND q.supplier_id=ps.supplier_id
                WHERE ps.supplier_id=%s AND ps.is_available=TRUE AND p.is_active=TRUE AND p.approval_status='APPROVED' AND p.is_archived=0 AND p.price>0 ORDER BY p.product_name""",(supplier_id,))
            return render_template('admin/supply_form.html', title='Create supplier order', suppliers=suppliers,selected_supplier=selected_supplier, products=products, quantities=dict(lines), quote_error=str(exc)),422
        return redirect(url_for('admin.supply', record_id=order_id))
    focus_id = request.args.get('product_id', type=int)
    if focus_id is not None:
        if not any(p['product_id'] == focus_id for p in products):
            raise Invalid('This product is no longer available from this supplier.')
        products = sorted(products, key=lambda p: p['product_id'] != focus_id)
    return render_template('admin/supply_form.html', focus_id=focus_id, title='Create supplier order', suppliers=suppliers,
                           selected_supplier=selected_supplier, products=products, quantities={focus_id:request.args.get('quantity',type=int)} if focus_id else {})


@admin.route('/supplier-orders/<int:record_id>', methods=['GET','POST'])
@require('ADMIN')
def supply(record_id):
    if request.method == 'POST':
        with transaction() as cursor:
            cursor.execute('SELECT * FROM supplier_orders WHERE supplier_order_id=%s FOR UPDATE', (record_id,))
            order = cursor.fetchone()
            if not order:
                abort(404)
            if order['denied_at']:
                raise Invalid('The supplier denied this order. Create a new order to request stock again.')
            if order['status'] != 'PENDING':
                raise Invalid('This delivery has already been received.')
            if not order['approved_at']:
                raise Invalid('The supplier must approve this order before you can confirm arrival.')
            lines = lock_supplier_order_lines(cursor, order)
            for line in lines:
                if line['supplier_stock'] is not None:
                    if line['supplier_stock'] < line['quantity']:
                        raise Invalid('Supplier stock is insufficient for receipt. Contact the supplier.')
                    cursor.execute("""UPDATE product_suppliers SET supplier_stock=supplier_stock-%s
                        WHERE supplier_id=%s AND product_id=%s""",
                        (line['quantity'], order['supplier_id'], line['product_id']))
            cursor.execute("""UPDATE supplier_orders SET received_date=NOW(),received_by_admin_id=%s
                             WHERE supplier_order_id=%s""", (g.user['user_id'],record_id))
        flash('Delivery received and stock updated.')
        return redirect(url_for('admin.supply',record_id=record_id))
    order = query("""
        SELECT o.*,s.supplier_name,CONCAT(creator.first_name,' ',creator.last_name) AS created_by,
               CONCAT(receiver.first_name,' ',receiver.last_name) AS received_by
        FROM supplier_orders o JOIN suppliers s USING(supplier_id)
        LEFT JOIN users creator ON o.created_by_admin_id=creator.user_id
        LEFT JOIN users receiver ON o.received_by_admin_id=receiver.user_id
        WHERE o.supplier_order_id=%s
        """, (record_id,), one=True)
    if not order:
        abort(404)
    rows = query("""
        SELECT p.product_name AS Product,i.quantity AS Quantity,i.unit_cost AS Unit_cost_EGP,
               i.quantity * i.unit_cost AS Line_total_EGP,
               CASE i.cost_source WHEN 'RECORDED' THEN 'Previously recorded'
                    WHEN 'SIMULATED_BACKFILL' THEN 'Simulated (historical)'
                    WHEN 'SUPPLIER_LISTED' THEN 'Supplier listed price'
                    ELSE 'Simulated supplier quote' END AS Cost_source
        FROM supplier_order_items i JOIN products p USING(product_id) WHERE i.supplier_order_id=%s
        ORDER BY p.product_name""", (record_id,))
    return table(f'Supplier order #{record_id}', rows, supply_order=order,
                 supply_total=sum(row['Line_total_EGP'] for row in rows))


@admin.get('/reports/<name>')
@require('ADMIN')
def reports(name):
    if name not in REPORTS:
        abort(404)
    title, sql = REPORTS[name]
    rows = query(sql)
    label_key, value_key, money = {
        'sales': ('Sale_day', 'Revenue_EGP', True),
        'customers': ('Customer', 'Total_EGP', True),
        'products': ('Product', 'Units', False),
        'pending': ('Order_ID', 'Units', False),
        'promos': ('Current_code', 'Uses', False),
    }[name]
    chart = [{'label': (f"{r[label_key]} · #{r['Campaign_ID']}" if name=='promos' else str(r[label_key])), 'value': r[value_key] or 0} for r in rows[:10]]
    return table(title, rows, reports=REPORTS, report_chart=chart,
                 report_chart_money=money, report_chart_max=max((r['value'] for r in chart), default=0) or 1,
                 report_chart_metric=value_key.replace('_', ' ')+(' (latest 10 rows)' if name=='sales' else ' (up to 10 rows)'))


# Supplier catalogue and purchase orders

supplier = Blueprint('supplier', __name__, url_prefix='/supplier')


@supplier.before_request
def select_supplier_company():
    if not g.user or g.user['role'] != 'SUPPLIER':
        return
    primary = g.user['supplier_id']
    g.supplier_companies = query("""
        SELECT s.supplier_id,s.supplier_name FROM suppliers s
        LEFT JOIN supplier_account_access a ON a.supplier_id=s.supplier_id AND a.user_id=%s
        WHERE s.supplier_id=%s OR a.user_id IS NOT NULL
        ORDER BY s.supplier_id<>%s,s.supplier_name
        """, (g.user['user_id'], primary, primary))
    selected = session.get('active_supplier_id', primary)
    g.active_supplier = next((company for company in g.supplier_companies if company['supplier_id'] == selected),
                             g.supplier_companies[0])


@supplier.post('/switch-company')
@require('SUPPLIER')
def switch_company():
    supplier_id = number('supplier_id', 1, 2147483647)
    if not any(company['supplier_id'] == supplier_id for company in g.supplier_companies):
        abort(403)
    session['active_supplier_id'] = supplier_id
    return redirect(url_for('supplier.portal'))


def supplier_item_context():
    supplier_id = g.active_supplier['supplier_id']
    if request.method == 'POST' and request.form.get('active_supplier_id') != str(supplier_id):
        raise Invalid('The active supplier changed. Reopen this form from the supplier portal.')
    return supplier_id


@supplier.get('/')
@require('SUPPLIER')
def portal():
    company = g.active_supplier
    supplier_id = company['supplier_id']
    items = query(f"""
        SELECT p.product_id,p.product_name,p.sku,p.image_path,p.approval_status,p.stock_quantity,ps.supplier_stock,ps.unit_cost,ps.is_available,p.is_active,({RESERVED_SQL}) AS reserved
        FROM product_suppliers ps JOIN products p USING(product_id)
        WHERE ps.supplier_id=%s ORDER BY p.product_name
        """, (supplier_id,))
    orders = query("""
        SELECT supplier_order_id,order_date,approved_at,denied_at,received_date FROM supplier_orders
        WHERE supplier_id=%s ORDER BY received_date IS NOT NULL OR denied_at IS NOT NULL,approved_at IS NOT NULL,
        order_date DESC,supplier_order_id DESC
        """, (supplier_id,))
    # All dashboard aggregates use only the rows already authorized for this supplier.
    order_states={'Awaiting approval':0,'Approved':0,'Received':0,'Denied':0}
    for order in orders:
        state='Received' if order['received_date'] else 'Denied' if order['denied_at'] else 'Approved' if order['approved_at'] else 'Awaiting approval'
        order_states[state]+=1
    approval_states={state:sum(i['approval_status']==state for i in items) for state in ('APPROVED','PENDING','REJECTED')}
    return render_template('supplier/portal.html', title='Supplier portal', company=company,
                           items=items, orders=orders,order_states=order_states,approval_states=approval_states,
                           stock_known=sum(i['supplier_stock'] is not None for i in items),
                           units_known=sum(i['supplier_stock'] or 0 for i in items))


@supplier.route('/items/new', methods=['GET', 'POST'])
@require('SUPPLIER')
def new_item():
    supplier_id = supplier_item_context()
    categories = query('SELECT category_id,category_name FROM categories ORDER BY category_name')
    fields = [
        ('product_name', 'Product name', 'text', 100),
        ('category_id', 'Category', 'select', [(row['category_id'], row['category_name']) for row in categories]),
        ('description', 'Description', 'textarea', 3000),
        ('price', 'Initial storefront price (EGP)', 'decimal', '99999999.99'),
        ('unit_cost', 'Wholesale price per unit (EGP)', 'decimal', '99999999.99'),
    ]
    fields += [f for f in PRODUCT_FIELDS if f[0] in ('min_players','max_players','min_age','play_time')]
    if request.method == 'POST':
        form_context(title='Submit supplier product',fields=fields)
        category_id = number('category_id', 1, 2147483647)
        name = value('product_name', 100)
        description = value('description', 3000)
        price = number('price', .01, '99999999.99', money=True)
        unit_cost = number('unit_cost', .01, '99999999.99', money=True)
        minimum=number('min_players',1,99,optional=True)
        maximum=number('max_players',1,99,optional=True)
        age=number('min_age',1,99,optional=True)
        duration=number('play_time',1,9999,optional=True)
        if (minimum is None)!=(maximum is None) or minimum is not None and minimum>maximum:
            raise Invalid('Enter both player counts with minimum at most maximum, or leave both blank.','max_players')
        with transaction() as cursor:
            cursor.execute('SELECT product_name FROM products')
            if any(product_name_key(r['product_name'])==product_name_key(name) for r in cursor.fetchall()):
                raise Invalid('A product with this name already exists. Ask the store to link your supplier listing.')
            cursor.execute("""
                INSERT INTO products(category_id,product_name,description,price,sku,is_active,approval_status,data_origin,submitted_by_supplier_id,min_players,max_players,min_age,play_time) VALUES(%s,%s,%s,%s,%s,0,'PENDING','SUPPLIER_ENTERED',%s,%s,%s,%s,%s)
                """, (category_id, name, description, price,product_sku(name),supplier_id,minimum,maximum,age,duration))
            pid=cursor.lastrowid
            cursor.execute('INSERT INTO product_categories(product_id,category_id) VALUES(%s,%s)',(pid,category_id))
            cursor.execute("""
                INSERT INTO product_suppliers(product_id,supplier_id,unit_cost) VALUES(%s,%s,%s)
                """, (pid, supplier_id, unit_cost))
        flash('Product submitted. It stays hidden until an administrator approves and publishes it.')
        return redirect(url_for('supplier.portal') + '#items')
    return render_template('form.html', title='Submit supplier product', fields=fields)


@supplier.route('/items/<int:product_id>/price', methods=['GET', 'POST'])
@require('SUPPLIER')
def item_price(product_id):
    args = (product_id, supplier_item_context())
    with transaction() as cursor:
        cursor.execute("""
            SELECT p.product_name,ps.unit_cost FROM product_suppliers ps
            JOIN products p USING(product_id) WHERE ps.product_id=%s AND ps.supplier_id=%s FOR UPDATE
            """, args)
        item = cursor.fetchone()
        if not item:
            abort(404)
        if request.method == 'POST':
            form_context(title=f"Change price for {item['product_name']}",fields=[('unit_cost','Wholesale price per unit (EGP)','decimal','99999999.99')])
            cost = number('unit_cost', .01, '99999999.99', money=True)
            cursor.execute('UPDATE product_suppliers SET unit_cost=%s WHERE product_id=%s AND supplier_id=%s',
                           (cost, *args))
            flash('Wholesale price updated for new orders.')
            return redirect(url_for('supplier.portal') + '#items')
    fields = [('unit_cost', 'Wholesale price per unit (EGP)', 'decimal', '99999999.99')]
    return render_template('form.html', title=f"Change price for {item['product_name']}", fields=fields,
                           record=item)

@supplier.route('/items/<int:product_id>/stock',methods=['GET','POST'])
@require('SUPPLIER')
def item_stock(product_id):
    args=(product_id,supplier_item_context())
    with transaction() as c:
        c.execute('SELECT p.product_name,ps.supplier_stock FROM product_suppliers ps JOIN products p USING(product_id) WHERE ps.product_id=%s AND ps.supplier_id=%s FOR UPDATE',args)
        row=c.fetchone()
        if not row:abort(404)
        if request.method=='POST':
            units=number('supplier_stock',0,2147483647,optional=True)
            reserved = reserved_supplier_units(c, args[1], product_id)
            if reserved and (units is None or units < reserved):
                raise Invalid(f'{reserved} units are reserved for approved orders. Stock cannot be blank or below reserved units.')
            c.execute('UPDATE product_suppliers SET supplier_stock=%s WHERE product_id=%s AND supplier_id=%s',(units,*args))
            flash('Supplier stock updated; Playroom physical stock is unchanged.')
            return redirect(url_for('supplier.portal')+'#items')
    return render_template('form.html',title='Supplier stock · '+row['product_name'],fields=[('supplier_stock','Units at supplier (blank = unknown)','number',2147483647,True)],record=row)


@supplier.post('/items/<int:product_id>/availability')
@require('SUPPLIER')
def item_availability(product_id):
    available = number('available', 0, 1)
    args = (product_id, supplier_item_context())
    with transaction() as cursor:
        cursor.execute('SELECT product_id FROM product_suppliers WHERE product_id=%s AND supplier_id=%s FOR UPDATE', args)
        if not cursor.fetchone():
            abort(404)
        cursor.execute('UPDATE product_suppliers SET is_available=%s WHERE product_id=%s AND supplier_id=%s',
                       (available, *args))
    flash('Item restored to your catalogue.' if available else 'Item removed from your catalogue for new orders.')
    return redirect(url_for('supplier.portal') + '#items')


@supplier.post('/orders/<int:order_id>/deny', defaults={'decision': 'deny'}, endpoint='deny_order')
@supplier.post('/orders/<int:order_id>/approve', defaults={'decision': 'approve'}, endpoint='approve_order')
@supplier.route('/orders/<int:order_id>', methods=['GET', 'POST'])
@require('SUPPLIER')
def purchase_order(order_id, decision=None):
    args = (order_id, g.active_supplier['supplier_id'])
    order_sql = 'SELECT * FROM supplier_orders WHERE supplier_order_id=%s AND supplier_id=%s'
    if request.method == 'POST':
        if decision is None:
            decision = request.form.get('decision')
        if decision not in ('approve', 'deny'):
            raise Invalid('Choose Approve or Deny.')
        with transaction() as cursor:
            cursor.execute(order_sql + ' FOR UPDATE', args)
            order = cursor.fetchone()
            if not order:
                abort(404)
            if order['denied_at'] or order['received_date'] or (decision == 'approve' and order['approved_at']):
                raise Invalid('This order has already been processed.')
            if decision == 'deny':
                cursor.execute("""
                    UPDATE supplier_orders SET denied_at=NOW(), denied_by_supplier_id=%s
                    WHERE supplier_order_id=%s AND supplier_id=%s
                    """, (g.user['user_id'], *args))
            else:
                lines = lock_supplier_order_lines(cursor, order)
                for line in lines:
                    reserved = reserved_supplier_units(cursor, order['supplier_id'], line['product_id'])
                    if not line['is_available']:
                        raise Invalid('An item is no longer available from this supplier.')
                    if line['supplier_stock'] is not None and line['quantity'] > line['supplier_stock'] - reserved:
                        raise Invalid(f"Insufficient supplier stock for product #{line['product_id']}: "
                                      f"{max(0, line['supplier_stock'] - reserved)} available after reservations.")
                cursor.execute("""
                    UPDATE supplier_orders SET approved_at=NOW(), approved_by_supplier_id=%s
                    WHERE supplier_order_id=%s AND supplier_id=%s
                    """, (g.user['user_id'], *args))
        flash('Order denied.' if decision == 'deny' else 'Order approved. The store can confirm delivery when it arrives.')
        return redirect(url_for('supplier.purchase_order', order_id=order_id))
    order = query(order_sql, args, one=True)
    if not order:
        abort(404)
    items = query("""
        SELECT p.product_name,i.quantity,i.unit_cost,i.quantity*i.unit_cost AS line_total
        FROM supplier_order_items i JOIN products p USING(product_id)
        WHERE i.supplier_order_id=%s ORDER BY p.product_name
        """, (order_id,))
    return render_template('supplier/order.html', title=f'Purchase order #{order_id}', order=order, items=items)


for blueprint in (admin, auth, shop, supplier):
    app.register_blueprint(blueprint)


def port_is_open(port):
    try:
        with socket.create_connection(('127.0.0.1', port), timeout=0.3):
            return True
    except OSError:
        return False


def wait_for_port(port, process, label):
    deadline = time.monotonic() + 15
    while not port_is_open(port):
        if process.poll() is not None or time.monotonic() >= deadline:
            raise RuntimeError(f'{label} did not start on port {port}.')
        time.sleep(0.25)


def run_local_sites(data_directory, mysql_home):
    database = None
    sites = {}
    db_port = int(os.getenv('DB_PORT', '3306'))
    db_host = os.getenv('DB_HOST', '127.0.0.1')
    db_name = os.getenv('DB_NAME', 'boardgame_haven')

    if db_host == '127.0.0.1' and db_port == 33317 and db_name == 'boardgame_haven' and not port_is_open(db_port):
        data_directory = data_directory.resolve()
        if not (data_directory / 'mysql.ibd').is_file() or not (data_directory / db_name).is_dir():
            raise RuntimeError(f'The saved Playroom MySQL database was not found in {data_directory}.')
        log_path = data_directory / 'playroom-mysql.err'
        database = subprocess.Popen([
            str(mysql_home / 'bin' / 'mysqld.exe'), '--no-defaults', f'--basedir={mysql_home}',
            f'--datadir={data_directory}', '--bind-address=127.0.0.1', f'--port={db_port}',
            '--mysqlx=OFF', f'--log-error={log_path}',
        ], creationflags=getattr(subprocess, 'CREATE_NO_WINDOW', 0))
        wait_for_port(db_port, database, f'MySQL (details in {log_path})')

    query('SELECT 1 FROM products LIMIT 1', one=True)
    try:
        for portal, port in PORTAL_PORTS.items():
            if not port_is_open(port):
                process = subprocess.Popen([
                    sys.executable, str(Path(__file__).resolve()), '--portal', portal,
                ], creationflags=getattr(subprocess, 'CREATE_NEW_PROCESS_GROUP', 0))
                sites[portal] = process
                wait_for_port(port, process, portal.title())
            url = f'http://127.0.0.1:{port}/'
            with urlopen(url, timeout=8) as response:
                if response.headers.get('X-Playroom-Portal') != portal:
                    raise RuntimeError(f'Another application is using {url}.')
            print(f'{portal.title()} is ready at {url}', flush=True)

        if sites or database:
            print('Leave this terminal open while using Playroom. Press Ctrl+C to stop the websites.', flush=True)
        while sites or database:
            for portal, process in sites.items():
                if process.poll() is not None:
                    raise RuntimeError(f'The {portal} site stopped.')
            if database and database.poll() is not None:
                raise RuntimeError('The local MySQL server stopped.')
            time.sleep(1)
    finally:
        for process in sites.values():
            if process.poll() is None:
                process.terminate()
        for process in sites.values():
            process.wait()


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Run a Playroom site.')
    launch_mode = parser.add_mutually_exclusive_group()
    launch_mode.add_argument('--portal', choices=PORTAL_PORTS)
    launch_mode.add_argument('--local', action='store_true', help='Start all three local sites.')
    parser.add_argument('--port', type=int)
    parser.add_argument('--mysql-data', type=Path, default=Path(__file__).resolve().parents[4] / 'work' / 'demo-mysql')
    parser.add_argument('--mysql-home', type=Path, default=Path('C:/Program Files/MySQL/MySQL Server 8.0'))
    arguments = parser.parse_args()
    if arguments.local:
        if arguments.port is not None:
            parser.error('--local uses the three standard ports.')
        try:
            run_local_sites(arguments.mysql_data, arguments.mysql_home)
        except KeyboardInterrupt:
            pass
        except (OSError, RuntimeError, pymysql.MySQLError) as error:
            parser.exit(1, f'Playroom could not start: {error}\n')
    else:
        if arguments.portal:
            configure_portal(arguments.portal)
        port = arguments.port or PORTAL_PORTS.get(arguments.portal) or int(os.getenv('APP_PORT', '5000'))
        app.run(host='127.0.0.1', port=port)
