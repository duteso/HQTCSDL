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
CREATE OR ALTER PROCEDURE dbo.sp_LuuSinhVien
    @ThaoTac VARCHAR(4),
    @MaSV VARCHAR(15),
    @HoTen NVARCHAR(100) = NULL,
    @NgaySinh DATE = NULL,
    @GioiTinh NVARCHAR(10) = NULL,
    @Email VARCHAR(100) = NULL,
    @DienThoai VARCHAR(15) = NULL,
    @DiaChi NVARCHAR(255) = NULL,
    @MaLopHC VARCHAR(15) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('GIAOVU','ADMIN'))
        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
    IF @ThaoTac IS NULL OR @ThaoTac NOT IN ('THEM','SUA','XOA')
        THROW 50001, N'Thao tác không hợp lệ.', 1;
 
    IF @ThaoTac = 'THEM'
        INSERT INTO dbo.SinhVien (MaSV, HoTen, NgaySinh,
            GioiTinh, Email, DienThoai,
            DiaChi, MaLopHC)
        VALUES (@MaSV, @HoTen, @NgaySinh,
            @GioiTinh, @Email, @DienThoai,
            @DiaChi, @MaLopHC);
    ELSE IF @ThaoTac = 'SUA'
    BEGIN
        UPDATE dbo.SinhVien
        SET HoTen = @HoTen,
            NgaySinh = @NgaySinh,
            GioiTinh = @GioiTinh,
            Email = @Email,
            DienThoai = @DienThoai,
            DiaChi = @DiaChi,
            MaLopHC = @MaLopHC
        WHERE MaSV = @MaSV;
        IF @@ROWCOUNT = 0
            THROW 50002, N'Không tìm thấy bản ghi.', 1;
    END
    ELSE
    BEGIN
        DELETE FROM dbo.SinhVien WHERE MaSV = @MaSV;
        IF @@ROWCOUNT = 0
            THROW 50002, N'Không tìm thấy bản ghi.', 1;
    END
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_LuuGiangVien
    @ThaoTac VARCHAR(4),
    @MaGV VARCHAR(15),
    @HoTen NVARCHAR(100) = NULL,
    @Email VARCHAR(150) = NULL,
    @DienThoai VARCHAR(20) = NULL,
    @BoMon NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('GIAOVU','ADMIN'))
        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
    IF @ThaoTac IS NULL OR @ThaoTac NOT IN ('THEM','SUA','XOA')
        THROW 50001, N'Thao tác không hợp lệ.', 1;
 
    IF @ThaoTac = 'THEM'
        INSERT INTO dbo.GiangVien (MaGV, HoTen, Email,
            DienThoai, BoMon)
        VALUES (@MaGV, @HoTen, @Email,
            @DienThoai, @BoMon);
    ELSE IF @ThaoTac = 'SUA'
    BEGIN
        UPDATE dbo.GiangVien
        SET HoTen = @HoTen,
            Email = @Email,
            DienThoai = @DienThoai,
            BoMon = @BoMon
        WHERE MaGV = @MaGV;
        IF @@ROWCOUNT = 0
            THROW 50002, N'Không tìm thấy bản ghi.', 1;
    END
    ELSE
    BEGIN
        DELETE FROM dbo.GiangVien WHERE MaGV = @MaGV;
        IF @@ROWCOUNT = 0
            THROW 50002, N'Không tìm thấy bản ghi.', 1;
    END
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_LuuMonHoc
    @ThaoTac VARCHAR(4),
    @MaMon VARCHAR(15),
    @TenMon NVARCHAR(100) = NULL,
    @SoTinChi INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('GIAOVU','ADMIN'))
        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
    IF @ThaoTac IS NULL OR @ThaoTac NOT IN ('THEM','SUA','XOA')
        THROW 50001, N'Thao tác không hợp lệ.', 1;
 
    IF @ThaoTac = 'THEM'
        INSERT INTO dbo.MonHoc (MaMon, TenMon, SoTinChi)
        VALUES (@MaMon, @TenMon, @SoTinChi);
    ELSE IF @ThaoTac = 'SUA'
    BEGIN
        UPDATE dbo.MonHoc
        SET TenMon = @TenMon,
            SoTinChi = @SoTinChi
        WHERE MaMon = @MaMon;
        IF @@ROWCOUNT = 0
            THROW 50002, N'Không tìm thấy bản ghi.', 1;
    END
    ELSE
    BEGIN
        DELETE FROM dbo.MonHoc WHERE MaMon = @MaMon;
        IF @@ROWCOUNT = 0
            THROW 50002, N'Không tìm thấy bản ghi.', 1;
    END
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_LuuLopHocPhan
    @ThaoTac VARCHAR(4),
    @MaLHP VARCHAR(15),
    @MaMon VARCHAR(15) = NULL,
    @MaGV VARCHAR(15) = NULL,
    @HocKy INT = NULL,
    @NamHoc INT = NULL,
    @SiSoToiDa INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('GIAOVU','ADMIN'))
        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
    IF @ThaoTac IS NULL OR @ThaoTac NOT IN ('THEM','SUA','XOA')
        THROW 50001, N'Thao tác không hợp lệ.', 1;
 
    IF @ThaoTac = 'THEM'
        INSERT INTO dbo.LopHocPhan (MaLHP, MaMon, MaGV,
            HocKy, NamHoc, SiSoToiDa)
        VALUES (@MaLHP, @MaMon, @MaGV,
            @HocKy, @NamHoc, @SiSoToiDa);
    ELSE IF @ThaoTac = 'SUA'
    BEGIN
        UPDATE dbo.LopHocPhan
        SET MaMon = @MaMon,
            MaGV = @MaGV,
            HocKy = @HocKy,
            NamHoc = @NamHoc,
            SiSoToiDa = @SiSoToiDa
        WHERE MaLHP = @MaLHP;
        IF @@ROWCOUNT = 0
            THROW 50002, N'Không tìm thấy bản ghi.', 1;
    END
    ELSE
    BEGIN
        DELETE FROM dbo.LopHocPhan WHERE MaLHP = @MaLHP;
        IF @@ROWCOUNT = 0
            THROW 50002, N'Không tìm thấy bản ghi.', 1;
    END
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_CapNhatDiem
    @MaSV VARCHAR(15), @MaLHP VARCHAR(15),
    @DiemQT DECIMAL(4,2), @DiemThi DECIMAL(4,2)
