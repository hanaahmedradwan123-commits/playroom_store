# 🎲 Playroom | BoardGame Haven

<div align="center">
  <img src="website/static/images/playroom-living-hero.jpg" alt="Playroom storefront hero artwork" width="100%" />

  <h3>Play together. Shop smarter. Manage everything in one place.</h3>
  <p><strong>Alexandria National University</strong> · Faculty of Engineering · Introduction to Database Systems · Fall 2026</p>
  <p>
    <img alt="Python" src="https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white" />
    <img alt="Flask" src="https://img.shields.io/badge/Flask-182C3C?style=for-the-badge&logo=flask&logoColor=white" />
    <img alt="MySQL" src="https://img.shields.io/badge/MySQL-F59E0B?style=for-the-badge&logo=mysql&logoColor=white" />
    <img alt="Three connected portals" src="https://img.shields.io/badge/3%20Connected%20Portals-8B5CF6?style=for-the-badge" />
  </p>
  <p><a href="#-our-team">Our Team</a> · <a href="#-three-connected-portals">Portals</a> · <a href="#run-locally-on-windows">Getting Started</a> · <a href="#run-tests">Testing</a></p>
</div>

## 🧩 About the project

**Playroom (BoardGame Haven)** is an academic e-commerce platform for physical board and card games, including a shared Egyptian-market catalog. Customers browse games, manage their carts and wishlists, and complete simulated checkout. Administrators manage the store's products, stock, suppliers and reports. Suppliers manage listings and respond to purchase orders. All three portals share a single MySQL database, with separate sign-in sessions.

## 🎨 Inside the Playroom storefront

<table>
  <tr>
    <td width="50%"><img src="website/static/images/playroom-collections-atlas.jpg" alt="Playroom website collections artwork" width="100%" /></td>
    <td width="50%"><img src="website/static/images/playroom-mood-grid.jpg" alt="Playroom website mood-based browsing artwork" width="100%" /></td>
  </tr>
  <tr>
    <td align="center"><strong>Explore the collections</strong></td>
    <td align="center"><strong>Find your game-night mood</strong></td>
  </tr>
</table>

*Original visual assets from the Playroom website, stored in this repository.*

## 🛍️ Three connected portals

