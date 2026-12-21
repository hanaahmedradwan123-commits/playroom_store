# Playroom — Manual-Style Browser End-to-End QA Report

**Tester:** QA agent acting on behalf of Eng. Jana  
**Date:** 17 December 2026  
**Method:** Actual browser interaction using visible UI controls, real Flask portal pages, independent authenticated sessions and a dedicated MySQL test database. No direct API requests or SQL inserts were used to execute browser business flows. SQL was queried separately to confirm final persisted results.  
**Environment:** Customer :5201, Admin :5202, Supplier :5203. Fresh fixture `boardgame_haven_test_ui_20261217_193445`. Original ports :5101–5103 and live business records were preserved.

## 1. Results

| Metric | Count |
|---|---:|
| Final browser checkpoints | 113 |
| Passed | 107 |
| Failed expectations | 6 |
| Pass percentage | 94.7% |
| Superseded initial tool/assertion attempts, not counted | 3 |

All implemented major user-facing modules were exercised in one connected browser walkthrough, including real form submissions and simulated purchases. This is not an assertion that every possible path, data combination or screen resolution was exhaustively tested. Three initial attempts (login retry after email clearing, history pointer activation before keyboard retry, and player range message assertion before checking native validation) were superseded. The original history pointer interaction at a narrow viewport warrants further manual usability verification.

## 2. Business flow evidence

### Flow A — Customer registration, purchase and admin reporting

1. Registered a fresh QA customer and attempted incorrect credentials before successfully signing in.
2. Used search, combined filtering, product details, added two Terra Nova units, changed quantity, added and removed a second product.
3. Checked missing shipping address, rejected invalid promotion, applied HAVEN10 and reviewed the calculation.
4. Paid with the project's simulated payment mechanism. Order #25: Gross EGP 1,250, discount EGP 125, paid EGP 1,125.
5. Reopened the history and detail pages; saved profile change. Admin dashboard showed customer order #25 and same paid amount.

### Flow B — End-to-end procurement, inventory and sale

