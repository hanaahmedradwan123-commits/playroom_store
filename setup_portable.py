"""Fresh Playroom install on an existing local MySQL 8 server (no overwrites)."""
import argparse, getpass, os, secrets, shutil, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--mysql", default=shutil.which("mysql"), help="Path to MySQL command line client")
    parser.add_argument("--port", type=int, default=3306)
    parser.add_argument("--admin-user", default="root")
    args = parser.parse_args()
    config = ROOT / "website/.env"
    if config.exists():
        sys.exit("website/.env already exists; refusing to overwrite. Use the existing installation or a clean extracted folder.")
    if not args.mysql:
        sys.exit("MySQL client missing; install MySQL 8 or pass --mysql with its executable path.")
    password = getpass.getpass("MySQL administrator password: ")
    env = dict(os.environ, MYSQL_PWD=password)
    cmd = [args.mysql, "--protocol=TCP", "-h", "127.0.0.1", "-P", str(args.port),
           "-u", args.admin_user, "--default-character-set=utf8mb4", "--batch", "--skip-column-names"]
    def sql(statement):
        result = subprocess.run(cmd, input=statement, text=True, encoding="utf-8", env=env, check=True, capture_output=True)
        return result.stdout.strip()
    try:
        if sql("SELECT SCHEMA_NAME FROM information_schema.SCHEMATA WHERE SCHEMA_NAME='boardgame_haven';"):
            sys.exit("boardgame_haven already exists. Refusing to change it; use a clean MySQL instance or follow the existing database migration guide.")
        if sql("SELECT User FROM mysql.user WHERE User='boardgame_app' AND Host='127.0.0.1';"):
            sys.exit("boardgame_app already exists. Refusing to change its account.")
        print("Creating fresh schema and demonstration data...", flush=True)
        sql((ROOT / "database_DDL.sql").read_text(encoding="utf-8"))
        sql((ROOT / "database_DML.sql").read_text(encoding="utf-8"))
        pw = "Aa7!" + secrets.token_hex(24)
        sql(f"CREATE USER 'boardgame_app'@'127.0.0.1' IDENTIFIED BY '{pw}'; GRANT SELECT, INSERT, UPDATE, DELETE ON boardgame_haven.* TO 'boardgame_app'@'127.0.0.1';")
        config.write_text(f"SECRET_KEY={secrets.token_urlsafe(48)}\nDB_HOST=127.0.0.1\nDB_PORT={args.port}\nDB_USER=boardgame_app\nDB_PASSWORD={pw}\nDB_NAME=boardgame_haven\n", encoding="utf-8")
        config.chmod(0o600)
        for script in ("catalog/seed.py", "catalog/attach_packaged_photos.py", "catalog/demo_inventory.py"):
            subprocess.run([sys.executable, str(ROOT / script)], cwd=ROOT, check=True)
        print("Setup complete. Run python run_portals.py")
    except subprocess.CalledProcessError as exc:
        print("Setup stopped; it may have created part of the fresh schema. Do not rerun blindly. Inspect the database and use a clean instance for retry.", file=sys.stderr)
        if exc.stderr:
            print(exc.stderr, file=sys.stderr)
        sys.exit(1)

if __name__ == "__main__":
    main()
