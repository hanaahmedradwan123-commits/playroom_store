# Test results

Executed on 15 December 2026 using Python 3.14, Flask, MySQL Community Server 8.0.46 and Chromium. Browser captures and integration checks used a disposable schema seeded from the published DDL and DML. Chromium completed a sample purchase before the integration checks. The transcripts record the executed checks and the appendix shows the storefront under its playroom. branding.

| ID | Requirement and scenario | Expected | Actual | Result |
| --- | --- | --- | --- | --- |
| DB01–03 | D2 duplicate account email, category name and promo code | Unique constraint rejects each | All three returned MySQL 1062 | Pass |
| DB04–05 | D2 missing product name, missing referenced category | Required field and FK errors | MySQL 1048 and 1216 | Pass |
| DB06–13 | D2 negative price, stock or threshold, zero quantity, invalid players, age, duration or promo percentage | Each CHECK rejects the write | All eight returned MySQL 3819 | Pass |
| DB14 | D2 expiry earlier than start | CHECK rejects the write | MySQL 3819 | Pass |
| DB15–18 | D2 duplicate cart, cart line, order line or payment | Unique key rejects each | All four returned MySQL 1062 | Pass |
| DB19–20 | D2 cart or order created for an admin | Customer-role triggers reject both | MySQL 1644 for each | Pass |
| DB21–24 | D2 wrong supplier, invalid status, receipt on creation, duplicate receipt | Constraints/triggers reject each | MySQL 1644 or 3105 | Pass |
| C01 | C1 register, duplicate, malformed email, wrong password, edit profile and sign out | Valid writes succeed. Invalid input and guessed admin role are rejected or ignored as appropriate | Customer persisted with CUSTOMER role, invalid operations returned 401/409/422, changes visible after redirect | Pass |
| C02 | C2 name, category, price, players, age, duration and availability filters; inactive product detail | Matching active game only; inactive detail hidden | Terra Nova matched, unrelated game omitted, inactive detail returned 404 | Pass |
| C03 | C3 add, change and remove quantity, stock checks and empty cart | Cart changes reflect current availability. Stock is unchanged by cart edits. | Cart operations succeeded, inactive and insufficient stock were rejected and empty checkout returned 422 | Pass |
| C04 | C4 valid promo, no promo, malformed/unavailable, expired, future and inactive promos | Valid orders commit once and invalid promos cannot finish | Two successful orders; four invalid promo responses, stock correct | Pass |
| C05 | C5 order history after product and promo changes; different customer requests order | Historical name, amount and promo remain; other customer gets no order | Expected snapshot visible, cross-account request returned 404 | Pass |
| A01 | A1 product add, invalid price, edit, deactivate | Valid data saves; invalid price rejected | Product saved and then deactivated; invalid price returned 422 | Pass |
| A02 | A2 low-stock and out-of-stock screens | Filtered pages render using stock | Both pages returned 200 and rendered in Chromium | Pass |
| A03 | A3 supplier add/edit, wrong supplier, multi-line order, receipt, duplicate and empty receipt | Creation leaves stock unchanged. Receipt increases once. Invalid receipt fails. | Multi-line receipt applied once; wrong supplier, duplicate and empty receipt returned 422 | Pass |
| A04 | A4 promo create, edit and reactivate | Selected status persists | Create, edit and reactivation succeeded | Pass |
| A05 | A5 all five database reports | Each route renders from live data | All five returned 200 in Flask and Chromium | Pass |
| A06 | A5 reporting with failed, pending and cancelled fixtures | Sales, customer rankings, best sellers and promo usage remain unchanged | Adding a failed payment to a completed order, a pending payment to a pending order, and a paid payment to a cancelled order left all four reports unchanged | Pass |
| A07 | A3 simulated supplier quotes | Save the computed quote and reject manually edited prices | Supplied request price was ignored and direct price editing returned MySQL 1644 | Pass |
| TX01 | D3 two customers pay for the last unit | One succeeds | One 302 and one 422; one new order and stock zero | Pass |
| TX02 | D3 two admins confirm one receipt in parallel | One receipt increases stock once | One 302 and one 422; stock increased by 12, once | Pass |
| TX03 | D3 injected payment failure after stock updates | Entire checkout rolls back | Order and payment counts unchanged, stock restored, cart retained | Pass |
| UI01 | 41 Chromium customer and admin captures, including mobile and dark mode | Links and rendered pages load without broken images, failed requests or horizontal document overflow | All captures succeeded. No page exceptions, failed responses, broken images or document overflow. | Pass |

Test scope covers local single-server operation. Browser layouts were checked at desktop 1500 × 960 and mobile 390 × 844. The separate screenshot directory contains the rendered views and the MySQL command output.
