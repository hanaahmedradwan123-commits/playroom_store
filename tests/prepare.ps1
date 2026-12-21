param(
    [string]$MySql = 'mysql',
    [string]$MySqlHost = '127.0.0.1',
    [int]$Port = 3306,
    [string]$AdminUser = 'root',
    [string]$AppUser = 'boardgame_app',
    [switch]$AskPassword
)
$ErrorActionPreference = 'Stop'
if ($AppUser -notmatch '^[A-Za-z0-9_]+$') { throw 'Invalid test account name.' }
$root = Split-Path $PSScriptRoot
$flags = @('--protocol=TCP', '-h', $MySqlHost, '-P', $Port, '-u', $AdminUser, '--default-character-set=utf8mb4')
if ($AskPassword) { $flags += '-p' }
$temp = New-TemporaryFile
try {
    $ddl = (Get-Content -Raw (Join-Path $root 'database_DDL.sql')).Replace('boardgame_haven', 'boardgame_haven_test')
    $dml = (Get-Content -Raw (Join-Path $root 'database_DML.sql')).Replace('boardgame_haven', 'boardgame_haven_test')
    $fixture = @"
DELIMITER //
CREATE TRIGGER reject_test_payment BEFORE INSERT ON payments FOR EACH ROW
BEGIN
    IF NEW.amount = 1400.00 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Intentional test payment failure';
    END IF;
END//
DELIMITER ;
GRANT SELECT, INSERT, UPDATE, DELETE ON boardgame_haven_test.* TO '$AppUser'@'127.0.0.1';
"@
    Set-Content -Encoding utf8NoBOM -LiteralPath $temp.FullName -Value "$ddl`n$dml`n$fixture"
    # Batch input stops at the first error, including if this schema already exists.
    Get-Content -Raw -LiteralPath $temp.FullName -Encoding utf8 | & $MySql @flags
    if ($LASTEXITCODE -ne 0) { throw "MySQL fixture setup failed (exit $LASTEXITCODE)." }
} finally {
    Remove-Item -LiteralPath $temp.FullName
}
