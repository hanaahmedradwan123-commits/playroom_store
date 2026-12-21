param(
    [string]$MySqlDataDirectory = (Join-Path $PSScriptRoot '../../../work/demo-mysql'),
    [string]$MySqlHome = 'C:/Program Files/MySQL/MySQL Server 8.0',
    [string]$Python = 'python'
)

& $Python (Join-Path $PSScriptRoot 'website/app.py') --local --mysql-data $MySqlDataDirectory --mysql-home $MySqlHome
exit $LASTEXITCODE