AS
BEGIN
    SET NOCOUNT ON;
    IF @DiemQT NOT BETWEEN 0 AND 10
       OR @DiemThi NOT BETWEEN 0 AND 10
        THROW 50003, N'Điểm phải nằm trong khoảng 0 đến 10.', 1;
 
    IF USER_NAME()<>N'dbo' AND NOT EXISTS
        (SELECT 1 FROM dbo.v_BangDiem WHERE MaSV=@MaSV AND MaLHP=@MaLHP)
        THROW 50101, N'Không thuộc lớp phụ trách.', 1;
    UPDATE dbo.KetQuaHocTap
    SET DiemQT = @DiemQT, DiemThi = @DiemThi
    WHERE MaSV = @MaSV AND MaLHP = @MaLHP
      AND (USER_NAME()=N'dbo' OR EXISTS
        (SELECT 1 FROM dbo.v_BangDiem WHERE MaSV=@MaSV AND MaLHP=@MaLHP));
    IF @@ROWCOUNT = 0
        THROW 50004, N'Sinh viên chưa được xếp vào lớp.', 1;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_XepSinhVien
    @MaSV VARCHAR(15), @MaLHP VARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('GIAOVU'))
        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @SiSoToiDa INT, @DaXep BIGINT;
        SELECT @SiSoToiDa = SiSoToiDa
        FROM dbo.LopHocPhan WITH (UPDLOCK, HOLDLOCK)
        WHERE MaLHP = @MaLHP;
 
        IF @SiSoToiDa IS NULL
            THROW 50008, N'Không tìm thấy lớp học phần.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.SinhVien
                       WHERE MaSV = @MaSV)
            THROW 50009, N'Không tìm thấy sinh viên.', 1;
        IF EXISTS (SELECT 1 FROM dbo.KetQuaHocTap
                   WHERE MaSV = @MaSV AND MaLHP = @MaLHP)
            THROW 50010, N'Sinh viên đã có trong lớp.', 1;
 
        SELECT @DaXep = COUNT_BIG(*)
        FROM dbo.KetQuaHocTap WHERE MaLHP = @MaLHP;
        IF @DaXep >= @SiSoToiDa
            THROW 50011, N'Lớp đã đủ sĩ số.', 1;
 
        INSERT INTO dbo.KetQuaHocTap
            (MaSV, MaLHP, DiemQT, DiemThi)
        VALUES (@MaSV, @MaLHP, NULL, NULL);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_User66
 @TenDangNhap VARCHAR(40), @HoatDong BIT
AS
BEGIN
 SET NOCOUNT ON;
    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('ADMIN'))
        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
 IF @TenDangNhap=USER_NAME() THROW 50102,N'Không tự khóa tài khoản.',1;
 UPDATE dbo.TaiKhoan SET HoatDong=@HoatDong WHERE TenDangNhap=@TenDangNhap;
 IF @@ROWCOUNT=0 THROW 50103,N'Không tìm thấy tài khoản.',1;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_ThongKe @MaLHP VARCHAR(15)=NULL
