# Living Playroom staff portals — 2026-12-21

Implemented on the existing Flask/MySQL application.

- Admin: illustrated dashboard, clickable metrics, category counts including additional category membership, inventory breakdown, recent paid sales chart, report and order links.
- Supplier: workspace with identified company, assigned item metrics, scoped order pipeline, product approvals, known stock coverage and existing management actions.
- Both: grouped left hamburger navigation, shared palette and game imagery, responsive cards, scrollable tables, controls, badges, dark mode and reduced-motion support.
- Changed website/app.py (read-only dashboard aggregations), templates/base.html, templates/admin/dashboard.html, templates/admin/table.html, templates/supplier/portal.html, static/main.js, static/living-staff.css and static/living-staff.js.
- No database migrations or product/inventory/order record updates. Current dashboard figures include existing demonstration records. Unknown supplier stock is not treated as verified available stock.

## Verification
- Authenticated GET checks passed for dashboards, admin products/inventory/categories/brands/suppliers/supplier orders/promotions/sales report/new product, and supplier new item. Cross-role protected URLs returned 403.
- Browser confirmed both dashboards and chart labels, admin hamburger to Products, supplier hamburger and submit-product navigation. Both dashboards at 390px and 768px had no document-level horizontal overflow; wider tables can scroll within their containers.
- Read-only UI and role checks, not a complete transaction regression. No live orders, approvals or stock were changed for this visual redesign.

## Full module UI extension
- Illustrated module headers, breadcrumbs, status pills, thumbnail previews, structured editor sections, profile/sign-in layouts, searchable record tables and empty states on staff modules.
- Admin: catalog, brands, categories, suppliers and access, stock and movement history, purchase orders and receiving, promotions, report charts (from existing report data).
- Supplier: assigned product list, price and stock forms, new product request, availability controls, order queue and order detail.
- Table/Cards layout switch on compatible record tables defaults to cards at 760px or below. The same server-rendered rows, controls, CSRF fields and actions are retained in both views.
- Checked 31 admin and 7 supplier GET routes, including form/read pages. Browser checked mobile product form, inventory, live supplier search (Catan and Catan Seafarers), 390px and 768px responsive screens, and card mode on inventory and assigned products. No page-wide horizontal overflow in the checked mobile screens.
- Customer home, shop, authenticated cart, wishlist and account returned HTTP 200. Empty-cart checkout is rejected by existing validation. Staff dashboards returned HTTP 200 for authorized users and redirected wrong-role sessions to sign-in.
- No live transactional changes performed. No changes to database schema, data, or authorization rules.
