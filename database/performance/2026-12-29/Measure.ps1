$ErrorActionPreference='Stop'
$c=New-Object System.Data.SqlClient.SqlConnection 'Server=lpc:.\SQLEXPRESS;Integrated Security=True;Database=QuanLyDaoTaoTinChi_Benchmark;Connect Timeout=5'
$c.Open()
$q=$c.CreateCommand()
$q.CommandTimeout=100

$q.CommandText="IF DB_NAME()<>N'QuanLyDaoTaoTinChi_Benchmark' THROW 51000,'wrong database',1; SELECT CASE WHEN MIN(MaHocKy)=MAX(MaHocKy) THEN MIN(MaHocKy) END FROM dbo.LopTinChi WHERE MaNhom LIKE 'SEED-BENCH-%'"
$term=$q.ExecuteScalar()
if($term -isnot [int]){throw 'ambiguous term'}
$dir=Join-Path ([Environment]::GetFolderPath('MyDocuments')) ('QLTTC-Plans-'+[guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path $dir)
Write-Output $dir
$utf=New-Object System.Text.UTF8Encoding($false)
$log=New-Object Text.StringBuilder
$c.add_InfoMessage({param($sender,$e) [void]$log.AppendLine($e.Message)})
Add-Type -TypeDefinition @'
using System.Data;
public class DiffRows {
public static int Count(DataTable a, DataTable b){
 if(a.Rows.Count!=b.Rows.Count||a.Columns.Count!=b.Columns.Count)return -1;
 int bad=0;
 for(int i=0;i<a.Rows.Count;i++)for(int j=0;j<a.Columns.Count;j++)
 if(!object.Equals(a.Rows[i][j],b.Rows[i][j])){bad++;break;}
 return bad;
}}
'@
$queries=@{}
$queries['Q09']=@'
SELECT
    SV.MaSinhVienCode, SV.HoTen,
    dbo.fn_TongTinChiDangKy(SV.MaSinhVien, @term) AS TongTinChiDangKy
FROM dbo.SinhVien AS SV
WHERE SV.TrangThai = N'HOAT_DONG'
ORDER BY TongTinChiDangKy DESC, SV.MaSinhVienCode;
'@
$queries['Q22']=@'
SELECT
    SV.MaSinhVienCode, SV.HoTen,
    dbo.fn_HocPhiDuKien(SV.MaSinhVien, @term) AS HocPhiDuKien
FROM dbo.SinhVien AS SV
WHERE SV.TrangThai = N'HOAT_DONG'
ORDER BY HocPhiDuKien DESC, SV.MaSinhVienCode;
'@
$queries['Q21']=@'
DECLARE @MaChuongTrinh_Q21 INT = 1;
SELECT SV.MaSinhVien, SV.MaSinhVienCode, SV.HoTen
FROM dbo.SinhVien AS SV
JOIN dbo.LopSinhVien AS LSV ON LSV.MaLop = SV.MaLop
WHERE EXISTS
(
    SELECT 1 FROM dbo.ChuongTrinhHoc AS CTH
    WHERE CTH.MaChuongTrinh = @MaChuongTrinh_Q21
      AND CTH.MaChuongTrinh = LSV.MaChuongTrinh
)
AND NOT EXISTS
(
    SELECT 1
    FROM dbo.HocPhanChuongTrinh AS HPC
    WHERE HPC.MaChuongTrinh = @MaChuongTrinh_Q21
      AND HPC.LoaiHocPhan = 'BAT_BUOC'
      AND EXISTS
      (
          SELECT 1 FROM dbo.LopTinChi AS LTC
          WHERE LTC.MaHocPhan = HPC.MaHocPhan
            AND LTC.MaHocKy = @term
      )
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.DangKyTinChi AS DK
          JOIN dbo.LopTinChi AS LTC2 ON LTC2.MaLopTinChi = DK.MaLopTinChi
          WHERE DK.MaSinhVien = SV.MaSinhVien
            AND DK.TrangThai = 'DANG_KY'
            AND LTC2.MaHocKy = @term
            AND LTC2.MaHocPhan = HPC.MaHocPhan
      )
)
ORDER BY SV.MaSinhVienCode;
'@
$queries['Q10']=@'
WITH TongTinChi AS
(
    SELECT
        SV.MaSinhVien, SV.MaSinhVienCode, SV.HoTen,
        SUM(CONVERT(INT, HP.SoTinChi)) AS TongTinChi
    FROM dbo.SinhVien AS SV
    JOIN dbo.DangKyTinChi AS DK
        ON DK.MaSinhVien = SV.MaSinhVien
       AND DK.TrangThai = 'DANG_KY'
    JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
    JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
    WHERE LTC.MaHocKy = @term
    GROUP BY SV.MaSinhVien, SV.MaSinhVienCode, SV.HoTen
)
SELECT
    MaSinhVienCode, HoTen, TongTinChi,
    DENSE_RANK() OVER (ORDER BY TongTinChi DESC) AS XepHang
