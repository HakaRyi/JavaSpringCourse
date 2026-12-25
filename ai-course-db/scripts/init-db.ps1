param(
    [string]$DbHost = "localhost",
    [int]$DbPort = 5432,
    [string]$DbUser = "postgres",
    [string]$DbPassword = "postgres",
    [string]$DbName = "ai_course_catalog",
    [switch]$ResetDatabase
)

$ErrorActionPreference = "Stop"

function Resolve-PsqlPath {
    $cmd = Get-Command psql -ErrorAction SilentlyContinue
    if ($cmd) {
        return $cmd.Source
    }

    $candidates = @(
        "D:\PostgreSQL\bin\psql.exe",
        "C:\Program Files\PostgreSQL\16\bin\psql.exe",
        "C:\Program Files\PostgreSQL\17\bin\psql.exe",
        "C:\Program Files\PostgreSQL\15\bin\psql.exe"
    )

    foreach ($path in $candidates) {
        if (Test-Path $path) {
            return $path
        }
    }

    throw "Không tìm thấy psql.exe. Hãy cài đặt PostgreSQL hoặc thêm thư mục bin vào PATH."
}

$psql = Resolve-PsqlPath
$rootDir = Split-Path -Parent $PSScriptRoot
$env:PGPASSWORD = $DbPassword
$env:PGCLIENTENCODING = "UTF8"

Write-Host "Sử dụng psql: $psql" -ForegroundColor Cyan
Write-Host "Kết nối tới: ${DbHost}:${DbPort} (user=$DbUser, db=$DbName)" -ForegroundColor Cyan

if ($ResetDatabase) {
    Write-Host "Đang xóa (nếu tồn tại) database '$DbName'..." -ForegroundColor Yellow
    & $psql -h $DbHost -p $DbPort -U $DbUser -d postgres -v ON_ERROR_STOP=1 -c "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '$DbName' AND pid <> pg_backend_pid();" | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Không thể ngắt kết nối database '$DbName'." }
    & $psql -h $DbHost -p $DbPort -U $DbUser -d postgres -v ON_ERROR_STOP=1 -c "DROP DATABASE IF EXISTS $DbName;" | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Không thể xóa database '$DbName'." }
}

$dbExists = & $psql -h $DbHost -p $DbPort -U $DbUser -d postgres -v ON_ERROR_STOP=1 -tAc "SELECT 1 FROM pg_database WHERE datname = '$DbName';"
if ($LASTEXITCODE -ne 0) { throw "Không thể kiểm tra sự tồn tại của database '$DbName'." }
if (("$dbExists").Trim() -ne "1") {
    Write-Host "Đang tạo database '$DbName' với encoding UTF8..." -ForegroundColor Green
    & $psql -h $DbHost -p $DbPort -U $DbUser -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE $DbName ENCODING 'UTF8';" | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Không thể tạo database '$DbName'." }
}

$migrations = Get-ChildItem -Path (Join-Path $rootDir "migrations") -Filter "*.sql" | Sort-Object Name
foreach ($file in $migrations) {
    Write-Host "[MIGRATION] $($file.Name)" -ForegroundColor Blue
    & $psql -h $DbHost -p $DbPort -U $DbUser -d $DbName -v ON_ERROR_STOP=1 -f $file.FullName
    if ($LASTEXITCODE -ne 0) {
        throw "Migration thất bại: $($file.Name)"
    }
}

$seeds = Get-ChildItem -Path (Join-Path $rootDir "seeds") -Filter "*.sql" | Sort-Object Name
foreach ($file in $seeds) {
    Write-Host "[SEED] $($file.Name)" -ForegroundColor Green
    & $psql -h $DbHost -p $DbPort -U $DbUser -d $DbName -v ON_ERROR_STOP=1 -f $file.FullName
    if ($LASTEXITCODE -ne 0) {
        throw "Seed thất bại: $($file.Name)"
    }
}

$verifyFile = Join-Path $rootDir "verify\verify_catalog.sql"
if (Test-Path $verifyFile) {
    Write-Host "[VERIFY] Đang chạy verify_catalog.sql..." -ForegroundColor Magenta
    & $psql -h $DbHost -p $DbPort -U $DbUser -d $DbName -v ON_ERROR_STOP=1 -f $verifyFile
    if ($LASTEXITCODE -ne 0) {
        throw "Kiểm chứng database thất bại!"
    }
}

Write-Host "Hoàn tất khởi tạo & kiểm chứng kho khóa học '$DbName'!" -ForegroundColor Green
