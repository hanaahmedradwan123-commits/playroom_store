"""Offline route tests using temporary SQL fixtures. No live writes."""
import sqlite3
import sys
from pathlib import Path
from unittest.mock import patch
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'website'))
import app as site


class InventoryTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(':memory:')
        self.addCleanup(self.db.close)
        self.db.row_factory = sqlite3.Row
        self.db.executescript("""
        CREATE TABLE users(user_id,role);
        INSERT INTO users VALUES(1,'ADMIN');
        CREATE TABLE categories(category_id, category_name);
        INSERT INTO categories VALUES(1,'Games');
        CREATE TABLE products(product_id, product_name, stock_quantity, reorder_level, is_active, category_id, price);
        INSERT INTO products VALUES(1,'Alpha',0,0,1,1,100),(2,'Beta',3,3,1,1,250),
          (3,'Gamma',4,3,0,1,10),(4,'Delta',1,3,1,1,90);
        CREATE TABLE suppliers(supplier_id,supplier_name);
        INSERT INTO suppliers VALUES(1,'North'),(2,'South');
        CREATE TABLE product_suppliers(product_id,supplier_id,is_available);
        INSERT INTO product_suppliers VALUES(1,1,1),(2,1,1),(2,2,1),(3,2,1),(4,1,0);
        CREATE VIEW supplier_price_estimates AS SELECT product_id,supplier_id,10 min_unit_cost,
          20 max_unit_cost,15 quoted_unit_cost,'SIMULATED_QUOTE' cost_source FROM product_suppliers;
        CREATE TABLE orders(order_id,order_date,order_status);
        INSERT INTO orders VALUES(1,'2026-02-02','COMPLETED'),(2,'2026-02-03','CANCELLED'),(3,'2026-02-04','COMPLETED');
        CREATE TABLE payments(order_id,payment_status);
        INSERT INTO payments VALUES(1,'PAID'),(2,'PAID'),(3,'FAILED');
        CREATE TABLE order_items(order_id,product_id,quantity);
        INSERT INTO order_items VALUES(1,2,2),(2,2,10),(3,2,11);
        CREATE TABLE supplier_orders(supplier_order_id,received_date);
        INSERT INTO supplier_orders VALUES(1,'2026-02-01'),(2,NULL);
        CREATE TABLE supplier_order_items(supplier_order_id,product_id,quantity);
        INSERT INTO supplier_order_items VALUES(1,2,5),(2,2,20);
        """)
        def query(sql,args=(),*,one=False):
            sql = sql.replace(" ORDER BY s.supplier_name SEPARATOR ', '", ", ', '").replace('%s','?')
            rows = [dict(r) for r in self.db.execute(sql,args)]
            return (rows[0] if rows else None) if one else rows
        mock = patch.object(site,'query',query)
        mock.start()
        self.addCleanup(mock.stop)
        cfg = patch.dict(site.app.config, TESTING=True, PORTAL='admin', SECRET_KEY='fixture')
        cfg.start()
        self.addCleanup(cfg.stop)
        self.client = site.app.test_client()
        with self.client.session_transaction() as session:
            session['user_id'] = 1

    def page(self,path):
        response=self.client.get('/admin/'+path)
        self.assertEqual(response.status_code,200)
        return response.get_data(as_text=True)

    def test_catalog(self):
        page=self.page('products?q=Beta')
        for text in ['Add new','Edit','Beta','Price EGP','Stock']:
            self.assertIn(text,page)
        for text in ['Create supplier order','Inventory state','Alpha','View history']:
            self.assertNotIn(text,page)

    def test_inventory(self):
        page=self.page('inventory')
        for text in ['Low stock · 2','Out of stock · 1','Available · 1','Inactive listing','No available supplier','Choose supplier','View history']:
            self.assertIn(text,page)
        for text in ['Add new','>Edit<','Price EGP','Reorder Gamma','Reorder Delta']:
            self.assertNotIn(text,page)

    def test_filters(self):
        for level,names in [('out',['Alpha']),('low',['Beta','Delta']),('available',['Gamma'])]:
            page=self.page('inventory?level='+level)
            for name in ['Alpha','Beta','Delta','Gamma']:
                self.assertEqual(name in page,name in names)
        self.assertIn('No products match',self.page('inventory?q=Beta&level=out'))

    def test_movements(self):
        page=self.page('inventory/2/movements')
        self.assertLess(page.index('-2</td>'),page.index('+5</td>'))
        for text in ['-10</td>','-11</td>','+20</td>']:
            self.assertNotIn(text,page)
        self.assertIn('No records match',self.page('inventory/1/movements'))
        self.assertEqual(self.client.get('/admin/inventory/999/movements').status_code,404)

    def test_reorder(self):
        page=self.page('supplier-orders/new?supplier_id=1&product_id=2')
        self.assertLess(page.index('qty_2'),page.index('qty_1'))
        self.assertIn('autofocus name="qty_2"',page)
        self.assertNotIn('qty_4',page)

    def test_permissions(self):
        for path in ['/admin/inventory','/admin/inventory/2/movements','/admin/products']:
            self.assertEqual(site.app.test_client().get(path).status_code,302)
            self.assertEqual(self.client.post(path).status_code,400)
        self.db.execute("UPDATE users SET role='SUPPLIER'")
        self.assertEqual(self.client.get('/admin/inventory/2/movements').status_code,302)


if __name__=='__main__':
    unittest.main()
