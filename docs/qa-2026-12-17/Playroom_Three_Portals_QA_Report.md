# Playroom — Three-Portals QA Report
**Execution date:** 17 December 2026  
**Environment:** Local macOS, Flask, MySQL; customer 5101, admin 5102, supplier 5103.  
**Release recommendation:** Functional acceptance passes for core workflows; address the four findings and complete the remaining browser/quality checks before final sign-off.

## 1. Execution summary

| Suite | Passed | Failed | Result |
|---|---:|---:|---|
| Live customer HTTP checks | 90 | 0 | Pass |
| Live admin HTTP checks | 130 | 0 | Pass |
| Live supplier HTTP checks | 67 | 0 | Pass |
| Admin inventory regression | 6 | 0 | Pass |
| Expanded MySQL scenarios | 72 | 4 | Fail expectations (see findings) |
| Original MySQL integration | All groups | 0 | Pass, process exit 0 |

The original integration suite includes 26 database constraint rejection checks plus multi-assertion business workflow groups. Its groups are not counted as individual cases in the other numbers. A passing HTTP check verifies expected status, portal identity, and specified content where applicable; it does not certify every UI interaction.

## 2. Coverage by module

| Portal | Module | Executed checks and results |
|---|---|---|
| Customer | Home and storefront | Home, all eight category filters, all 23 active product routes, search and empty results, sort by price/new/popularity, availability; pass. |
| Customer | Registration and login | Required fields, whitespace, length limits, email normalization, duplicate email, password bounds, wrong password, role spoofing, CSRF; pass. |
| Customer | Account | Profile update, duplicate email rejection, logout and protected routes; pass. |
| Customer | Product filtering | Combined filters, negative/malformed inputs, integer boundaries, SQL-like input; pass except maximum price discrepancy. |
| Customer | Cart | Add, update, remove, invalid action/quantity, missing/inactive/out-of-stock product, excess stock, multiple lines; pass. |
| Customer | Checkout | Valid address, review without order creation, stale total rejection, invalid/expired/future/inactive promo rejection, changed availability, successful payment with/without discount, empty basket; pass. |
| Customer | Order history | Confirmation, saved price/product/promo snapshots, ownership isolation and nonexistent order; pass. |
| Admin | Dashboard | Signed-in dashboard, navigation, summary metrics, customer orders table; live HTTP and Edge accessibility tree inspected. |
| Admin | Products | Create/edit, active/inactive, multiple suppliers, required values, prices, player/age/time thresholds, invalid supplier/category, unsafe filename; pass except missing image file validation. |
| Admin | Inventory | All stock states, search, low/out/available, inactive listing, all 24 movement pages, reorder links and supplier selection; pass. |
| Admin | Categories | Create/edit, blank validation, duplicate rejection, existing edit forms; pass. |
| Admin | Supplier master | Add/edit, contact email, list, supplier-specific account forms; pass. |
| Admin | Supplier portal accounts | Provision, hashed password, duplicate email, password min, reset, grant/revoke additional companies; pass except old authenticated session persists after reset. |
| Admin | Purchase orders | Supplier-specific items, quantities, quote snapshots, pending/approved/denied/received, duplicate receipt rejection, stock effect; pass. |
| Admin | Promo codes | Create/edit, active toggle, date range, code characters, duplicate and percentage boundaries; mixed timezone input raises unhandled error. |
| Admin | Reports | Sales, top customers, best sellers, pending supplier orders, promo usage; settled-sale logic excludes failed/pending/cancelled sales; pass. |
| Supplier | Authentication and profile | Login, logout, role restrictions, own profile route, primary company login; pass for tested cases. |
| Supplier | Company switch | Authorized/unauthorized switch, stale company form, revoked company fallback; pass. |
| Supplier | Catalogue | Create product with zero stock, invalid fields, wholesale updates, remove/restore availability, future order price changes; pass. |
| Supplier | Orders | Own company only, approve, deny, repeated decisions, withdrawal of approval before receiving, cross-company restrictions; pass. |
| All | Access controls and static assets | Separate portal route restrictions, guest redirects, wrong role, nonexistent records and referenced asset delivery; pass. |

## 3. Confirmed findings

