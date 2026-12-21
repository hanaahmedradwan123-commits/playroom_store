# Design and requirements

## Business requirements and implementation

| ID | Workflow and implementation |
| --- | --- |
| A1 | Admin products, search, add and edit, category, multiple suppliers, image filename, and active status. |
| A2 | Inventory computes availability from stock. Out means zero. Low means positive stock at or below the reorder threshold. Available includes low stock. New stock comes in through receiving. |
| A3 | Admins send multi-item purchase orders with locked unit prices. The assigned supplier approves the order. At delivery the admin confirms receipt, records the receiving actor and adds stock atomically. |
| A4 | Promo forms validate dates and percentages. Checkout checks active flag and inclusive dates. Usage groups historical redeemed codes under the current promotion identity. |
| A5 | Sales, top customers, best sellers, pending supplier orders and promo usage use live joins and aggregates. Sales-based totals require a completed order and a paid payment. |
| C1 | Customer registration creates a cart in the same transaction. Email is unique. Authentication checks Werkzeug hashes and session-based access. Profile edits stay scoped to the signed-in account. |
| C2 | Public catalogue and individual game details. Filters map to category, price bounds, player interval, age, duration and stock. Optional game data is shown only when known. |
| C3 | Persistent cart locks its parent on add, update and removal. The composite key prevents duplicate rows. Cart quantities never reserve stock. |
| C4 | Review recalculates a quote. Payment revalidates the quote, locks products, records snapshots, inserts the payment, adjusts stock and clears the cart atomically. |
| C5 | History joins each order with its payment and uses stored names, prices and promo snapshots. Customer ownership appears in the order query. |
| D1 | Thirteen base relations in 3NF under the functional dependencies below. |
| D2 | Domains, keys, checks and cross-table triggers. |
| D3 | Transaction boundaries and locking for checkout and supplier receipt. |

## Business rules

BR01 A user has one role. BR02 Every product has one category. BR03 A product can be sourced from multiple suppliers. The admin product form requires at least one supplier. BR04 Every product has a current price, stock count and reorder level. BR05 Each customer has at most one cart in the database, with one created per new customer in Flask. BR06 A cart may contain many products and may be empty.

BR07 A customer may place many orders. BR08 Committed purchase orders contain at least one product. BR09 Each order may redeem one promo. BR10 Each promo can be redeemed repeatedly while eligible. BR11 Each completed order has one simulated payment. BR12 Only successful checkout reduces stock through the website.

BR13 Every supplier order has one supplier. BR14 A valid supplier order has at least one line, and each line's product must be linked to its supplier on creation and receipt. BR15 Receipt increases stock. BR16 Receipt can succeed once per supplier order. BR17 Orders keep sale names, prices, codes and discount percentages. BR18 Stock cannot go negative. BR19 Line quantities are positive integers. A new supplier order records the creating admin, and a new receipt records the receiving admin. Legacy orders can have unknown audit actors.

BR20 Admin pages require the ADMIN role. BR21 Customer sessions scope access to owned data. Supplier sessions scope access to the assigned supplier's listings and purchase orders. BR22 Foreign keys prevent orphan records. BR23 The minimum player count cannot exceed the maximum. BR24 Player counts, age and duration must be meaningful and may be unknown for puzzles. BR25 Promo discounts span 0.01–100.00 percent. BR26 The end cannot precede the start. BR27 Only active products are purchasable. BR28 Sales-based reports count only completed orders with paid payments. BR29 A unique foreign key prevents multiple payments. BR30 Failures roll back the entire change. Supplier order lines preserve the listed wholesale price or a demo estimate at creation and identify its source.

## Conceptual relationships

The rectangles represent entities and diamonds represent relationships. Maximum ratios are written next to the associated side. Double lines represent total participation. Attribute plates show the ovals and underlined keys. The four M:N relationships become associative relations at the logical stage. Cart subtotal and stock status are computed in the website, so the ERD has no stored attributes for those values.

