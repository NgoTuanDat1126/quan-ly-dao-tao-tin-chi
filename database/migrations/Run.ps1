$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$mvn=(Get-Command mvn.cmd -ErrorAction Stop).Source

$db='QLTTC_QA_Migrate_'+[guid]::NewGuid().ToString('N').Substring(0,12)
if($db -notmatch '^QLTTC_QA_Migrate_[a-f0-9]{12}$'){throw 'target'}
function Invoke-QaSql($catalog,$sql){
$c=New-Object System.Data.SqlClient.SqlConnection "Server=lpc:.\SQLEXPRESS;Database=$catalog;Integrated Security=True;Pooling=False"
try{$c.Open();$q=$c.CreateCommand();$q.CommandText="IF DB_NAME()<>N'$catalog' THROW 53000,'target',1; "+$sql;$q.ExecuteScalar()}finally{$c.Dispose()}
}
if((Invoke-QaSql master "select count(*) from sys.databases where name='$db'") -ne 0){throw 'collision'}
Invoke-QaSql master "CREATE DATABASE [$db]"
try{
Invoke-QaSql $db (Get-Content audit.sql -Raw)
foreach($i in 1,2){
$log=& $mvn -B -ntp "-DqaDb=$db" org.flywaydb:flyway-maven-plugin:11.8.2:migrate 2>&1
$rc=$LASTEXITCODE
$log|ForEach-Object ToString|Where-Object {$_ -match 'ERROR|Successfully applied|up to date|BUILD SUCCESS|Flyway Community'}|Select-Object -First 12
if($rc){throw 'Flyway failed'}
Invoke-QaSql $db (Get-Content verify.sql -Raw)
if($i -eq 2){Invoke-QaSql $db (Get-Content verify-swing.sql -Raw)}
}
}finally{
Invoke-QaSql master "IF DB_ID('$db')>4 DROP DATABASE [$db]"
"remaining="+(Invoke-QaSql master "select count(*) from sys.databases where name='$db'")
}

