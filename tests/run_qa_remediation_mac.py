"""Run integration checks against a fresh, independent schema. Never change the live schema."""
import os, sys, subprocess, re, secrets
from pathlib import Path
from datetime import datetime
from dotenv import dotenv_values
root=Path(__file__).resolve().parents[1]
schema='boardgame_haven_test_'+datetime.now().strftime('%Y%m%d_%H%M%S')+'_'+secrets.token_hex(2)
admin=dotenv_values(Path.home()/'Documents/ANU/Database/Lab/lab5-2304066/website/.env')
config=dotenv_values(root/'website/.env')
assert re.fullmatch('[A-Za-z0-9_]+', config['DB_USER'])
cmd=['/opt/homebrew/bin/mysql','--protocol=TCP','-h','127.0.0.1','-P',config['DB_PORT'],'-u',admin['DB_USER'],'--default-character-set=utf8mb4','--batch']
env=dict(os.environ,MYSQL_PWD=admin.get('DB_PASSWORD') or '')
def sql(text):
    return subprocess.run(cmd,input=text,text=True,env=env,check=True,capture_output=True).stdout
ddl=(root/'database_DDL.sql').read_text().replace('boardgame_haven',schema)
dml=(root/'database_DML.sql').read_text().replace('boardgame_haven',schema)
fixture="""
DELIMITER //
CREATE TRIGGER reject_test_payment BEFORE INSERT ON payments FOR EACH ROW
BEGIN
    IF NEW.amount = 1400.00 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Intentional test payment failure';
    END IF;
END//
DELIMITER ;
"""
print('Isolated schema:',schema,flush=True)
try:
    sql(ddl+'\n'+dml+'\n'+fixture+f"\nGRANT SELECT, INSERT, UPDATE, DELETE ON `{schema}`.* TO '{config['DB_USER']}'@'127.0.0.1';")
except subprocess.CalledProcessError as exc:
    print(exc.stderr,file=sys.stderr); raise
testenv=dict(os.environ,BGH_TEST_SCHEMA=schema,DB_NAME=schema)
test_script=Path(sys.argv[1]).name if len(sys.argv)>1 else 'qa_remediation.py'
result=subprocess.run([sys.executable,str(root/'tests'/test_script)],env=testenv,cwd=root)
print('Integration exit:',result.returncode,flush=True)
# Retain isolated schema for reproducibility and inspection in DBeaver.
sys.exit(result.returncode)
