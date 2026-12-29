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
EXEC sys.sp_help N'dbo.LopHocPhan';
SELECT * FROM dbo.v_LopHocPhanChiTiet;
EXEC dbo.sp_ThongKe;
GO
SELECT OBJECT_NAME(object_id) AS Ten, definition AS NoiDung FROM sys.sql_modules WHERE definition LIKE N'%LopHocPhan%';

GO
-- Thực hành theo phân hệ. Mở cửa sổ mới với quyền dbo.
EXECUTE AS USER='q66_giaovu';
BEGIN TRANSACTION;
EXEC dbo.sp_XepSinhVien 'SV01','HP03';
EXEC dbo.sp_ThongKe 'HP03';
ROLLBACK;
EXEC dbo.sp_ThongKe 'HP03';
REVERT;
GO
