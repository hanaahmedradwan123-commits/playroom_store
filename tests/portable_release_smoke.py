"""Check fresh seed, photo integrity and the three portal views in an isolated test database."""
import os, re, sys
from pathlib import Path
assert re.fullmatch(r'boardgame_haven_test_[A-Za-z0-9_]+', os.environ.get('DB_NAME',''))
ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT/'website'), str(ROOT/'catalog')]
from app import app, query
from seed import seed
from attach_packaged_photos import attach
from demo_inventory import seed as inventory
seed()
attach()
inventory()
products = query('SELECT product_id, image_path, stock_quantity FROM products')
assert products and all(p['image_path'] and (ROOT/'website/static/images/products'/p['image_path']).is_file() for p in products)
assert any(p['stock_quantity'] > 0 for p in products)
print(f'PASS {len(products)} products with local images; demonstration inventory populated.')
app.config['TESTING'] = True
for role, email, login, paths in [
    ('customer','customer@haven.test','/login',['/','/shop']),
    ('admin','admin@haven.test','/admin/login',['/admin/','/admin/inventory',*('/admin/reports/'+n for n in ('sales','customers','products','pending','promos'))]),
    ('supplier','supplier1@haven.test','/supplier/login',['/supplier/']),
    ('supplier','market-demo@haven.test','/supplier/login',['/supplier/']),
]:
    client = app.test_client()
    assert client.get(login).status_code == 200
    with client.session_transaction() as session:
        csrf = session['csrf']
    assert client.post(login,data=dict(email=email,password='HavenDemo!2026',csrf=csrf)).status_code == 302
    for path in paths:
        assert client.get(path).status_code == 200, path
    print('PASS',role, email, len(paths), 'pages')
