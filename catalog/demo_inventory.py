"""Explicit, repeat-safe demonstration inventory initialization for the market catalog.

No real supplier availability is implied. Run after catalog/seed.py.
Preserves previously initialized inventory, orders, and manually stocked products.
"""
import hashlib
import sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'website'))
from app import transaction

MARKER = '[DEMO INVENTORY V1]'
VENDOR = 'Playroom Market Catalog — DEMO (unverified sourcing)'

def seed():
    counts = {'initialized': 0, 'in_stock': 0, 'low_stock': 0, 'out_of_stock': 0, 'store_units': 0}
    with transaction() as c:
        c.execute("SELECT supplier_id FROM suppliers WHERE supplier_name=%s FOR UPDATE", (VENDOR,))
        vendor = c.fetchone()
        if not vendor:
            raise RuntimeError('Run catalog/seed.py first.')
        sid = vendor['supplier_id']
        c.execute("SELECT user_id FROM users WHERE role='ADMIN' ORDER BY user_id LIMIT 1")
        admin = c.fetchone()['user_id']
        c.execute("SELECT user_id FROM users WHERE role='SUPPLIER' AND supplier_id=%s ORDER BY user_id LIMIT 1", (sid,))
        supplier = c.fetchone()['user_id']
        c.execute("""SELECT p.product_id,p.sku,p.price FROM products p
            JOIN product_suppliers ps USING(product_id)
            WHERE ps.supplier_id=%s AND ps.supplier_stock IS NULL AND ps.is_available=0
            AND p.data_origin='MARKET_VERIFIED' AND p.approval_status='APPROVED'
            AND p.is_active=1 AND p.is_archived=0 AND p.price>0 AND p.stock_quantity=0
            AND LOCATE(%s,COALESCE(p.source_note,''))=0
            AND NOT EXISTS (SELECT 1 FROM supplier_order_items i WHERE i.product_id=p.product_id)
            AND NOT EXISTS (SELECT 1 FROM stock_adjustments a WHERE a.product_id=p.product_id)
            AND NOT EXISTS (SELECT 1 FROM order_items o WHERE o.product_id=p.product_id)
            ORDER BY p.product_id FOR UPDATE""", (sid, MARKER))
        rows = c.fetchall()
        lines = []
        for row in rows:
            pid = row['product_id']
            n = int(hashlib.sha256(row['sku'].encode()).hexdigest()[:12], 16)
            band = n % 100
            qty = (0 if band < 7 else 1 + n % 5 if band < 24 else
                   6 + n % 9 if row['price'] >= 1500 else 6 + n % 19 if row['price'] >= 500
                   else 10 + n % 31)
            remaining = 8 + (n // 100) % (19 if row['price'] >= 1500 else 63)
            c.execute("UPDATE product_suppliers SET is_available=1,supplier_stock=%s WHERE supplier_id=%s AND product_id=%s", (remaining+qty,sid,pid))
            c.execute("UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ',%s,' Simulated store and supplier stock; not market availability.') WHERE product_id=%s", (MARKER,pid))
            if qty:
                lines.append((pid, qty))
            counts['initialized'] += 1
            counts['store_units'] += qty
            counts['in_stock'] += int(qty > 0)
            counts['low_stock'] += int(0 < qty <= 5)
            counts['out_of_stock'] += int(qty == 0)
        if lines:
            c.execute('INSERT INTO supplier_orders(supplier_id,created_by_admin_id) VALUES(%s,%s)', (sid,admin))
            oid = c.lastrowid
            c.executemany('INSERT INTO supplier_order_items(supplier_order_id,product_id,quantity) VALUES(%s,%s,%s)', [(oid,pid,qty) for pid,qty in lines])
            c.execute('UPDATE supplier_orders SET approved_at=NOW(),approved_by_supplier_id=%s WHERE supplier_order_id=%s', (supplier,oid))
            # Same atomic transfer as receipt in app: supplier decreases; existing
            # database trigger increases store stock and records the receipt.
            c.executemany('UPDATE product_suppliers SET supplier_stock=supplier_stock-%s WHERE supplier_id=%s AND product_id=%s', [(qty,sid,pid) for pid,qty in lines])
            c.execute('UPDATE supplier_orders SET received_date=NOW(),received_by_admin_id=%s WHERE supplier_order_id=%s', (admin,oid))
            counts['demo_receipt_id'] = oid
    print(counts)
    return counts

if __name__ == '__main__':
    seed()