| Relationship | Side 1 participation | Side 2 participation | Enforcement |
| --- | --- | --- | --- |
| User owns cart | User 0..1, customer only | Cart 1..1 | Unique FK, customer insert trigger, registration transaction |
| User places order | User 0..N, customer only | Order 1..1 | FK, customer insert trigger |
| Category classifies product | Category 0..N | Product 1..1 | Required FK |
| Supplier supplies product | Supplier 0..N | Product 0..N in SQL | Junction table with a composite key and two foreign keys. The product form requires a supplier. |
| Cart selects product | Cart 0..N | Product 0..N | Cart-item composite key, two FKs |
| Order purchases product | Order 1..N | Product 0..N | Order-item composite key, two FKs, checkout transaction |
| Order has payment | Order 0..1, exactly one paid payment when checkout completes | Payment 1..1 | Payment's unique FK and checkout transaction |
| Order redeems promo code | Order 0..1 | Promo code 0..N | Nullable FK, snapshot check |
| Supplier order is sent to supplier | Supplier 0..N | Supplier order 1..1 | Required FK |
| Supplier order replenishes product | Supplier order 1..N | Product 0..N | Composite key, two FKs, supplier match trigger and creation transaction |
| Admin creates supplier order | Admin 0..N | Supplier order 0..1 in SQL, one for new orders | User FK and role check; NULL is retained for legacy orders |
| Admin receives supplier order | Admin 0..N | Supplier order 0..1 | User FK and role check at receipt |
| Supplier has portal account | Supplier 0..1 | Supplier-role user 1..1 | Unique supplier ID on the user and a role constraint |
| Supplier account approves purchase order | Supplier account 0..N | Supplier order 0..1 | User FK and trigger that checks the account belongs to the assigned supplier |

## Relations, attribute semantics and functional dependencies

An arrow denotes a functional dependency. In each row, each listed candidate key determines all remaining attributes of its relation. The first listed key is primary. Attributes with question marks allow NULL.

| Relation | Candidate keys | Non-key attributes and purpose |
| --- | --- | --- |
| users | user_id, email | first_name and last_name for profile and reports, phone? for contact, password_hash for verification, role for authorization |
| categories | category_id, category_name | category_name identifies the shop grouping when category_id is the lookup key |
| suppliers | supplier_id | supplier_name, email?, phone?, address? identify and describe the procurement contact |
| products | product_id | category_id links classification. product_name, description and image_path? describe the listing. price, stock_quantity, reorder_level and is_active drive sales and inventory. min_players?, max_players?, min_age? and play_time? describe game requirements. |
| product_suppliers | product_id + supplier_id | Key-only junction. Each row identifies one valid sourcing relationship. |
| carts | cart_id, customer_id | customer_id identifies the cart owner and is independently unique |
| cart_items | cart_id + product_id | quantity records how many units the customer intends to buy |
| orders | order_id | customer_id identifies the owner, promo_id? identifies the promotion, order_date records purchase time, shipping_address is the delivery snapshot, order_status distinguishes completed, pending and cancelled orders, and applied_discount_percent and applied_code? preserve the discount terms at sale |
| order_items | order_id + product_id | quantity, unit_price and purchased_name record the purchased units, price and product name at sale |
| payments | payment_id, order_id | payment_date records the payment attempt time, amount is the simulated amount, and payment_status distinguishes paid, failed and pending payments. payment_method is a generated constant. |
| promo_codes | promo_id, code | discount_percent, start_date, end_date and is_active describe when the percentage applies |
| supplier_orders | supplier_order_id | supplier_id identifies the vendor. The order records the admin who created it, the supplier account and approval time, and the admin and time of receipt where available. The virtual receipt status reflects stock delivery. |
| supplier_order_items | supplier_order_id + product_id | quantity specifies units requested; unit_cost saves the per-unit cost; cost_source records whether the cost was listed, estimated, or historical. |

**1NF.** A row holds one fact at the relation's grain. A cart, order or supplier order may involve many products, so each lists products in its own child relation. Each field holds one value. A shipping address is a single delivery label because the application has no need to query its components.

**2NF.** Relations with single-attribute candidate keys cannot have partial key dependencies. The junction product_suppliers has only its composite key. In cart_items, quantity depends on the cart and product together. In order_items, sale quantity, unit price and name depend on the order and product together because the catalogue can change between orders. In supplier_order_items, quantity, saved unit cost and cost source depend on the supplier order and product together.