| Portal | What you can do | Local entry point |
| --- | --- | --- |
| 🟣 **Customer Website** | Browse categories and products, build a wishlist and cart, apply promo codes and place orders | [Open shop](http://127.0.0.1:5101/) |
| 🟠 **Admin Dashboard** | Manage inventory and suppliers, create purchase orders and track sales | [Open admin](http://127.0.0.1:5102/admin/login) |
| 🟢 **Supplier Dashboard** | Manage listings and wholesale prices; approve or deny purchase orders | [Open supplier](http://127.0.0.1:5103/supplier/login) |

**One shared database:** Supplier approvals and stock receipts update the inventory used by customer checkout. See the [database design](docs/design.md), [ERD](docs/erd/conceptual_erd.svg) and [relational schema](docs/erd/relational_schema_diagram.svg).

## 👥 Our team

| Team member | Student ID | Assigned project component | GitHub |
| --- | --- | --- | --- |
| **Hana Ahmed** | 2304081 | Backend, integration, setup and testing | [@hanaahmedradwan123-commits](https://github.com/hanaahmedradwan123-commits) |
| **Bouthina Mohamed** | 2304065 | Database design, SQL, ERD and migrations | [@bosywahab818-a11y](https://github.com/bosywahab818-a11y) |
| **Jana Bassem** | 2304066 | Admin and supplier dashboards | [@janabassem99](https://github.com/janabassem99) |
| **Farida Mohamed** | 2304245 | Customer website and product catalog | [@farida596](https://github.com/farida596) |

AI assistance was used to generate and test the draft under the instructor authorization reported by the project requester. The team reviews each assigned component and records actual contributions in its commit history.

---

## Run locally on Windows

1. Install Python 3.11 or newer, MySQL 8.0.16 or newer in the 8.0 series, and the MySQL command-line client. Start MySQL. From this directory, open a PowerShell terminal.
2. On a server where the project schema does not yet exist, sign in as a database administrator. Substitute the MySQL client path if it is absent from PATH.

   ```powershell
   mysql -h 127.0.0.1 -u root -p --default-character-set=utf8mb4
   ```

   In the MySQL client, load the two scripts in this order. The DDL fails if the schema already exists. The DML is a one-time seed. It uses a transaction and fixed IDs.

   ```sql
   SOURCE database_DDL.sql;
   SOURCE database_DML.sql;
   SELECT COUNT(*) FROM boardgame_haven.orders;
   ```

   A fresh seed returns 24 orders. Create a local application account as the database administrator. Replace the example password with a unique password. The checkout and receiving statements use the data privileges below. Creating the triggers already happened under the DDL owner.

   ```sql
   CREATE USER 'boardgame_app'@'127.0.0.1' IDENTIFIED BY 'replace-this-password';
   GRANT SELECT, INSERT, UPDATE, DELETE ON boardgame_haven.* TO 'boardgame_app'@'127.0.0.1';
   EXIT;
   ```

3. Create the virtual environment and application configuration.

   ```powershell
   python -m venv .venv
   ./.venv/Scripts/python -m pip install -r website/requirements.txt
   Copy-Item website/.env.example website/.env
   ./.venv/Scripts/python -c "import secrets; print(secrets.token_urlsafe(48))"
   ```

   Open `website/.env` in VS Code and enter the generated secret, MySQL account password and port. For default MySQL authentication on an unencrypted local connection, install the authentication dependency with `./.venv/Scripts/python -m pip install "PyMySQL[rsa]==1.2.3"`. With an existing server, use its configured authentication and local access policy.

4. Run the sites in three terminals from the project directory.

   ```powershell
   ./.venv/Scripts/python website/app.py --portal customer
   ./.venv/Scripts/python website/app.py --portal admin
   ./.venv/Scripts/python website/app.py --portal supplier
   ```

   Open the [customer site](http://127.0.0.1:5101/), [admin site](http://127.0.0.1:5102/), and [supplier site](http://127.0.0.1:5103/). All three listen on the local machine. A shared browser profile can stay signed in to all three.

   The admin site opens its dashboard after sign-in.

### Restart the workspace demo

From this project directory, run `python website/app.py --local` to start all three sites. The launcher checks the configured database and starts the saved Windows demo database on port `33317` if needed. Keep the terminal open during the demo.

### Demo accounts

Open the site for the role you want to use.

| Role | Email | Local demo password |
| --- | --- | --- |
| Customer | customer@haven.test | HavenDemo!2026 |
| Admin | admin@haven.test | HavenDemo!2026 |
| Supplier | supplier1@haven.test | HavenDemo!2026 |

Try **HAVEN10** at checkout. The demo store includes out-of-stock, low-stock and inactive products plus pending and received supplier orders. Stock starts at zero for newly created products and becomes available through supplier receiving.

For a quick walkthrough, open the home page and use **Shop by category** to browse all seven categories. Sign in as `customer2@haven.test` with the same demo password to open a cart populated by the sample data. In the admin dashboard, open **Inventory**, **Suppliers**, and **Supplier orders** to show stock levels, demo contact details, quoted unit costs, and receipt tracking.

## Project files

### Connected portals

- **Customer** at `/` uses the shared catalogue, cart and checkout.
- **Admin** at `/admin/login` manages the store. Under **Suppliers**, choose **Portal account** beside a supplier to set its sign-in email and password. Under **Supplier orders**, send a purchase order and confirm arrival after approval.
- **Supplier** at `/supplier/login` sees its own purchase orders and catalogue. Suppliers can add products, update wholesale prices, remove or restore listings, and approve or deny orders. Denied orders stay visible in order history and the admin can create a replacement order. A fresh demo includes accounts such as `supplier1@haven.test` with the shared demo password.

New supplier items start with zero store stock. Confirming arrival updates stock in the customer catalogue. A supplier listing price applies to new purchase orders. Existing orders keep the unit cost captured when the admin placed them. Removing a listing takes it out of new purchase orders while preserving earlier lines and any stock the store already owns.

- [Design and requirements](docs/design.md) explains relationships, attributes, dependencies, constraints, triggers, transactions and report queries.
- [ERD](docs/erd/conceptual_erd.svg) and [relational diagram](docs/erd/relational_schema_diagram.svg) are editable SVGs. Three attribute plates provide the conceptual attribute detail. `docs/erd/build_diagrams.py` regenerates the diagrams.
- `database_DDL.sql` creates the schema, 14 InnoDB relations, constraints and triggers. `database_DML.sql` loads the sample data.
- `migrations/002_product_suppliers_and_order_tracking.sql` upgrades an existing single-supplier database. Back up the database and stop application writers before running it once as a database administrator.
- `migrations/003_require_supplier_cost_before_receipt.sql` adds the receipt cost check after migration 002.
- `migrations/004_simulate_supplier_quotes.sql` adds automatic supplier quotes after migration 003. The site shows an estimated range and saves its midpoint when a supplier order is created. The database preserves existing costs and marks missing historical costs filled by the migration as simulated.
- `migrations/005_supplier_portal.sql` upgrades existing databases after migration 004. It adds supplier accounts, listing prices and availability, and approvals. After upgrading, create supplier sign-ins in the admin portal. Fresh installations get the changes from the current DDL and DML.
- `migrations/006_supplier_order_denial.sql` adds the denied status and saves which supplier account made the decision.
- `migrations/007_supplier_withdraw_approval.sql` lets the assigned supplier withdraw approval before delivery and preserves the original approval date.
- `migrations/008_supplier_company_access.sql` lets a supplier account manage additional companies. An admin grants access from **Suppliers → Portal account → Manage company access**. The account switches companies from the **Manage supplier** dropdown in the supplier portal. Fresh demo installs give `supplier1@haven.test` access to all demo suppliers.
- `website/app.py` contains the Flask setup, database helpers, and account, storefront and admin routes. The templates and static assets are in `website/templates/` and `website/static/`.
- `tests/` contains database-integrated workflow, concurrency and browser checks. See [test results](docs/test_results.md).
- [Team workflow](docs/contributions.md) describes branches and reviews. [Discussion guide](docs/discussion.md) contains the presentation outline and questions.

## Run tests

For repeatable integration tests, use a database administrator to provision the **disposable** schema `boardgame_haven_test`. The web demo schema stays intact. The preparation script refuses an existing test schema. To rerun from a clean state, back up any evidence you need and drop **only** that test schema on the intended server before reloading. The preparation script installs a test-only trigger that rejects a payment late in checkout.

```powershell
./tests/prepare.ps1 -AskPassword
./.venv/Scripts/python tests/integration.py
```

Use the same host, port and application account in the preparation and Flask environment. The browser check additionally needs Node and Playwright. Run it against a disposable demo you may modify. It registers a screenshot account, places one order and writes captures under `docs/screenshots/`.

```powershell
node tests/browser.cjs
```

Set `BGH_URL` for a different local server address and `BGH_CHROME` for a custom Chromium executable. Set `NODE_PATH` if Playwright is installed outside the project tree.

## Scope

One inventory location, one current supplier per product, percentage discounts, simulated payment, and pickup-free checkout with a shipping address. No card data is collected. Cairo time is stored as local DATETIME at UTC+02:00 in the demo. Browser and database display the same local value year-round. For seasonal clock changes, align the configured database session and the documented promo entry times before deployment. Sample catalogue images come from the provided design preview. Remaining games use local fallback covers. The application uses Flask's local development server.

## Shared Egyptian-market catalog (December 2026)
Migration 009 adds catalog metadata, brands, category memberships, approvals and wishlist persistence. Existing databases should run the migration using a database administrator's existing environment file (not the restricted app user), then the idempotent catalog seed:
```sh
.venv/bin/python catalog/migrate.py --admin-env /path/to/admin.env
.venv/bin/python catalog/seed.py
.venv/bin/python catalog/demo_inventory.py # optional simulated stock for local demonstration
./start-updated-catalog.command
```
Migration and import have already been applied to the existing local database. Keep the terminal running. Customer: http://127.0.0.1:5201/ ; Admin: http://127.0.0.1:5202/admin/login ; Supplier: http://127.0.0.1:5203/supplier/login .
The imported supplier is a demonstration account, not a verified distribution relationship. Market prices are historical observations; stock and actual supplier availability remain unconfirmed. The import never overwrites an existing product, creates stock or claims image licensing. See [catalog audit](docs/catalog_import_report.md). Run tests/catalog_integration.py and tests/catalog_restock.py only against a newly prepared disposable boardgame_haven_test_* schema, after importing the catalog.

Demo inventory: the optional, idempotent demo inventory seed uses a clearly named demonstration supplier and an audited simulated receipt. It preserves existing stock and leaves products without verified prices unavailable. Approved supplier orders reserve known supplier quantities; withdrawal releases reservations; receipt transfers stock atomically; customer checkout uses only store inventory. Run the three-role regression on an isolated schema with `python tests/run_qa_remediation_mac.py inventory_reservations.py`. Fresh portable installations include simulated stock.

### Promo campaign validity (migration 011)
A promo code can be reused in separate time periods. Campaigns are identified by promo ID; redemption limits and order history are per campaign. Validity uses Cairo local time, with an inclusive start and exclusive end; a new period may start at the previous period's end. Any overlap for a matching code is rejected, including inactive campaigns, to prevent conflicts if reactivated. Apply `migrations/011_promo_campaign_periods.sql` once as the DB administrator on an existing database (already applied to the current local database); fresh DDL includes it. Test: `python tests/run_qa_remediation_mac.py promo_campaign_periods.py`.
