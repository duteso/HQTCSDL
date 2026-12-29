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
EXEC sys.sp_help N'dbo.TaiKhoan';
SELECT * FROM dbo.v_TaiKhoanChiTiet;
SELECT * FROM sys.database_role_members;
GO
SELECT OBJECT_NAME(object_id) AS Ten, definition AS NoiDung FROM sys.sql_modules WHERE definition LIKE N'%TaiKhoan%';

GO
-- Thực hành theo phân hệ. Mở cửa sổ mới với quyền dbo.
EXECUTE AS USER='q66_admin';
SELECT * FROM dbo.v_Toi;
BEGIN TRANSACTION;
EXEC dbo.sp_User66 'q66_sv01',0;
SELECT * FROM dbo.v_TaiKhoanChiTiet WHERE TenDangNhap='q66_sv01';
ROLLBACK;
REVERT;
GO
