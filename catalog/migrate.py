"""Run migration 009 with a database administrator; never reset existing records."""
from pathlib import Path
import argparse, os, sys
import pymysql
from dotenv import dotenv_values
ROOT=Path(__file__).resolve().parents[1]

def migrate(db):
    with db.cursor() as c:
        c.execute("SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='products' AND COLUMN_NAME='approval_status'")
        if c.fetchone()[0]:
            print('Migration 009 already present; no changes.')
            return
        for statement in (ROOT/'migrations/009_shared_market_catalog.sql').read_text().split(';'):
            if statement.strip(): c.execute(statement)
    db.commit()
    print('Migration 009 applied.')

if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('--admin-env',type=Path,required=True);parser.add_argument('--database',default='boardgame_haven');args=parser.parse_args()
    config=dotenv_values(args.admin_env)
    with pymysql.connect(host=config.get('DB_HOST','127.0.0.1'),port=int(config.get('DB_PORT','3306')),user=config['DB_USER'],password=config.get('DB_PASSWORD') or '',database=args.database,charset='utf8mb4') as db:migrate(db)
