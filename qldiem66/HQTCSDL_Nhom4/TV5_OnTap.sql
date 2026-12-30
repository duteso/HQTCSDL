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
EXEC sys.sp_help N'dbo.KetQuaHocTap';
SELECT * FROM dbo.v_KetQuaHocTap;
SELECT *,dbo.fn_DiemTongKet(DiemQT,DiemThi) AS DiemTK FROM dbo.v_KetQuaHocTap;
GO
SELECT OBJECT_NAME(object_id) AS Ten, definition AS NoiDung FROM sys.sql_modules WHERE definition LIKE N'%KetQuaHocTap%';

GO
-- Thực hành theo phân hệ. Mở cửa sổ mới với quyền dbo.
EXECUTE AS USER='q66_gv01';
BEGIN TRANSACTION;
EXEC dbo.sp_CapNhatDiem 'SV02','HP01',8,7.5;
SELECT * FROM dbo.v_BangDiem WHERE MaLHP='HP01';
ROLLBACK;
REVERT;
EXECUTE AS USER='q66_sv01';
SELECT * FROM dbo.v_DiemCaNhan;
REVERT;
SELECT a,b,dbo.fn_DiemTongKet(a,b) AS DiemTK,
 dbo.fn_KetQua(dbo.fn_DiemTongKet(a,b)) AS KetQua
FROM (VALUES (8.0,7.5),(5,5),(4.9,4.9),(NULL,7),(0,0)) t(a,b);
GO
