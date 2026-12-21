# Playroom consolidated remediation — 21 December 2026

## Changes and targeted verification
| ID | Resolution | Verification |
|---|---|---|
| PR-01 | Shared phone validation; field feedback and retained form values | Automated registration and admin supplier validation |
| PR-02 | Complete email structure, domain suffix and inline errors; local QA .test supported | Automated incomplete domain and valid .org |
| PR-03 | Responsive select sizing and touch-friendly multi-selection | Sampled admin/customer/supplier controls at mobile/tablet sizes; real physical touch devices not tested |
| PR-04 | Specification examples, units, range hints on admin and supplier forms | Automated rendered hints |
| PR-05 | Player range validation and customer price range validation | Automated invalid range |
| PR-06 | Positive retail and wholesale prices; unknown retail price stays nullable | Automated rejected zero |
| PR-07 | Wrapping multiline and unbroken product description | Isolated 1750-character description, 320/390/768/1024 widths; zero document overflow |
| PR-08 | Password-hash-bound signed session; reset revokes existing sessions | Automated reset, previous session redirect, new password |
| PR-09 | Maximum EGP 99,999,999.99; inline filter errors | Automated maximum and reversed range |
| PR-10 | Existing local image file required | Automated nonexistent filename rejection |
| PR-11 | Inline checkout promo error, address retained | Automated invalid code and retained address |
| PR-12 | Category-specific duplicate error, retained form | Automated duplicate |
| PR-13 | Login email retained, password cleared | Automated incorrect login |
| PR-14 | Reject timezone offsets, Cairo local date rule | Automated mixed timezone |
| PR-15 | Review same wholesale quote atomically, reject stale draft, retain quantities; calculated total | Automated stale price rollback, fresh acceptance and recorded cost |
| PR-16 | Unavailable line blocks checkout and order submit | Automated deactivation |
| PR-17 | Stale totals return inline with address and new totals | Automated price change |
| PR-18 | Effective scheduled/active/expired/inactive statuses; usage | Automated plus live HAVEN10/PAST15 expired, NEXT20 scheduled, PAUSED5 inactive |
| PR-19 | Promo format, duplication and inline field-specific errors | Automated duplicate and invalid characters |
| ER-01 | Actual low sellable stock badge 1–5; out of stock at zero | Automated threshold 5 after purchase |
| ER-02 | Downward corrections reason/confirmation with audited old/new quantities; increases route to PO | Automated equal, decrease, stale, negative, increase, approvals, receipt, double receipt |
| ER-03 | Empty-only deletion, recheck and FK guard | Automated linked/empty category |
| ER-04 | Strict validity window, optional total/per-customer limits, paid usage, atomic redemption | Automated per-customer, successful redemption, concurrent last redemption |

New focused suite: `tests/run_qa_remediation_mac.py` -> `tests/qa_remediation.py`, passed on fresh isolated schema boardgame_haven_test_20261221_081143_ffe6. Existing broader integration suite (updated for quote-review fields and pending supplier approval) passed on fresh isolated schema boardgame_haven_test_20261221_081237_e67d, including concurrent checkout and receipt, order rollback, supplier denial and withdrawal, access, and reports. Neither test suite used the live database. The additive migration was applied to the live schema; counts remained 178 products, 24 orders, 7 suppliers and 4 promos. No existing record was deleted or rewritten. Old signed-in sessions require one reauthentication. No full physical-device or every-control browser matrix completed.

Source: consolidated bug reports and enhancements version 1.2, 19 defects and 4 enhancements.
