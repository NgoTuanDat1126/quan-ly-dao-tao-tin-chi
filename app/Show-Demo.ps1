param([Parameter(Mandatory=$true)][ValidatePattern('^[a-zA-Z0-9_-]{1,40}$')][string]$Prefix,[Parameter(Mandatory=$true)][ValidateSet('SV','GV','QT')][string]$Role)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Security
Add-Type -AssemblyName System.Windows.Forms
$i=@{SV=1;GV=2;QT=3}[$Role]
$path=Join-Path $env:LOCALAPPDATA "QLTTC\${Prefix}-$i.dpapi"
$b=[Security.Cryptography.ProtectedData]::Unprotect([IO.File]::ReadAllBytes($path),$null,'CurrentUser')
try{
 [void][Windows.Forms.MessageBox]::Show([Convert]::ToBase64String($b),"Demo ${Prefix}$Role - private")
}finally{[Array]::Clear($b,0,$b.Length)}
