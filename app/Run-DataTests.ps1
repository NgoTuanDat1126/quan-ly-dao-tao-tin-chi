param([string]$Migration)
if(!$Migration){
 $Migration=Join-Path $PSScriptRoot '../database/migrations'
 if(!(Test-Path $Migration)){$Migration=Join-Path $PSScriptRoot 'migration'}
}
$ErrorActionPreference='Stop'
$Migration=(Resolve-Path $Migration).Path
foreach($file in 'pom.xml','audit.sql','sql/V10__swing.sql'){
 if(!(Test-Path -LiteralPath (Join-Path $Migration $file))){throw "Missing $file"}
}
$mvn=(Get-Command mvn.cmd -ErrorAction SilentlyContinue).Source

if(!$mvn -or !(Test-Path "$env:JAVA_HOME\bin\javac.exe")){throw 'Set JAVA_HOME to JDK 26 and configure Maven'}
$db='QLTTC_QA_Migrate_'+[guid]::NewGuid().ToString('N').Substring(0,12)
function Invoke-DisposableSql($catalog,$sql){
 if($db -cnotmatch '^QLTTC_QA_Migrate_[a-f0-9]{12}$' -or $catalog -notin @('master',$db)){throw 'Unexpected database'}
 $c=New-Object System.Data.SqlClient.SqlConnection "Server=lpc:.\SQLEXPRESS;Database=$catalog;Integrated Security=True;Pooling=False"
 try{$c.Open();$q=$c.CreateCommand();$q.CommandText="IF DB_NAME()<>N'$catalog' THROW 53000,'target',1; "+$sql;$q.ExecuteScalar()}finally{$c.Dispose()}
}
$previous=$env:QLTTC_TEST_DB
if((Invoke-DisposableSql master "SELECT COUNT(*) FROM sys.databases WHERE name='$db'") -ne 0){throw 'Collision'}
Invoke-DisposableSql master "CREATE DATABASE [$db]"
try{
 Invoke-DisposableSql $db (Get-Content (Join-Path $Migration 'audit.sql') -Raw)
 Push-Location $Migration
 try{
  & $mvn -B -ntp "-DqaDb=$db" org.flywaydb:flyway-maven-plugin:11.8.2:migrate
  if($LASTEXITCODE){throw 'Flyway failed'}
 }finally{Pop-Location}
 $env:QLTTC_TEST_DB=$db
 Push-Location $PSScriptRoot
 try{
  & $mvn -B -ntp '-Dtest=DataTest' test
  if($LASTEXITCODE){throw 'JUnit failed'}
  [xml]$report=Get-Content 'target/surefire-reports/TEST-com.qlttc.quanlydaotaotinchi.DataTest.xml' -Raw
  if($report.testsuite.tests -ne '15' -or $report.testsuite.skipped -ne '0'){throw 'Missing tests'}
 }finally{Pop-Location}
}finally{
 $env:QLTTC_TEST_DB=$previous
 Invoke-DisposableSql master "IF DB_ID('$db')>4 DROP DATABASE [$db]"
 if((Invoke-DisposableSql master "SELECT COUNT(*) FROM sys.databases WHERE name='$db'") -ne 0){throw 'Cleanup failed'}
}
