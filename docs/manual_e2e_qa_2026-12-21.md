# Playroom — Manual End-to-End QA Report
**21 December 2026 | Customer • Admin • Supplier | Regression and exploratory cycle**

## 1. Executive results

| Result | Checkpoints |
|---|---:|
| Passed in observed scope | 84 |
| Failed against proposed stock-availability rule | 1 |
| Business-rule clarification required | 1 |
| **Executed** | **86** |

**Release recommendation:** conditional. Core purchasing and simulated checkout operated across all three portals; resolve the known-stock approval inconsistency or formally define a backorder rule before treating supplier availability as authoritative.

**Method:** Agent manually navigated browser screens, entered form values, clicked visible controls, submitted requests, and checked rendered outcomes across three connected portals. The fresh test schema was `boardgame_haven_test_manual_20261221_085500`, using seed fixtures, not a complete clone of the 178-product live catalog. Test servers used 5301/5302/5303; normal servers used 5201/5202/5203. Money movement was simulated only; no real payment, external supplier contact, or production data change. QA records remain in the isolated schema for follow-up. Live endpoints returned HTTP 200 at the end.

Counts refer to individual observed checkpoints, not 86 distinct full transactions or exhaustive coverage of every input permutation. Passed checks are limited to the stated scenario.

## 2. New findings

### BUG-E2E-01 — Supplier approves purchase quantity above recorded supplier stock

**Module:** Supplier order approval / Admin procurement  
**Proposed severity:** High, if supplier stock represents fulfillable units.  
**Status:** Reproduced (X08). Business rule requires confirmation regarding backorders.

**Preconditions:** QA supplier E2E Supply; product E2E Galaxy Quest, approved and available to order; supplier stock recorded as 12, Playroom stock 0; wholesale price EGP 110.

