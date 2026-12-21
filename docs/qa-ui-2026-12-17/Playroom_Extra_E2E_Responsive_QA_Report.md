# Playroom — Extra End-to-End and Responsive QA

**Date:** 17 December 2026  
**Method:** Browser interaction as customer, administrator and supplier, using real UI controls and isolated MySQL QA fixture. The live database and original portals on ports 5101–5103 were not altered.

## 1. Additional cross-portal scenarios

| ID | Scenario | Actual result | Status |
|---|---|---|---|
| E01 | Customer opens checkout with price 120; admin updates to 130 before payment | Stale checkout rejected; no automatic payment; error says total changed | Pass |
| E02 | Customer returns to cart and completes updated checkout | Cart total 130; order #28 completed and paid 130 | Pass |
| E03 | Open older order after price change | Order #26 retains original 120 | Pass |
| E04 | Admin deactivates product in customer's open checkout | Payment rejected | Pass |
| E05 | Supplier checks product after admin deactivation | Hidden by store | Pass |
| E06 | Admin checks inactive product inventory and restores product | Physical stock remains two; reorder disabled when inactive; supplier item available on reactivation | Pass |
| E07 | Supplier reprices item while admin has a draft PO open | PO #8 sent at new price 90 per unit rather than displayed 75, without explicit acceptance | Fail |
| E08 | Supplier checks submitted order price | Same persisted 90 × 2 = 180 | Pass |
| E09 | Supplier approves, admin opens order, supplier withdraws before admin confirms | Stale receipt rejected; stock remains 2; PO #8 denied | Pass |
| E10 | Supplier removes item while admin drafts replacement order | Draft rejected, no PO created | Pass |
| E11 | Supplier restores availability | Supplier item available again | Pass |
| E12 | Two independent customers open checkout before first buyer takes last two units | Order #29 paid 260; second shopper blocked; inventory 0 | Pass |
| E13 | Second shopper removes unavailable line on small mobile and completes remaining available line | Order #30 completed and paid 1,250; verified persisted | Pass |
| E14 | Tablet customer reviews HAVEN10 then admin disables it before payment | Promo rejected; no order created; promo restored afterwards | Pass |
| E15 | Mobile admin reorders four units and supplier approves on tablet | PO #9 recorded 4 × 90 = 360 and approved | Pass |
| E16 | Mobile administrator confirms delivery of tablet-approved PO #9 | Browser control stalled at confirmation action. No receipt POST or receipt date; stock remains 0. | Blocked |
| E17 | Customer sees replenished stock from PO #9 after mobile receipt | Dependent on E16 | Not executed |

Separate usability expectations tested: stale checkout error preserves shipping and offers re-review (failed); cart/checkout preemptively blocks inactive line (failed). Initial snapshots on two mobile actions were captured before navigation settled, then order confirmation and persisted records verified the pass.

## 2. Defects / improvements

### EXT-01 — Supplier quote can change after admin reviews a draft order

**Severity:** High (commercial accuracy); **Status:** Open.

**Steps:**
1. Admin opens reorder form for QA Browser Expedition. Wholesale is EGP 75; enter 2 units.
2. Supplier changes wholesale price to EGP 90 in another session.
3. Without refreshing the draft, admin clicks Send order.

**Actual:** PO #8 created at EGP 90/unit, total EGP 180, instead of the reviewed EGP 150. No prior warning or new confirmation. Supplier sees final quote correctly.

**Expected:** Reject stale quote or present changed line totals and require admin acceptance before creation. Existing historical POs must keep their stored quotes.

**Impact:** Administrator may commit to a higher purchase cost than reviewed.

### EXT-02 — Checkout allows payment action for known unavailable cart lines

**Severity:** Medium (workflow); **Status:** Open.

**Steps:** Customer adds in-stock product. Admin deactivates it. Customer goes back to cart and clicks Checkout.

**Actual:** Cart says Adjust or remove this item and disables Update, but enables Checkout. Checkout shows unavailable product in total and enables Place order. Only payment submission rejects it.

**Expected:** Identify unavailable line explicitly, block checkout/payment upfront and offer remove/adjust controls. Preserve other cart lines.

**Impact:** The backend correctly prevents invalid purchase, but customer is allowed through an invalid workflow and asked for delivery information unnecessarily. The same cart behavior was observed on last-stock exhaustion.

### EXT-03 — Stale checkout price recovery loses entered delivery data

**Severity:** Medium (usability); **Status:** Open.

**Steps:** Open checkout with product priced EGP 120, enter shipping. Admin changes to 130. Customer tries Place order.