**3NF.** The table above lists the business FDs. The determinants are candidate keys. Category and supplier details stay in their relations. The current promo percentage depends on the current code, while the applied percentage describes a sale identified by order_id. A historical unit price and name belong to the sale. A payment amount is an accounting fact that can be reconciled to its order calculation. The payment method domain has one currently supported value. Under a strict FD interpretation a constant is determined by the empty set, so payment_method is implemented as a generated constant in the final schema and is not an independently stored non-key attribute. Likewise, supplier order status is a virtual value derived from the receipt date.

The supplier_price_estimates view computes a demo price range and midpoint from current catalogue price and supplier identity. This view has no independent stored rows. The committed supplier line stores its own quote and provenance as a historical fact about that order and product. Later catalogue changes affect future quotes only.

**Informal design guidelines.** The definitions give each relation a single grain. Changing a supplier phone updates one supplier row. Deleting a cart item leaves the product and purchases intact. Inserting a new category requires no product. Optional puzzle facts, supplier contact information and promo references use NULL when they do not apply or are unknown. Decomposing order headings and lines on order_id gives a lossless reconstruction via the PK–FK join. Join matching keys to avoid spurious pairings such as combining a line from one order with the payment for another.

## Constraints and triggers

InnoDB enforces required values, finite domains, positive quantities, ranges, unique keys and valid references. Monetary fields use DECIMAL, phone numbers use VARCHAR, and lifecycle dates use DATETIME. Historical data relationships default to restricted deletion. Deleting a cart cascades only to that cart's lines. Products and promo codes can be deactivated in the app. Admin pages expose no mutations for committed order/payment rows. Direct database writes outside the app require trusted administrative access and adherence to transaction rules.

| Trigger | Event | Expected effect and examples |
| --- | --- | --- |
| cart_customer, cart_customer_update | Before carts insert and update | A customer cart is accepted. An admin's cart is rejected at the cross-table role check. |
| order_customer, order_customer_update | Before orders insert and update | A customer may own a sale. An admin may not. |
| users_keep_referenced_role | Before users update | Protects role-specific ownership and historical admin references. |
| supplier_line_match | Before supplier_order_items insert | Verifies the available product-supplier pair and unapproved state, then saves the current wholesale quote. |
| supplier_line_update, supplier_line_delete | Before supplier_order_items update and delete | Enforces eligibility for edits. Quotes are protected against manual changes, and received order lines are protected against edits and removal. |
| supplier_pending | Before supplier_orders insert | Requires an admin creator and rejects orders inserted as already received. |
| supplier_receipt | Before supplier_orders update | Accepts approval from the assigned supplier account for a nonempty order. Receipt requires that approval, an admin receiver, valid supplier links and priced lines. Stock increases once in the receipt transaction. |

The website has native field validation with required, type, length and numeric limits. JavaScript checks player and date ranges and prompts for confirming a delivery. Flask validates all submitted inputs, authorizes each operation from the role or owner, checks the CSRF token on POST, and uses parameterized values. The application account must retain strict MySQL mode during ordinary operation. MySQL applies independent data validation. Foreign keys enforce the child-to-parent direction. The application's transactional writes establish nonempty orders and payments, and direct test writes demonstrate which constraints are independently applied.

## Transactions and reports

Checkout locks the customer's cart, reads the authoritative product rows with locking reads, validates availability and checks the optional promo. Subtotal is the sum of quantity × historical unit price. Final payable amount is rounded half up to two EGP decimal places after the percentage discount. Flask compares the reviewed amount with the server total before placing the order. It inserts the header and lines, reduces stock, creates one payment and clears the cart, then commits. An error after the stock updates rolls all of these back. Cart changes use the same parent lock.

Receiving locks the supplier order and its product rows and verifies the state and supplier. The database trigger increases stock as part of the transition to RECEIVED. The application never issues a separate increment for that receipt. In both workflows row locks isolate competing writers. InnoDB commits the related changes together and retains committed data. A deadlock or database error rolls the transaction back and surfaces a retryable message.

The sales query groups completed orders with paid payments by order date, with count, sum, average, min and max. The customer report ranks total paid amounts, and best sellers rank settled quantities by product identity. Promo usage counts coupons on paid, completed orders and preserves the redeemed label, while a left join keeps unused promos visible. The pending report groups supplier order headers with optional lines. The dashboard revenue uses the same paid-sale rule.
