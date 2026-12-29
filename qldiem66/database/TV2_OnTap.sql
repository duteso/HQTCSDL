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
EXEC sys.sp_help N'dbo.SinhVien';
SELECT * FROM dbo.v_SinhVienChiTiet;
SELECT * FROM dbo.v_SinhVienChiTiet WHERE MaCN='HTTT';
GO
SELECT OBJECT_NAME(object_id) AS Ten, definition AS NoiDung FROM sys.sql_modules WHERE definition LIKE N'%SinhVien%';

GO
-- Thực hành theo phân hệ. Mở cửa sổ mới với quyền dbo.
EXECUTE AS USER='q66_giaovu';
BEGIN TRANSACTION;
EXEC dbo.sp_LuuSinhVien 'THEM','SV99',@HoTen=N'Sinh viên thử',@Email='sv99@example.org',@MaLopHC='66HTTT1';
SELECT * FROM dbo.v_SinhVienChiTiet WHERE MaSV='SV99';
ROLLBACK;
REVERT;
GO