**Actual:** Correct rejection: The total changed. Review the order again before paying. Generic error page offers Return to shop and Your cart; user must reopen checkout and re-enter shipping.

**Expected:** Remain on checkout, preserve shipping, expose old/new totals and require explicit review before payment.

**Impact:** Price protection works but recovery is unnecessarily disruptive. Related to earlier invalid-promo recovery defect BUG-04; consider one common inline validation solution.

### Responsive usability observation — Wide tables require horizontal scroll

On narrow mobile, some cart, inventory, supplier, reporting and order tables extend well beyond their scroll containers. Columns such as quantity, wholesale cost, total and actions cannot be viewed together. At tablet size, inventory, supplier master and reorder form still required a small horizontal scroll. Actual horizontal scrolling on mobile reorder was verified: scroll position advanced approximately 356 CSS pixels, exposing quote columns. The container has no explicit tabindex; additional keyboard and touch accessibility review is recommended. This is not a confirmed broken scroll mechanism or an assertion that internal scrolling is inherently wrong.

Suggested improvement: responsive cards or prioritized visible columns on mobile, sticky row identity/actions, and a visible horizontal scroll hint where table format must remain.

## 3. Responsive coverage

Requested viewport overrides were 320×700, 390×844 and 700×900. The browser's actual measured CSS dimensions were 355×778 (small mobile), 433×938 (larger mobile), and 778×1000 (tablet) due to browser scaling. Actual measurements, not nominal sizes, are the basis of results.

| Portal | Viewed screen types | Result |
|---|---|---|
| Customer | Larger-mobile cart | No document overflow; cart table internally scrolls |
| Customer | Small-mobile cart, checkout, confirmation, history, home, catalogue, expanded filters | No document overflow; cart/history internally scroll |
| Customer | Tablet catalogue, detail, cart, checkout | No document overflow; checkout side-by-side and controls usable |
| Admin | Tablet sign-in; mobile/tablet dashboard, product list, add/edit product, inventory, movements, reorder, PO details/list, supplier master/add/edit/account/company access, category list/add, promo list/add, profile, five reports | No document overflow; several wide tables scroll internally, including inventory, supplier master and PO draft at tablet width |
| Supplier | Mobile/tablet login, dashboard, order detail, add item, wholesale price form | No document overflow; order queue/catalogue/detail scroll internally on phone |

71 page/viewport measurements observed; all reported document scroll width at or below actual viewport width and no completed broken images at measurement time. This does not mean every column is visible without swiping, or that every page has been exhaustively checked for contrast, physical touch targets or clipping.

Representative screenshots were visually inspected in the browser: mobile cart, expanded filters, mobile reorder form (before/after horizontal scroll), tablet checkout, tablet admin dashboard and tablet supplier order detail.

Actual responsive interactions passed: small-mobile cart removal, completed customer purchase; tablet promo review and rejected stale discount; mobile reorder creation, tablet supplier approval. Mobile receipt confirmation could not complete because the browser automation timed out with the tab unresponsive; neither receipt POST nor stock change was observed. Viewport reset was attempted but also timed out.

## 4. Persisted evidence

| Record | Observed in database |
|---|---|
| Customer #28 | Completed/Paid EGP 130; 1 × product 23 |
| Customer #29 | Completed/Paid EGP 260; 2 × product 23 |
| Customer #30 | Completed/Paid EGP 1,250; 1 × product 1 |
| PO #8 | Denied; approval and denial timestamps present; received date null |
| PO #9 | Approved via approved_at timestamp; underlying status PENDING; no received date |
| Product 23 | 0 on hand, retail EGP 130 |
| Product 24 | 2 on hand, retail EGP 99.99 |

Product 23 stock reconciles: 3 opening QA units − 1 (order 28) − 2 (order 29) = 0. Stale rejected orders did not change stock. PO #9 remains approved, unreceived.

## 5. Sign-off

New critical path concerns: stale wholesale price commitment, invalid cart progressing to checkout and recovery of changed totals. Backend stale-stock, order status and stale retail protections passed. Existing defects from previous QA remain open; no fixes were applied.

Future QA requirement: always include mobile/tablet responsive testing and end-to-end checks across portals, including stale state, totals, inventory, permissions and reports.

Scope remaining: mobile receipt/modal interaction retest; PO #9 receipt then customer purchase; physical iOS/Android/tablet testing, landscape and cross-browser matrix, exhaustive touch/keyboard/accessibility audit, true simultaneous load testing beyond prior integration checks. No claim of production readiness.