### QA-01 — Supplier password reset leaves existing sessions active
**Severity:** High (security hardening); **Status:** Open.
- Environment: isolated MySQL fixture, Admin > Suppliers > Portal account.
- Steps: provision supplier login, sign in as supplier, reset its password as admin, navigate using the existing supplier session.
- Actual: old credentials fail new login and the new password works, but the previously authenticated session still returns HTTP 200.
- Expected: when an administrator resets a supplier password to revoke access, existing sessions should be invalidated or require re-authentication. Confirm desired policy with product owner.
- Impact: password reset alone cannot terminate prior supplier access.
- Evidence: expanded.txt, "supplier existing session invalidated after password reset".

### QA-02 — Catalogue price filter rejects a valid product price
**Severity:** Medium; **Status:** Open.
- Steps: Admin product validation supports 99,999,999.99 EGP; submit storefront filter max_price=99999999.99.
- Actual: HTTP 422. The shop filter caps monetary values at 99,999,999, while product prices permit 99,999,999.99.
- Expected: search and product input use consistent price bounds.
- Impact: valid price range cannot be entered at the upper boundary.
- Evidence: expanded.txt, "customer max valid catalogue price filter".

### QA-03 — Admin accepts nonexistent product image filenames
**Severity:** Low (data quality/UI); **Status:** Open.
- Steps: create a valid product but enter a syntactically valid local JPG/PNG filename that does not exist.
- Actual: record saved (HTTP 302); a nonexistent asset can be referenced. Product card can fall back with JavaScript; the supplied filename is still invalid.
- Expected: reject missing files, explicitly warn, or require a valid upload/selection before storing a path.
- Impact: inconsistent product imagery; missing asset data and unnecessary requests.
- Evidence: expanded.txt, "admin product image file existence".

### QA-04 — Mixed timezone promo dates cause unhandled exception
**Severity:** Medium; **Status:** Open.
- Steps: using a valid admin session and CSRF token, submit a promo start date with a timezone offset and an end date without one. This is a crafted submission rather than ordinary datetime-local UI input.
- Actual: TypeError comparing offset-aware and offset-naive datetime; Flask testing mode propagates the exception.
- Expected: return a controlled validation response or normalize both timestamps to the application timezone.
- Impact: malformed input is not handled cleanly.
- Evidence: expanded.txt, "admin promo mixed timezone dates".

## 4. Cross-portal end-to-end results

| Step | Expected result | Actual |
|---|---|---|
| Supplier adds catalogue item | Customer-visible listing with zero stock | Pass |
| Admin creates order for 3 units | Pending, stock still 0 | Pass |
| Supplier approves order | Approval only, stock still 0 | Pass |
| Admin receives approved order | Stock becomes 3 | Pass |
| Customer purchases 1 unit | Successful checkout, stock becomes 2 | Pass |
| Admin opens movement history | Receipt +3 and sale -1 | Pass |

Other transaction tests: last-unit simultaneous checkout (one succeeds; no oversell), simultaneous receipt (one replenishment only), intentional late payment failure (order, lines and stock roll back; cart retained), repeat receipt and supplier decision rejection. All passed.

## 5. Database integrity

26 direct rejection checks passed: unique email/category/promo/cart/cart-line/order-line/payment, required values, foreign-key validation, nonnegative stock/price/reorder, positive quantity/age/duration, player ranges, promo percent/date rules, customer-role restrictions for cart/orders, wrong supplier on order line, invalid supplier state, receiving upon creation, duplicate receiving, manual quote modification and wrong supplier approval. Valid transactions were separately exercised by integration flows.

## 6. Evidence and scope limits

- Local project evidence: live-http.txt (all 287 statuses), inventory.txt (6 tests), integration-live.txt (DB/workflow results), expanded.txt (76 scenario outcomes). Reproducible scripts: tests/live_portal_qa.py, tests/admin_inventory.py, tests/run_qa_mac.py, tests/integration.py, tests/expanded_qa.py.
- Mutable workflow tests used a separately seeded MySQL database: boardgame_haven_test_20261217_191944_67d4. It was retained for inspection in DBeaver. No business records in the live schema were changed by these checks; login/switch/logout used independent HTTP sessions.
- No application fixes were made during this QA pass. Only test harness and evidence files were added/updated.
- Browser observation verified the admin dashboard in Edge and that the customer and supplier tabs were open; it was not an exhaustive manual browser pass. Remaining: all screen interactions in Edge, Chrome/Safari parity, responsive/mobile breakpoints, dark/light behavior, keyboard-only navigation, screen-reader testing, visual alignment, performance/load beyond two concurrent transactions, deeper security audit, and real external payment (project has simulated payment). Inventory movement history reflects receipts and settled sales, not full audited opening balances or manual adjustments.
- No claim of full production readiness or zero defects is made.
