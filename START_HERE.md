# Playroom — run the complete project
This is the portable academic demonstration of the existing BoardGame Haven project. All three portals use one MySQL database. No machine-specific passwords or previous users' live records are included.

## 1. Install prerequisites
- Python 3.11+ and MySQL Server 8.0.16+ (8.4 also supported locally); install the MySQL command-line client and start the server.
- VS Code and DBeaver are optional but recommended.
- Extract the ZIP, then open the extracted BoardGame_Haven folder in VS Code.

## 2. Prepare the Python environment
In the VS Code terminal:

**Windows (PowerShell):**
```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r website/requirements.txt "PyMySQL[rsa]==1.2.3"
.\.venv\Scripts\python.exe setup_portable.py
.\.venv\Scripts\python.exe run_portals.py
```

**macOS / Linux:**
```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r website/requirements.txt "PyMySQL[rsa]==1.2.3"
.venv/bin/python setup_portable.py
.venv/bin/python run_portals.py
```

Enter your own MySQL administrator password when prompted. If mysql is not on PATH, pass the full client executable path using `--mysql`, e.g. `--mysql "/opt/homebrew/bin/mysql"`. Use `--admin-user` or `--port` if your instance differs from root / 3306. The setup intentionally refuses to overwrite an existing database, account, or .env. Run it once for a fresh instance. Afterwards only run run_portals.py.

The installer creates the schema (including the schema changes through migration 011), imports the demonstration records and Egyptian-market catalog, attaches locally bundled reviewed game photos and generates a new private database configuration. It requires an internet connection for initial Python dependency installation, not for browsing the included product photos. The fresh seed contains 135 photographed games (22 fictional demo products and 113 researched catalog entries) with clearly labelled demonstration stock.

## 3. Open all three websites
| Portal | URL | Demo email |
|---|---|---|
| Customer | http://127.0.0.1:5201/ | customer@haven.test |
| Admin | http://127.0.0.1:5202/admin/login | admin@haven.test |
| Supplier | http://127.0.0.1:5203/supplier/login | supplier1@haven.test |
| Imported catalog demo supplier | http://127.0.0.1:5203/supplier/login | market-demo@haven.test |

All listed demo accounts use password `HavenDemo!2026`. These are fictional local demo accounts, not production credentials. Keep the launcher terminal open.

## 4. Open the shared database in DBeaver
Create a MySQL connection: host 127.0.0.1, port configured above, database boardgame_haven. Use your own MySQL administrator account or the generated DB_USER and DB_PASSWORD in website/.env. Do not distribute the generated .env. Expand Tables to inspect products, categories, supplier orders and customer orders.

## Notes
- This portable version includes the latest storefront, shop, cart, Admin and Supplier designs, animations, templates, static photos, catalog sources, tests, migrations, ERD, and project documentation.
- Fresh demo data is reproducible, not a copy of Jana's live QA records, user accounts, carts, or stock adjustments. Counts may differ from the live working demo.
- Product photography reuse rights remain unverified. Use for private academic demonstration; obtain permission before public deployment. Verified listing observations are not proof of local stock/supplier relationships.
- README.md contains additional architecture and older setup information; use THIS guide for the current portable fresh installation.

### Updating an existing database (QA remediation)
For an existing installation that predates the QA fixes, back up the database and run
`migrations/010_qa_remediation.sql` once against the Playroom schema using a database
administrator. Fresh setup already includes this migration in `database_DDL.sql`. If the existing database predates separate non-overlapping promo-code campaigns, also apply `migrations/011_promo_campaign_periods.sql` once, after migration 010. Do not apply these migrations again to a fresh installation.
Restart all three portals. Old sign-in sessions must sign in once again to enable
password-reset session revocation. Existing promo rules remain unlimited unless limits
are configured explicitly.

### Team release — 21 December 2026
The package includes the latest customer storefront, illustrated Admin and Supplier dashboards, varied report visualizations, responsive dropdowns, form hints and promo-code period validation. A fresh isolated schema smoke test verified all 135 product image paths, initialized demonstration inventory, and loaded all three portals and five Admin reports. Windows setup instructions are provided but this release was tested on macOS. Legacy Mac-only setup and raw local QA evidence are not required for a portable installation. Use setup_portable.py and run_portals.py.
