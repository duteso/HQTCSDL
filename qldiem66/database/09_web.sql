-- Chạy sau 00 hoặc 01–06. Không thay đổi 8 bảng nghiệp vụ.
IF DB_NAME()<>N'HocVu66_Nhom4' THROW 50140,N'Sai cơ sở dữ liệu.',1;
IF USER_ID(N'hv_web') IS NULL CREATE USER hv_web WITHOUT LOGIN;
GO
CREATE OR ALTER PROCEDURE dbo.sp_WebLogin @Ten VARCHAR(40)
AS
BEGIN
 SET NOCOUNT ON;
 SELECT MatKhauHash FROM dbo.TaiKhoan WHERE TenDangNhap=@Ten AND HoatDong=1 AND MatKhauHash<>'DEMO_ONLY';
END
GO
GRANT EXECUTE ON dbo.sp_WebLogin TO hv_web;
DECLARE @sql NVARCHAR(MAX)=N'';
SELECT @sql+=N'GRANT IMPERSONATE ON USER::'+QUOTENAME(t.TenDangNhap)+N' TO hv_web;'
FROM dbo.TaiKhoan t JOIN sys.database_principals p ON p.name=t.TenDangNhap
WHERE p.authentication_type=0 AND p.type='S' AND t.TenDangNhap LIKE 'q66[_]%';
EXEC sys.sp_executesql @sql;
GO
-- Thủ tục nội bộ chỉ được gọi qua thủ tục kiểm tra quyền bên dưới.
CREATE OR ALTER PROCEDURE dbo.sp_WebAccountOwner
 @Op VARCHAR(10), @Ten VARCHAR(40), @Hash VARCHAR(255), @Role VARCHAR(15),
 @Ma VARCHAR(15), @Email VARCHAR(100), @HoTen NVARCHAR(100)
WITH EXECUTE AS OWNER
AS
BEGIN
 SET XACT_ABORT ON;
 SET NOCOUNT ON;
 IF @Ten IS NULL OR @Ten NOT LIKE 'q66[_]_%' OR @Ten COLLATE Latin1_General_100_BIN2 LIKE '%[^a-z0-9_]%'
    THROW 50141,N'Tên tài khoản không hợp lệ.',1;
 DECLARE @sql NVARCHAR(500), @SV VARCHAR(15), @GV VARCHAR(15);
 BEGIN TRY
  BEGIN TRANSACTION;
  IF @Op IN ('add','approve')
  BEGIN
   IF @Role IS NULL OR @Role NOT IN ('SV','GV','GIAOVU') OR LEN(ISNULL(@Hash,''))<60
      THROW 50142,N'Kiểm tra vai trò và mật khẩu.',1;
   IF @Role='SV' SET @SV=@Ma;
   IF @Role='GV' SET @GV=@Ma;
   IF @Op='approve' AND (@Role<>'SV' OR NOT EXISTS
     (SELECT 1 FROM dbo.SinhVien WITH(UPDLOCK,HOLDLOCK) WHERE MaSV=@SV AND Email=@Email AND HoTen=@HoTen))
      THROW 50143,N'Mã, họ tên hoặc email không khớp hồ sơ sinh viên.',1;
   EXEC dbo.sp_TaoTaiKhoan @Ten,@Hash,@Role,@SV,@GV;
   SET @sql=N'GRANT IMPERSONATE ON USER::'+QUOTENAME(@Ten)+N' TO hv_web;';
   EXEC sys.sp_executesql @sql;
  END
  ELSE
  BEGIN
   IF NOT EXISTS(SELECT 1 FROM dbo.TaiKhoan WITH(UPDLOCK,HOLDLOCK) WHERE TenDangNhap=@Ten AND VaiTro<>'ADMIN')
      THROW 50144,N'Không tìm thấy tài khoản hoặc tài khoản được bảo vệ.',1;
   IF @Op='edit' AND LEN(ISNULL(@Hash,''))>=60
      UPDATE dbo.TaiKhoan SET MatKhauHash=@Hash WHERE TenDangNhap=@Ten;
   ELSE IF @Op='delete'
   BEGIN
    IF NOT EXISTS(SELECT 1 FROM sys.database_principals WHERE name=@Ten AND authentication_type=0 AND type='S')
       THROW 50145,N'Không phải người dùng nội bộ.',1;
    DELETE dbo.TaiKhoan WHERE TenDangNhap=@Ten;
    SET @sql=N'DROP USER '+QUOTENAME(@Ten);
    EXEC sys.sp_executesql @sql;
   END
   ELSE THROW 50146,N'Thao tác không hợp lệ.',1;
  END
  COMMIT;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_WebAccount
 @Op VARCHAR(10), @Ten VARCHAR(40), @Hash VARCHAR(255)=NULL, @Role VARCHAR(15)=NULL,
 @Ma VARCHAR(15)=NULL, @Email VARCHAR(100)=NULL, @HoTen NVARCHAR(100)=NULL
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.v_Toi WHERE VaiTro='ADMIN') OR USER_NAME()=@Ten
    THROW 50147,N'Không được thực hiện thao tác này.',1;
 EXEC dbo.sp_WebAccountOwner @Op,@Ten,@Hash,@Role,@Ma,@Email,@HoTen;
END
GO
GRANT EXECUTE ON dbo.sp_WebAccount TO q66_r_admin;
GO