FROM TongTinChi
ORDER BY XepHang, MaSinhVienCode;
'@
$queries['Q05']=@'
SELECT SV.MaSinhVien, SV.MaSinhVienCode, SV.HoTen, LSV.MaLopCode
FROM dbo.SinhVien AS SV
JOIN dbo.LopSinhVien AS LSV ON LSV.MaLop = SV.MaLop
WHERE SV.TrangThai = N'HOAT_DONG'
  AND NOT EXISTS
  (
      SELECT 1
      FROM dbo.DangKyTinChi AS DK
      JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
      WHERE DK.MaSinhVien = SV.MaSinhVien
        AND LTC.MaHocKy = @term
        AND DK.TrangThai = 'DANG_KY'
  )
ORDER BY LSV.MaLopCode, SV.MaSinhVienCode;
'@
$queries['Q09b']=@'
;WITH G AS (
 SELECT D.MaSinhVien, SUM(CONVERT(int,H.SoTinChi)) AS total
 FROM dbo.DangKyTinChi D
 JOIN dbo.LopTinChi L ON L.MaLopTinChi=D.MaLopTinChi
 JOIN dbo.HocPhan H ON H.MaHocPhan=L.MaHocPhan
 WHERE L.MaHocKy=@term AND D.TrangThai='DANG_KY'
 GROUP BY D.MaSinhVien
)
SELECT S.MaSinhVienCode,S.HoTen,COALESCE(G.total,0) AS TongTinChiDangKy
FROM dbo.SinhVien S LEFT JOIN G ON S.MaSinhVien=G.MaSinhVien
WHERE S.TrangThai=N'HOAT_DONG'
ORDER BY TongTinChiDangKy DESC,S.MaSinhVienCode;
'@
$queries['Q22b']=@'
;WITH G AS (
 SELECT D.MaSinhVien, CASE WHEN COUNT_BIG(*)=COUNT_BIG(P.MaDonGia) THEN CONVERT(decimal(12,2),SUM(CONVERT(decimal(12,2),H.SoTinChi)*P.DonGia)) END AS total
 FROM dbo.DangKyTinChi D
 JOIN dbo.LopTinChi L ON L.MaLopTinChi=D.MaLopTinChi
 JOIN dbo.HocPhan H ON H.MaHocPhan=L.MaHocPhan
 LEFT JOIN dbo.DonGiaHocPhi P ON P.MaHocKy=L.MaHocKy AND P.NhomHocPhan=H.NhomHocPhan
 WHERE L.MaHocKy=@term AND D.TrangThai='DANG_KY'
 GROUP BY D.MaSinhVien
)
SELECT S.MaSinhVienCode,S.HoTen,CASE WHEN G.MaSinhVien IS NULL THEN CONVERT(decimal(12,2),0) ELSE G.total END AS HocPhiDuKien
FROM dbo.SinhVien S LEFT JOIN G ON S.MaSinhVien=G.MaSinhVien
WHERE S.TrangThai=N'HOAT_DONG'
ORDER BY HocPhiDuKien DESC,S.MaSinhVienCode;
'@
$queries['Q10b']=@'
;WITH G AS (
 SELECT D.MaSinhVien,SUM(CONVERT(int,H.SoTinChi)) AS TongTinChi
 FROM dbo.DangKyTinChi D
 JOIN dbo.LopTinChi L ON L.MaLopTinChi=D.MaLopTinChi
 JOIN dbo.HocPhan H ON H.MaHocPhan=L.MaHocPhan
 WHERE L.MaHocKy=@term AND D.TrangThai='DANG_KY'
 GROUP BY D.MaSinhVien
)
SELECT S.MaSinhVienCode,S.HoTen,G.TongTinChi,DENSE_RANK() OVER(ORDER BY G.TongTinChi DESC) AS XepHang
FROM G INNER HASH JOIN dbo.SinhVien S ON S.MaSinhVien=G.MaSinhVien
ORDER BY XepHang,S.MaSinhVienCode;
'@
$queries['Q21b']=@'
DECLARE @MaChuongTrinh_Q21 INT = 1;
;WITH R AS (
 SELECT H.MaHocPhan FROM dbo.HocPhanChuongTrinh H
 WHERE H.MaChuongTrinh=@MaChuongTrinh_Q21 AND H.LoaiHocPhan='BAT_BUOC'
 AND EXISTS (SELECT 1 FROM dbo.LopTinChi L WHERE L.MaHocKy=@term AND L.MaHocPhan=H.MaHocPhan)
), G AS (
 SELECT D.MaSinhVien,COUNT(DISTINCT L.MaHocPhan) n
 FROM dbo.DangKyTinChi D JOIN dbo.LopTinChi L ON D.MaLopTinChi=L.MaLopTinChi
 JOIN R ON R.MaHocPhan=L.MaHocPhan
 WHERE D.TrangThai='DANG_KY' AND L.MaHocKy=@term GROUP BY D.MaSinhVien
)
SELECT S.MaSinhVien,S.MaSinhVienCode,S.HoTen FROM dbo.SinhVien S
JOIN dbo.LopSinhVien V ON V.MaLop=S.MaLop
JOIN dbo.ChuongTrinhHoc C ON C.MaChuongTrinh=V.MaChuongTrinh
LEFT JOIN G ON G.MaSinhVien=S.MaSinhVien
WHERE C.MaChuongTrinh=@MaChuongTrinh_Q21 AND COALESCE(G.n,0)=(SELECT COUNT(*) FROM R)
ORDER BY S.MaSinhVienCode;
'@
function Measure-QueryPair($key,$plan){
foreach($suffix in '','b'){
$name=$key+$suffix
if(!$queries.ContainsKey($name)){return}
$mode=if($plan){'XML'}else{'IO, TIME'}
$q.CommandText="IF DB_NAME()<>N'QuanLyDaoTaoTinChi_Benchmark' THROW 51000,'wrong database',1; SET NOCOUNT ON; SET STATISTICS $mode ON; DECLARE @term int=$term; "+$queries[$name]+" SET STATISTICS $mode OFF;"
[void]$log.Clear()
$d=New-Object Data.DataSet
$adapter=New-Object Data.SqlClient.SqlDataAdapter $q
[void]$adapter.Fill($d)
$t=$d.Tables[0]
if(!$suffix){$orig=$t}else{$diff=[DiffRows]::Count($orig,$t); "diff=$diff"; if($diff -ne 0){throw "different results"}}
if(!$plan){
$m=$log.ToString()
$reads=0
foreach($match in [regex]::Matches($m,'(?<!lob )logical reads (\d+)')){$reads+=[int]$match.Groups[1].Value}
"$name rows=$($t.Rows.Count) reads=$reads times="+([regex]::Matches($m,'SQL Server Execution Times:\s+CPU time = \d+ ms,\s+elapsed time = \d+ ms').Value -join '|')
}else{
foreach($tab in $d.Tables){if($tab.Columns.Count -ne 1){continue}
$xml=[string]$tab.Rows[0][0]
if($xml -notmatch 'RunTimeCountersPerThread'){continue}
if($xml -match '(?i)[A-Z]:\\|@[^ ]+\.com|password|LoginName=|UserName=|SVSEED|QATEST' -or $xml.Contains($env:COMPUTERNAME) -or $xml.Contains($env:USERNAME)){throw 'review required'}
[xml]$doc=$xml
"$name plan="+$xml.Length+' operators='+$doc.GetElementsByTagName('RelOp').Count+' spills='+$doc.GetElementsByTagName('SpillToTempDb').Count
[IO.File]::WriteAllText((Join-Path $dir "$name.sqlplan"),$xml,$utf)
}
}
}
}

try {
 foreach($key in 'Q09','Q10','Q22'){
   Measure-QueryPair $key $false
   Measure-QueryPair $key $true
 }
}finally{$c.Dispose()}