AS
BEGIN
 SET NOCOUNT ON;
    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('GIAOVU','GV'))
        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
 SELECT l.MaLHP,l.TenMon, COUNT(k.MaSV) AS SiSo, l.SiSoToiDa,
 dbo.fn_ChoTrong(l.MaLHP) AS ChoTrong, COUNT(v.Diem) AS DuDiem,
 SUM(CASE WHEN v.Diem>=5 THEN 1 ELSE 0 END) AS SoDat,
 SUM(CASE WHEN v.Diem<5 THEN 1 ELSE 0 END) AS ChuaDat,
 CAST(100.0*SUM(CASE WHEN v.Diem>=5 THEN 1 ELSE 0 END)
 /NULLIF(COUNT(v.Diem),0) AS DECIMAL(5,2)) AS TyLeDat,
 CAST(AVG(v.Diem) AS DECIMAL(4,2)) AS TrungBinh
 FROM dbo.v_LopHocPhanChiTiet l LEFT JOIN dbo.KetQuaHocTap k ON l.MaLHP=k.MaLHP
 CROSS APPLY (VALUES(dbo.fn_DiemTongKet(k.DiemQT,k.DiemThi))) v(Diem)
 WHERE (@MaLHP IS NULL OR l.MaLHP=@MaLHP)
 AND (USER_NAME()='dbo' OR EXISTS(SELECT 1 FROM dbo.v_LopHocPhan a WHERE a.MaLHP=l.MaLHP))
 GROUP BY l.MaLHP,l.TenMon,l.SiSoToiDa ORDER BY l.MaLHP;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_ChuyenLop
 @MaSV VARCHAR(15),@Tu VARCHAR(15),@Den VARCHAR(15)=NULL
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('GIAOVU'))
        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
 BEGIN TRY
  BEGIN TRANSACTION;
  IF @Tu=@Den THROW 50120,N'Lớp đích phải khác lớp nguồn.',1;
  IF @Den IS NOT NULL AND NOT EXISTS
   (SELECT 1 FROM dbo.LopHocPhan a JOIN dbo.LopHocPhan b ON a.MaMon=b.MaMon
    AND a.NamHoc=b.NamHoc AND a.HocKy=b.HocKy WHERE a.MaLHP=@Tu AND b.MaLHP=@Den)
   THROW 50121,N'Phải cùng môn và học kỳ.',1;
  DELETE dbo.KetQuaHocTap WHERE MaSV=@MaSV AND MaLHP=@Tu AND DiemQT IS NULL AND DiemThi IS NULL;
  IF @@ROWCOUNT<>1 THROW 50122,N'Không có đăng ký hoặc đã có điểm.',1;
  IF @Den IS NOT NULL
   INSERT dbo.KetQuaHocTap(MaSV,MaLHP) VALUES(@MaSV,@Den);
  COMMIT;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_LienHe66 @Email VARCHAR(150), @DienThoai VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro='SV')
 BEGIN
  IF DATALENGTH(@Email)>100 OR DATALENGTH(@DienThoai)>15 THROW 50123,N'Liên hệ quá dài.',1;
  UPDATE dbo.SinhVien SET Email=@Email,DienThoai=@DienThoai WHERE MaSV=(SELECT MaSV FROM dbo.v_Toi);
 END
 ELSE IF EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro='GV')
  UPDATE dbo.GiangVien SET Email=@Email,DienThoai=@DienThoai WHERE MaGV=(SELECT MaGV FROM dbo.v_Toi);
 ELSE THROW 50124,N'Không có hồ sơ cá nhân.',1;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_TaoTaiKhoan
 @TenDangNhap VARCHAR(40), @MatKhauHash VARCHAR(255), @VaiTro VARCHAR(15),
 @MaSV VARCHAR(15)=NULL, @MaGV VARCHAR(15)=NULL
AS
BEGIN
 SET XACT_ABORT ON;
 SET NOCOUNT ON;
 IF USER_NAME()<>'dbo' THROW 50130,N'Chỉ chủ CSDL được cấp danh tính thử.',1;
 IF @TenDangNhap IS NULL OR LEFT(@TenDangNhap,4)<>'q66_'
  OR @TenDangNhap COLLATE Latin1_General_100_BIN2 LIKE '%[^a-z0-9_]%'
  OR @VaiTro IS NULL OR @VaiTro NOT IN ('ADMIN','GIAOVU','GV','SV')
  THROW 50131,N'Tên hoặc vai trò không hợp lệ.',1;
 DECLARE @cmd NVARCHAR(500)=N'CREATE USER '+QUOTENAME(@TenDangNhap)
  +N' WITHOUT LOGIN; ALTER ROLE '+QUOTENAME('q66_r_'+LOWER(@VaiTro))
  +N' ADD MEMBER '+QUOTENAME(@TenDangNhap)+N';';
 BEGIN TRY
  BEGIN TRANSACTION;
  INSERT dbo.TaiKhoan(TenDangNhap,MatKhauHash,VaiTro,MaSV,MaGV)
  VALUES(@TenDangNhap,@MatKhauHash,@VaiTro,@MaSV,@MaGV);
  EXEC sys.sp_executesql @cmd;
  COMMIT;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH
END
GO
