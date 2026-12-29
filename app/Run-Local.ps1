$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$root=Join-Path $env:LOCALAPPDATA QLTTC
$file=Join-Path $root sql-app-benchmark.dpapi
$env:QLTTC_DB_PROFILE='local'
$env:QLTTC_DB_SERVER='localhost'
$env:QLTTC_DB_INSTANCE='SQLEXPRESS'
$env:QLTTC_DB_NAME='QuanLyDaoTaoTinChi_Benchmark'
$env:QLTTC_DB_AUTH='sql'
if(!$env:QLTTC_DB_USER){throw 'Set QLTTC_DB_USER'}
$jdk=$env:JAVA_HOME
$java=Join-Path $jdk 'bin\java.exe'
$cp="target\classes;$HOME\.m2\repository\org\mindrot\jbcrypt\0.4\jbcrypt-0.4.jar;$HOME\.m2\repository\com\microsoft\sqlserver\mssql-jdbc\13.6.3.jre11\mssql-jdbc-13.6.3.jre11.jar"
Add-Type -AssemblyName System.Security
$bytes=[Security.Cryptography.ProtectedData]::Unprotect([IO.File]::ReadAllBytes($file),$null,'CurrentUser')
try{
 $env:QLTTC_DB_PASSWORD=[Text.Encoding]::UTF8.GetString($bytes)
 & $java -cp $cp com.qlttc.quanlydaotaotinchi.QuanLyDaoTaoTinChi
 if($LASTEXITCODE){throw 'Swing failed'}
}finally{
 $env:QLTTC_DB_PASSWORD=$null
 [Array]::Clear($bytes,0,$bytes.Length)
}
