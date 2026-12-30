USE [HocVu66_Nhom4];
GO
IF DB_NAME()<>N'HocVu66_Nhom4'
BEGIN
 RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
 SET NOEXEC ON;
END;
GO
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO
-- A1. Kiểm kê cấu trúc
SELECT t.name AS Bang,c.column_id AS STT,c.name AS Cot,TYPE_NAME(c.user_type_id) AS Kieu,
 c.max_length AS SoByte,c.precision,c.scale,c.is_nullable
FROM sys.tables t JOIN sys.columns c ON c.object_id=t.object_id
WHERE t.is_ms_shipped=0 AND t.name<>'sysdiagrams' ORDER BY t.name,c.column_id;
SELECT name,OBJECT_NAME(parent_object_id) AS BangCon,OBJECT_NAME(referenced_object_id) AS BangCha FROM sys.foreign_keys;
SELECT type_desc,name FROM sys.objects WHERE type IN ('V','P','FN','TR') AND is_ms_shipped=0 ORDER BY type_desc,name;
-- A2. Số dòng sau khi nạp
SELECT 'ChuyenNganh' AS Bang, COUNT(*) AS SoDong FROM dbo.ChuyenNganh UNION ALL
SELECT 'LopHanhChinh' AS Bang, COUNT(*) AS SoDong FROM dbo.LopHanhChinh UNION ALL
SELECT 'MonHoc' AS Bang, COUNT(*) AS SoDong FROM dbo.MonHoc UNION ALL
SELECT 'GiangVien' AS Bang, COUNT(*) AS SoDong FROM dbo.GiangVien UNION ALL
SELECT 'SinhVien' AS Bang, COUNT(*) AS SoDong FROM dbo.SinhVien UNION ALL
SELECT 'TaiKhoan' AS Bang, COUNT(*) AS SoDong FROM dbo.TaiKhoan UNION ALL
SELECT 'LopHocPhan' AS Bang, COUNT(*) AS SoDong FROM dbo.LopHocPhan UNION ALL
SELECT 'KetQuaHocTap' AS Bang, COUNT(*) AS SoDong FROM dbo.KetQuaHocTap;
-- A3. Vai trò và quyền
SELECT r.name AS VaiTro,u.name AS TaiKhoan FROM sys.database_role_members m
 JOIN sys.database_principals r ON r.principal_id=m.role_principal_id
 JOIN sys.database_principals u ON u.principal_id=m.member_principal_id WHERE r.name LIKE 'q66%';
SELECT USER_NAME(grantee_principal_id) AS VaiTro,permission_name,OBJECT_NAME(major_id) AS DoiTuong
 FROM sys.database_permissions WHERE USER_NAME(grantee_principal_id) LIKE 'q66%' ORDER BY 1,2,3;
GO