| Step | UI action | Observed result |
|---|---|---|
| 1 | Admin creates and edits supplier, provisions login | Supplier signs in successfully |
| 2 | Admin grants additional company then revokes it | Switch works; revoked company disappears |
| 3 | Supplier adds QA Browser Expedition | Admin catalog and customer storefront show product; stock 0 |
| 4 | Admin changes retail price from 100 to 120 and product metadata | Storefront shows updated price, player range and duration |
| 5 | Supplier changes wholesale to 70, removes listing, restores | Reorder unavailable while removed, restored afterwards |
| 6 | Admin sends PO #4: 3 units at wholesale 70 | Awaiting approval; total 210.00 |
| 7 | Supplier changes wholesale to 75 and approves #4 | Existing PO retains 70; stock remains 0 |
| 8 | Admin confirms receipt through confirmation dialog | PO received, customer sees in-stock item |
| 9 | Customer purchases one unit at 120 (order #26) | Inventory shows 2 units, Low stock at threshold 2 |
| 10 | Admin views stock movement history | Supplier receipt +3; customer sale -1 |

### Flow C — Purchase order exception workflows

- PO #5: two units at the updated wholesale cost 75, supplier denied order from queue. Admin sees denied and cannot receive; stock unchanged.
- PO #6: supplier approved, then withdrew approval. Admin sees denied and receipt unavailable.
- PO #7: Admin created two-product PO, supplier viewed both items and approved. Admin dismissed receipt confirmation first; approved status preserved. Confirmed again: both lines received; no repeat receipt button.

### Flow D — Admin promo creation to customer purchase and reporting

- Admin created BROWSER20 with 20% discount, valid during test date.
- Customer placed order #27 for QA Browser Expedition: EGP 120 − EGP 24 = EGP 96.
- Admin deactivated code, customer attempted reuse and was rejected; cart was removed.
- Promo usage report: BROWSER20, 1 use, EGP 96. Sales report: today's three QA orders, EGP 1,341 combined.

### Flow E — Admin product master to supplier and customer

- Created QA Admin Board with two suppliers; both supplier choices appeared for reorder.
- Supplier saw admin-created item, admin changed listing to inactive and customer search returned 0 results; reactivated and listing returned.
- Required supplier choice on reorder with multiple links; created multi-line PO and received both products.

## 3. Confirmed browser findings

| ID | Portal | Severity | Status |
|---|---|---|---|
| UI-B01 | Admin/Supplier | High (security hardening) | Open |
| UI-B02 | Customer | Medium (validation consistency) | Open |
| UI-B03 | Admin | Low (data quality) | Open |
| UI-B04 | Customer | Medium (checkout usability) | Open |
| UI-B05 | Admin | Low (validation usability) | Open |
| UI-B06 | Customer | Low (login usability) | Open |

### UI-B01 — Password reset fails to revoke existing supplier sessions
**Reproduction:** Sign in to a supplier account. As admin, open Suppliers > Portal account and reset password. Reload supplier session.  
**Actual:** Supplier remains authenticated. Signing out and trying old password fails; new password succeeds.  
**Expected:** Password reset used to revoke access should invalidate existing sessions or require reauthentication; confirm intended security policy.  
**Impact:** Existing supplier access continues after administrator resets password. Reproduces prior QA-01.

### UI-B02 — Customer maximum-price filter rejects a price permitted in Products
**Reproduction:** Shop > Filters > Price range > Maximum price, enter 99999999.99, Apply filters.  
**Actual:** Full-page error: Enter a valid max price between 0 and 99999999.  
**Expected:** Filter validates against same valid monetary range as product price field.  
**Impact:** Inconsistent business validation and lost filter form. Reproduces QA-02.

### UI-B03 — Missing product image file accepted
**Reproduction:** Admin > Products > Add new. Fill required values and suppliers; enter qa-missing-image.png as local image filename; save.  
**Actual:** Product saved despite nonexistent asset. Storefront fallback can hide broken asset, but invalid reference persists.  
**Expected:** File existence validation, warning, or a valid selection/upload control.  
**Impact:** Data quality and presentation. Reproduces QA-03.

### UI-B04 — Invalid promotion interrupts checkout and loses delivery information
**Reproduction:** Add in-stock game, checkout, enter shipping address, expand promo area, submit BADCODE using Review total.  
**Actual:** Generic Check your input page with message This promo code is unavailable; only Return to shop and Your cart links. Returning via cart requires re-entering shipping details and promo.  
**Expected:** Inline promo validation on checkout with shipping data preserved and invalid code easily correctable.  
**Impact:** Extra steps and loss of checkout input; order placement itself is correctly blocked. New browser usability finding.

### UI-B05 — Duplicate category returns generic error and loses form
**Reproduction:** Add and save category. Add same category name again.  
**Actual:** Change could not be saved; generic database rejection; only Return to portal link leading dashboard.  
**Expected:** Category-specific duplicate message, keep entered value, and remain on creation form.  
**Impact:** User must navigate back and re-enter data. Duplicate protection itself passes. New browser usability finding.

### UI-B06 — Customer login clears email after incorrect password
**Reproduction:** Enter valid customer email and incorrect password. Submit.  
**Actual:** Correct error shown, but email input becomes empty. Retrying with only corrected password does not work, because email must be entered again. Verified input value was cleared.  
**Expected:** Preserve the entered email, clear password and allow immediate retry.  
**Impact:** Unnecessary repeat input. New browser usability finding.

The earlier timezone-mixing backend validation defect QA-04 remains open from integration tests; it was not newly encountered through the normal datetime-local form (normal reversed dates were blocked correctly). Thus there are seven distinct open findings across both testing rounds, including three reproduced from the first round and three new UI findings.

## 4. Detailed checkpoint log

Case IDs retain execution-order numbering. Gaps are the superseded probes. For the failed expectations, see the reproduction steps above.

| Case | Browser action / expected result | Status |
|---|---|---|
| UI-001 | Registration blank required fields blocks submit | PASS |
| UI-002 | Registration success | PASS |
| UI-003 | Wrong credentials rejected | PASS |
| UI-005 | Customer login with correct email and password | PASS |
| UI-006 | Search by name | PASS |
| UI-007 | Combined advanced filter: category, sort, players, age, duration, prices, stock | PASS |
| UI-008 | Two-unit cart total | PASS |
| UI-009 | Cart quantity update | PASS |
| UI-010 | Multiple products in cart | PASS |
| UI-011 | Remove one cart line | PASS |
| UI-012 | Missing shipping blocks checkout | PASS |
| UI-013 | Invalid promo rejected | PASS |
| UI-014 | Invalid promo preserves checkout form for correction | FAIL |
| UI-015 | Valid 10% promo recalculation | PASS |
| UI-016 | Customer purchase confirmation | PASS |
| UI-017 | Customer history detail matches paid total | PASS |
| UI-018 | Customer profile save | PASS |
| UI-019 | Customer dark mode persists on reload | PASS |
| UI-020 | Admin rejects customer credentials | PASS |
| UI-021 | Admin login | PASS |
| UI-022 | Customer order visible on admin dashboard | PASS |
| UI-023 | Blank category blocked | PASS |
| UI-024 | Admin creates category | PASS |
| UI-025 | Admin edits category | PASS |
| UI-026 | Duplicate category rejected | PASS |
| UI-027 | Duplicate category error identifies field and preserves form | FAIL |
| UI-028 | Supplier master create | PASS |
| UI-029 | Supplier master edit | PASS |
| UI-030 | Supplier account provisioned | PASS |
| UI-031 | Supplier rejects customer login | PASS |
| UI-032 | New supplier login from admin provisioning | PASS |
| UI-033 | Grant supplier additional company | PASS |
| UI-034 | Switch supplier to granted company | PASS |
| UI-035 | Revoking company restores primary company | PASS |
| UI-036 | Revoked company selector removed | PASS |
| UI-037 | New supplier product visible in storefront, out of stock | PASS |
| UI-038 | Supplier product linked to admin catalog | PASS |
| UI-039 | Admin edits supplier item price and metadata | PASS |
| UI-040 | Admin price and metadata reflected in customer catalogue | PASS |
| UI-041 | Supplier updates wholesale cost | PASS |
| UI-042 | Supplier removal disables admin reorder | PASS |
| UI-043 | Supplier availability restored | PASS |
| UI-044 | Inventory search and out-of-stock filter | PASS |
| UI-045 | Admin PO 3 x 70 = 210 and supplier queue pending | PASS |
| UI-046 | Existing order quote snapshot preserved after wholesale change | PASS |
| UI-047 | Supplier order approved | PASS |
| UI-048 | Customer still sees out of stock after supplier approval | PASS |
| UI-049 | Receipt status propagates to supplier | PASS |
| UI-050 | Received stock available to customer | PASS |
| UI-051 | Customer buys replenished game for 120 EGP | PASS |
| UI-052 | Inventory equals 2 after receipt 3 and sale 1; low at threshold 2 | PASS |
| UI-054 | Stock movement history via keyboard: receipt +3 and customer sale -1 | PASS |
| UI-055 | Inventory search and low filter preserved | PASS |
| UI-056 | New order uses changed wholesale cost | PASS |
| UI-057 | Supplier denies pending PO from queue | PASS |
| UI-058 | Admin sees denied status | PASS |
| UI-059 | Denied PO has no receipt button | PASS |
| UI-060 | Denied PO does not alter stock | PASS |
| UI-061 | Withdrawal of approved order before receipt | PASS |
| UI-062 | Withdrawal prevents admin receiving | PASS |
| UI-063 | Withdrawal removes receive control | PASS |
| UI-064 | Admin creates valid promo | PASS |
| UI-065 | Admin-created promo immediately works for customer | PASS |
| UI-066 | Promo purchase confirmed at 96 EGP | PASS |
| UI-067 | Admin disables promo | PASS |
| UI-068 | Inactive promo rejected | PASS |
| UI-069 | Remove last cart item | PASS |
| UI-070 | Promo usage report reflects 1 order and 96 EGP | PASS |
| UI-071 | Admin report Sales | PASS |
| UI-072 | Admin report Top customers | PASS |
| UI-073 | Admin report Best sellers | PASS |
| UI-074 | Admin report Pending supplier orders | PASS |
| UI-075 | Admin creates product with two suppliers | PASS |
| UI-076 | Nonexistent image filename rejected | FAIL |
| UI-077 | Admin product assigned to supplier appears in supplier catalogue | PASS |
| UI-078 | Admin deactivates product | PASS |
| UI-079 | Inactive admin product hidden from customer search | PASS |
| UI-080 | Reactivated product appears again | PASS |
| UI-081 | Admin resets supplier password | PASS |
| UI-082 | Existing supplier session revoked after password reset | FAIL |
| UI-083 | Old password rejected after reset | PASS |
| UI-084 | New supplier password accepted | PASS |
| UI-085 | Admin profile edit | PASS |
| UI-086 | Admin dark theme applied | PASS |
| UI-087 | Supplier dark theme applied | PASS |
| UI-088 | Max product price accepted by customer filter | FAIL |
| UI-089 | Mobile customer home no document overflow | PASS |
| UI-090 | Mobile admin dashboard no document overflow | PASS |
| UI-091 | Mobile supplier dashboard no document overflow | PASS |
| UI-092 | Mobile customer catalogue no document overflow | PASS |
| UI-093 | Mobile inventory no document overflow | PASS |
| UI-094 | Multiple suppliers require selection before reorder | PASS |
| UI-095 | Correct selected supplier opens PO form | PASS |
| UI-096 | Multi-line PO created | PASS |
| UI-097 | Supplier sees two PO lines | PASS |
| UI-098 | Cancel arrival dialog leaves approved order | PASS |
| UI-099 | Admin receives multiple lines | PASS |
| UI-100 | Received order cannot be received again | PASS |
| UI-101 | Collections category link filters storefront | PASS |
| UI-102 | Out of stock product cannot be added | PASS |
| UI-103 | Browser blocks quantity above stock | PASS |
| UI-104 | Valid quantity after oversized attempt | PASS |
| UI-105 | Customer logout removes account | PASS |
| UI-106 | Duplicate customer registration rejected with useful error | PASS |
| UI-107 | Supplier logout | PASS |
| UI-108 | Other supplier cannot see QA orders | PASS |
| UI-109 | Other supplier direct order access denied | PASS |
| UI-110 | Other customer cannot access QA customer order | PASS |
| UI-111 | Admin logout | PASS |
| UI-112 | Customer incorrect-password form retains entered email | FAIL |
| UI-114 | Supplier negative wholesale cost blocked by browser | PASS |
| UI-115 | Admin min/max player range client validation | PASS |
| UI-116 | Admin promo reversed dates rejected | PASS |

## 5. Persisted data confirmed in MySQL

| Record | Final persisted result |
|---|---|
| Customer order #25 | Completed / Paid, EGP 1,125, HAVEN10 |
| Customer order #26 | Completed / Paid, EGP 120, no promo |
| Customer order #27 | Completed / Paid, EGP 96, BROWSER20 |
| PO #4 | RECEIVED, 1 line, 3 units, EGP 210 |
| PO #5 | DENIED, 1 line, 2 units, EGP 150 |
| PO #6 | DENIED, 1 line, 1 unit, EGP 75 |
| PO #7 | RECEIVED, 2 lines, 4 units, EGP 279.98 |
| QA Browser Expedition | Stock 3 = 0 + 3 − 1 − 1 + 2 |
| QA Admin Board | Stock 2 = 0 + 2 |

No browser-generated product names or account emails exist in original live database. Original servers responded at 5101–5103. Test server logs and database verification are in `docs/qa-ui-2026-12-17/`. The isolated test schema is retained for DBeaver inspection.

## 6. Visual and accessibility observations

Dark mode verified in three portals; customer preference survived reload. Five narrow-screen layout spot checks measured actual document widths (319 or 390 CSS pixels) and no overflowing document or completed broken images. Wide tables have internal horizontal scrolling. The inventory movement link was difficult to activate by pointer at narrow width but keyboard Enter opened it, and the correct movement data and return filters were verified. This is an observation, not yet a confirmed cross-browser defect. Accessible headings, labeled controls, native validation, and keyboard activation were observed; this is not complete WCAG certification.

## 7. Remaining limits and release recommendation

- Tested browser is the available in-app browser, not exhaustive Microsoft Edge/Chrome/Safari comparison or physical mobile devices.
- Detailed exhaustive screen-reader/keyboard-only/accessibility auditing, performance/load, security penetration testing, every alternate filter and extreme boundary, and every possible permutation remain outside this pass. No real payment gateway is present; payments were simulated.
- No application fixes were made. The original fixture data was protected; test database and server logs retained for investigation.
- Core end-to-end workflow passes, but the six browser findings and prior unhandled timezone issue require triage, fix and retesting before unconditional final QA sign-off.