**Steps to reproduce**
1. Sign in to Supplier portal as the QA supplier.
2. Open My items and set supplier stock for E2E Galaxy Quest to 12.
3. Sign in to Admin and create a supplier order for E2E Supply.
4. Enter quantity 13 for E2E Galaxy Quest and send the order (PO #4).
5. Open the new order in Supplier portal.
6. Click Approve order and inspect its status.

**Expected result**
- If known supplier stock is a hard limit, the approval should be blocked as 13 exceeds 12.
- Display the available quantity and an actionable explanation.
- If backorders are allowed, require an explicit backorder/partial fulfillment decision instead of silent approval.
- Store inventory must not increase merely because the request was approved.

**Actual result:** Order #4 was approved without a stock warning despite requested quantity 13 and known stock 12. The UI showed EGP 1,430 and an approved status. Approval was subsequently withdrawn in the test environment; both portals showed Denied.

**Impact:** Supplier may promise more units than its stated availability, leading to overcommitment and unreliable procurement planning. No false receipt was performed for this excessive request.

### REVIEW-E2E-02 — Supplier stock not reduced when Playroom receives stock

**Module:** Supplier inventory / Admin receipt  
**Status:** Observed, business-rule clarification required (X13).

**Steps**
1. Set the supplier's recorded units to 12, with store stock 0.
2. Admin creates PO #6 for 6 units at EGP 110 per unit.
3. Supplier approves.
4. Admin confirms arrival.
5. Reopen the supplier's My items row.

**Actual:** Supplier stock stayed 12, while Playroom stock became 6. After a customer bought 2, Playroom stock was 4; supplier stock was still 12.

**Expected / decision needed**
- Determine whether recorded supplier stock is a manually reported quantity or an inventory balance tracked automatically.
- If tracked automatically, reserve at approval and deduct on shipment or receipt, releasing the reservation on denial/withdrawal.
- If manually reported, clearly label it as supplier-reported, potentially stale information, and define how procurement handles insufficient stock.
- Do not merge supplier and Playroom physical inventory.

This is not counted as a verified defect because the existing UI explicitly distinguishes the two inventories and may intentionally allow manual supplier quantities.

## 3. Connected scenario: full product-to-sale lifecycle

| Stage | Observed evidence |
|---|---|
| Supplier creation | E2E Supply, ID 6; account provisioned; assigned games/orders initially 0 |
| Supplier submission | E2E Galaxy Quest, ID 23, SKU PLAY-E2E-GALAXY-QUEST-38136BFB; EGP 250 retail, 100 wholesale, Pending, stock 0 |
| Admin rejection | Supplier status Rejected; customer search returned zero |
| Approval/publication | Approved and Active; brand E2E Play Studio; Arabic name and language, difficulty Medium, 2–6 players, ages 8+, 45 min |
| Customer visibility | Listing visible, not purchasable before receipt |
| Supplier updates | Supplier stock 12; wholesale changed to EGP 110; Playroom stock still 0 |
| Excess request | PO #4, 13 units, EGP 1,430 approved despite known 12; withdrawn to Denied |
| Negative path | PO #5, 2 units, denied; not in pending report |
| Valid procurement | PO #6, 6 units × EGP 110 = EGP 660; approved then received |
| Before receipt | Customer out of stock |
| After receipt | Store stock increased to 6; customer listing purchasable |
| Customer cart | Two units at EGP 250 = EGP 500 |
| Promotion | E2E20, 20%, EGP 100 discount, EGP 400 due |
| Checkout | Simulated order #25 Completed/Paid for EGP 400 |
| Inventory | Admin and Supplier Playroom stock decreased to 4; customer hurry warning |
| Reporting | Today's sales EGP 400; top customers E2E Customer 1 order/EGP 400; promo uses 1; inventory history +6 receipt and −2 customer sale |
| Publication change | Active customer checkout blocked after Admin unpublished product; cart removal restored empty state |
| Archive | Archived listing disappeared from search; restoring and publishing made Arabic search match again |
| Inventory correction | Manual reduction 4 → 2 with reason and actor recorded; target 7 redirected to purchase request for +5 |

## 4. Detailed checkpoint register

### Customer portal (20/20 passed)

| ID | Scenario | Observed result |
|---|---|---|
| C01 | Register new QA customer | Account created, redirected to sign in |
| C02 | Login | Account navigation and Cart 0 shown |
| C03 | Save wishlist item | Galaxy Quest persisted in wishlist |
| C04 | Add from wishlist | Cart updated with 1 × EGP 250 |
| C05 | Increase cart quantity | Quantity 2 and EGP 500 subtotal |
| C06 | Quantity exceeds stock | 7 when 6 available blocked; persisted quantity remained 2, EGP 500 |
| C07 | Order history and detail | Order #25, Completed, Paid EGP 400, shipping and discount |
| C08 | Edit profile | Updated surname and success feedback |
| C09 | Reuse personal-limited promo | Redemption limit error; Place order disabled |
| C10 | Stale cart after product unpublished | Checkout blocked, item must be removed or adjusted |
| C11 | Remove cart item | Empty cart displayed |
| C12 | Arabic search | Arabic name returned Galaxy Quest, stock 4 warning |
| C13 | Reversed price bounds 300–200 | Browser validation required first value at or below second |
| C14 | Combined filters | Search, price 200–300, 4 players, age 8, 45 minutes, Medium, Arabic, in-stock yielded one expected game |
| C15 | Quick view | Product, price EGP 250 and stock warning shown; dialog closed |
| C16 | Remove wishlist item | Wishlist empty with Explore games link |
| C17 | Motion preference | Resume motion button shown after pausing |
| C18 | Dice and mystery recommendation | Category link and Forest Crossing view link |
| C19 | Game finder | 4 players, age 8, ≤60 minutes returned 9 results with filter chips |
| C20 | Order ownership | Other customer's order #1 returned Not Found |

### Admin portal (18/18 passed)

| ID | Scenario | Observed result |
|---|---|---|
| A01 | Customer credentials on admin login | Generic incorrect credentials error |
| A02 | Create category | E2E Games created with 0 items and Delete |
| A03 | Edit category | Renamed E2E Family |
| A04 | Create brand | E2E Studio saved |
| A05 | Edit brand | Renamed E2E Play Studio |
| A06 | Create supplier contact | ID 6 and contact data visible |
| A07 | Create portal account | Supplier login linked to new supplier |
| A08 | Create promo | E2E20, 20%, Active, total 3, individual 1, uses 0 |
| A09 | Duplicate code case variant | e2e20 rejected with code-specific duplicate error |
| A10 | Edit admin profile | Updated first name saved |
| A11 | Edit supplier contact | Updated address persisted |
| A12 | Reduce inventory | Stock 4 → 2, Low stock |
| A13 | Audit adjustment | -2, old 4/new 2, reason, admin actor shown |
| A14 | Direct increase | Target 7 from 2 routed to request +5 |
| A15 | Create admin-origin product | ID 24, Active/Approved, EGP 175, stock 0, assigned category/supplier/brand |
| A16 | Duplicate product normalized name | Duplicate blocked, submitted description retained |
| A17 | Linked category deletion unavailable | E2E Family had 2 products and Edit only |
| A18 | Remove empty category | Disposable E2E Delete Me deleted |

### Supplier portal (7/7 passed)

| ID | Scenario | Observed result |
|---|---|---|
| S01 | New supplier login | E2E workspace limited to own company; no games/orders initially |
| S02 | Update supplier stock | Supplier units 12, Playroom units 0 |
| S03 | Update wholesale quote | EGP 110 saved; retail not overwritten |
| S04 | Update supplier profile | Profile saved |
| S05 | Restore removed supplier listing | Available to order again |
| S06 | Access revoked company order | Supplier order #3 returned Not Found |
| S07 | Sign out | Supplier sign-in screen shown |

### Cross-portal processes (26 passed, 1 failed, 1 review)

| ID | Scenario | Result | Observed outcome |
|---|---|---|---|
| X01 | Supplier submits game | Pass | Pending, hidden, stock 0 |
| X02 | Admin sees submission | Pass | Pending/inactive in product list |
| X03 | Customer searches pending game | Pass | 0 results |
| X04 | Admin rejects | Pass | Supplier shows Rejected |
| X05 | Customer searches rejected game | Pass | 0 results |
| X06 | Admin approves and enriches | Pass | Supplier Approved/Available to order |
| X07 | Customer searches active game | Pass | 1 result, out of stock |
| X08 | Approval above known stock | Fail | 13 approved with only 12 recorded |
| X09 | Withdraw approval | Pass | PO #4 Denied on both portals |
| X10 | Deny awaiting order | Pass | PO #5 Denied in supplier queue; excluded from pending report |
| X11 | Customer before receipt | Pass | Out of stock despite approval |
| X12 | Admin receives valid order | Pass | PO #6 supplier Received, store stock 6, customer available |
| X13 | Supplier recorded stock after receipt | Review | Supplier still 12; needs policy decision |
| X14 | Admin promo used by customer | Pass | 500 subtotal, 100 discount, 400 total |
| X15 | Simulated payment | Pass | Completed/Paid #25, EGP 400 |
| X16 | Promo redemption reflected | Pass | E2E20 uses 1 |
| X17 | Admin inventory reflects customer sale | Pass | 4 units |
| X18 | Supplier sees Playroom inventory | Pass | 4 units, wholesale 110 unchanged |
| X19 | Stock ledger | Pass | Supplier receipt +6, customer sale −2 |
| X20 | Grant company access | Pass | Supplier switched to Alex Games Supply (6 games) |
| X21 | Revoke company access | Pass | Supplier reverted to own company, switch absent |
| X22 | Remove supplier listing while store has stock | Pass | Customer can still buy existing Playroom stock |
| X23 | Admin new PO for removed listing | Pass | No available products; restoration made it eligible again |
| X24 | Unpublish during checkout | Pass | Address preserved; unavailable alert; Place order disabled |
| X25 | Archive published listing | Pass | Customer search returned zero |
| X26 | Admin-created listing reaches supplier | Pass | Assigned product visible with separate stock |
| X27 | Reset password; old password | Pass | Old password rejected |
| X28 | New password | Pass | Supplier logged in |

### Admin reports (6/6 passed within observed scope)

| ID | Scenario | Observed result |
|---|---|---|
| R01 | Daily sales | 2026-12-21: 1 sale, EGP 400 revenue |
| R02 | Top customers | E2E Customer, 1 order, EGP 400 |
| R03 | Best sellers | 10 rows sorted descending units; new game tied at 2 outside top 10, not independently confirmed |
| R04 | Pending supplier orders | Only 2 seed pending records; no denied/received QA orders |
| R05 | Promo usage | E2E20: 1 use, EGP 400 revenue |
| R06 | Admin dashboard customer orders | Order #25, E2E Customer, Completed/Paid, EGP 400 |

### Responsive and usability (7/7 sampled checkpoints passed)

| ID | Scenario | Observed result |
|---|---|---|
| U01 | Customer shop filters at 320/390/768/1024 | Document width matched viewport, all four visible selects fit |
| U02 | Mobile hamburger | Menu opened and closed; shop, wishlist, cart links visible |
| U03 | Dark mode control | Pressed state changed |
| U04 | Admin product form at 320/390/768/1024 | Document width matched viewport; six visible native selects fit |
| U05 | Mobile admin multi-selection | Supplier E2E Supply and additional Family Games selection synchronized with native form |
| U06 | Supplier submission form at 320/390/768/1024 | Document width matched viewport; category select fit |
| U07 | Supplier mobile category selection | E2E Family selected |

## 5. Scope limits / remaining work

- This cycle covers all main business modules represented in the checkpoint register, not every field permutation or every screen state. New product imagery was tested via its neutral fallback; no full image licensing or 178-item catalog audit was performed.
- Physical phone/tablet touch, cross-browser Safari/Edge coverage, screen reader testing, and responsive checkout/cart/dashboard tables at every breakpoint remain outside this sampled viewport matrix.
- Date/time offsets cannot normally be typed through date-time-local controls; timezone payload-specific checks are not part of this cycle.
- Additional scenarios to execute: multi-item purchase/stock concurrency, simultaneous last-unit sales and promo redemption, invalid and expired promo variants, user sign-in session invalidation without signing out first, multi-supplier PO workflows, supplier stock zero/unknown, stale quote changes during order review, duplicate receipt attempt, customer account duplicates, keyboard and accessibility audit, catalog pagination with the complete catalog. Several had previous regression coverage, but were not re-executed in this new cycle.
- The product submission/rejection/approval cycle was performed via admin editing; no separate supplier resubmission operation was observed. No real payment gateway or shipment integration exists in the tested flow.
- No source code changes were made as part of this testing request. Keep the two inventory findings separate: one is a failed proposed stock rule, the other is a rule clarification.

**Next step:** confirm whether backorders are permitted and whether supplier-reported stock should be automatically reserved/deducted; implement required behavior, then retest known 0, exact stock, overstock, concurrent approvals, denial, withdrawal, and receipt.
