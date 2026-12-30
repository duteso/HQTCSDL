USE master;
GO
IF DB_ID(N'HocVu66_Nhom4') IS NOT NULL
BEGIN
 RAISERROR(N'CSDL đã tồn tại. Dừng để giữ dữ liệu. Đóng cửa sổ này, mở cửa sổ mới để chạy 07 hoặc 08.',16,1);
 SET NOEXEC ON;
END;
GO
CREATE DATABASE [HocVu66_Nhom4] COLLATE Vietnamese_CI_AS;
GO
IF DB_ID(N'HocVu66_Nhom4') IS NULL SET NOEXEC ON;
GO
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
BEGIN TRY
 BEGIN TRANSACTION;
 -- 01_schema
 EXEC sys.sp_executesql N'CREATE TABLE dbo.ChuyenNganh (
    MaCN VARCHAR(10) NOT NULL,
    TenCN NVARCHAR(100) NOT NULL UNIQUE,
    CONSTRAINT PK_ChuyenNganh PRIMARY KEY (MaCN)
);
CREATE TABLE dbo.LopHanhChinh (
    MaLopHC VARCHAR(15) NOT NULL,
    TenLopHC NVARCHAR(50) NOT NULL,
    MaCN VARCHAR(10) NOT NULL,
    KhoaHoc NVARCHAR(20) NOT NULL,
    CONSTRAINT PK_LopHanhChinh PRIMARY KEY (MaLopHC),
    FOREIGN KEY (MaCN) REFERENCES dbo.ChuyenNganh(MaCN)
);
CREATE TABLE dbo.MonHoc (
    MaMon VARCHAR(15) NOT NULL,
    TenMon NVARCHAR(100) NOT NULL,
    SoTinChi INT NOT NULL,
    CONSTRAINT PK_MonHoc PRIMARY KEY (MaMon),
    CONSTRAINT CK_MonHoc CHECK (SoTinChi>0)
);
CREATE TABLE dbo.GiangVien (
    MaGV VARCHAR(15) NOT NULL,
    HoTen NVARCHAR(100) NOT NULL,
    Email VARCHAR(150) NOT NULL UNIQUE,
    DienThoai VARCHAR(20) NULL,
    BoMon NVARCHAR(100) NULL,
    CONSTRAINT PK_GiangVien PRIMARY KEY (MaGV)
);
CREATE TABLE dbo.SinhVien (
    MaSV VARCHAR(15) NOT NULL,
    HoTen NVARCHAR(100) NOT NULL,
    NgaySinh DATE NULL,
    GioiTinh NVARCHAR(10) NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    DienThoai VARCHAR(15) NULL,
    DiaChi NVARCHAR(255) NULL,
    MaLopHC VARCHAR(15) NOT NULL,
    CONSTRAINT PK_SinhVien PRIMARY KEY (MaSV),
    FOREIGN KEY (MaLopHC) REFERENCES dbo.LopHanhChinh(MaLopHC)
);
CREATE TABLE dbo.TaiKhoan (
    TenDangNhap VARCHAR(40) NOT NULL,
    MatKhauHash VARCHAR(255) NOT NULL,
    VaiTro VARCHAR(15) NOT NULL,
    MaSV VARCHAR(15) NULL,
    MaGV VARCHAR(15) NULL,
    HoatDong BIT NOT NULL DEFAULT (1),
    CONSTRAINT PK_TaiKhoan PRIMARY KEY (TenDangNhap),
    FOREIGN KEY (MaSV) REFERENCES dbo.SinhVien(MaSV),
    FOREIGN KEY (MaGV) REFERENCES dbo.GiangVien(MaGV),
    CONSTRAINT CK_TaiKhoan CHECK ((VaiTro=''SV'' AND MaSV IS NOT NULL AND MaGV IS NULL)
      OR (VaiTro=''GV'' AND MaGV IS NOT NULL AND MaSV IS NULL)
      OR (VaiTro IN (''ADMIN'',''GIAOVU'') AND MaSV IS NULL AND MaGV IS NULL))
);
CREATE TABLE dbo.LopHocPhan (
    MaLHP VARCHAR(15) NOT NULL,
    MaMon VARCHAR(15) NOT NULL,
    MaGV VARCHAR(15) NOT NULL,
    HocKy INT NOT NULL,
    NamHoc INT NOT NULL,
    SiSoToiDa INT NOT NULL,
    CONSTRAINT PK_LopHocPhan PRIMARY KEY (MaLHP),
    FOREIGN KEY (MaMon) REFERENCES dbo.MonHoc(MaMon),
    FOREIGN KEY (MaGV) REFERENCES dbo.GiangVien(MaGV),
    CONSTRAINT CK_LopHocPhan CHECK (HocKy>0 AND SiSoToiDa>0)
);
CREATE TABLE dbo.KetQuaHocTap (
    MaSV VARCHAR(15) NOT NULL,
    MaLHP VARCHAR(15) NOT NULL,
    DiemQT DECIMAL(4,2) NULL,
    DiemThi DECIMAL(4,2) NULL,
    CONSTRAINT PK_KetQuaHocTap PRIMARY KEY (MaSV, MaLHP),
    FOREIGN KEY (MaSV) REFERENCES dbo.SinhVien(MaSV),
    FOREIGN KEY (MaLHP) REFERENCES dbo.LopHocPhan(MaLHP),
    CONSTRAINT CK_KetQuaHocTap CHECK ((DiemQT IS NULL OR DiemQT BETWEEN 0 AND 10) AND (DiemThi IS NULL OR DiemThi BETWEEN 0 AND 10))
);

CREATE UNIQUE INDEX UX_TK_SV ON dbo.TaiKhoan(MaSV) WHERE MaSV IS NOT NULL;
CREATE UNIQUE INDEX UX_TK_GV ON dbo.TaiKhoan(MaGV) WHERE MaGV IS NOT NULL;
CREATE INDEX IX_KQ_Lop ON dbo.KetQuaHocTap(MaLHP,MaSV);';
 -- 02_logic
 EXEC sys.sp_executesql N'CREATE OR ALTER FUNCTION dbo.fn_DiemTongKet
    (@DiemQT DECIMAL(4,2), @DiemThi DECIMAL(4,2))
RETURNS DECIMAL(4,1)
AS
BEGIN
    IF @DiemQT IS NULL OR @DiemThi IS NULL RETURN NULL;
    RETURN CAST(ROUND(@DiemQT * 0.4 + @DiemThi * 0.6, 1)
                AS DECIMAL(4,1));
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER FUNCTION dbo.fn_KetQua
    (@DiemTongKet DECIMAL(4,1))
RETURNS NVARCHAR(15)
AS
BEGIN
    RETURN CASE
        WHEN @DiemTongKet IS NULL THEN N''Chưa đủ điểm''
        WHEN @DiemTongKet >= 5.0 THEN N''Đạt''
        ELSE N''Chưa đạt''
    END;
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_SinhVienChiTiet
AS
SELECT s.MaSV, s.HoTen, s.NgaySinh, s.GioiTinh,
       s.Email, s.DienThoai, s.DiaChi,
       l.MaLopHC, l.TenLopHC, c.MaCN, c.TenCN
FROM dbo.SinhVien AS s
JOIN dbo.LopHanhChinh AS l ON l.MaLopHC = s.MaLopHC
JOIN dbo.ChuyenNganh AS c ON c.MaCN = l.MaCN;';
 EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_LopHocPhanChiTiet
AS
SELECT l.MaLHP, l.MaMon, m.TenMon, m.SoTinChi,
       l.MaGV, g.HoTen AS TenGiangVien,
       l.HocKy, l.NamHoc, l.SiSoToiDa
FROM dbo.LopHocPhan AS l
JOIN dbo.MonHoc AS m ON m.MaMon = l.MaMon
JOIN dbo.GiangVien AS g ON g.MaGV = l.MaGV;';
 EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_KetQuaHocTap
AS
SELECT k.MaSV, s.HoTen, k.MaLHP,
       l.MaMon, m.TenMon, l.MaGV, l.HocKy, l.NamHoc,
       k.DiemQT, k.DiemThi
FROM dbo.KetQuaHocTap AS k
JOIN dbo.SinhVien AS s ON s.MaSV = k.MaSV
JOIN dbo.LopHocPhan AS l ON l.MaLHP = k.MaLHP
JOIN dbo.MonHoc AS m ON m.MaMon = l.MaMon;';
 EXEC sys.sp_executesql N'CREATE OR ALTER TRIGGER dbo.tr_KetQuaHocTap_KiemTra
ON dbo.KetQuaHocTap
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted
        WHERE DiemQT NOT BETWEEN 0 AND 10
           OR DiemThi NOT BETWEEN 0 AND 10
    )
        THROW 50005, N''Điểm phải nằm trong khoảng 0 đến 10.'', 1;
 
    DECLARE @SoLop BIGINT;
    SELECT @SoLop = COUNT_BIG(*)
    FROM dbo.LopHocPhan AS l WITH (UPDLOCK, HOLDLOCK)
    JOIN (SELECT DISTINCT MaLHP FROM inserted) AS i
      ON i.MaLHP = l.MaLHP;
 
    IF EXISTS (
        SELECT 1 FROM dbo.LopHocPhan AS l
        JOIN (SELECT DISTINCT MaLHP FROM inserted) AS i
          ON i.MaLHP = l.MaLHP
        WHERE (SELECT COUNT_BIG(*) FROM dbo.KetQuaHocTap AS k
               WHERE k.MaLHP = l.MaLHP) > l.SiSoToiDa
    )
        THROW 50006, N''Lớp đã vượt sĩ số tối đa.'', 1;
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER TRIGGER dbo.tr_LopHocPhan_KiemTraSiSo
ON dbo.LopHocPhan
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(SiSoToiDa) AND EXISTS (
        SELECT 1 FROM inserted AS i
        WHERE i.SiSoToiDa < 1 OR
              i.SiSoToiDa < (
                  SELECT COUNT_BIG(*)
                  FROM dbo.KetQuaHocTap AS k
                  WHERE k.MaLHP = i.MaLHP
              )
    )
        THROW 50007, N''Sĩ số tối đa không hợp lệ.'', 1;
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER FUNCTION dbo.fn_ChoTrong(@MaLHP VARCHAR(15))
RETURNS INT AS
BEGIN
    RETURN (SELECT l.SiSoToiDa-COUNT(k.MaSV)
        FROM dbo.LopHocPhan l LEFT JOIN dbo.KetQuaHocTap k ON l.MaLHP=k.MaLHP
        WHERE l.MaLHP=@MaLHP GROUP BY l.SiSoToiDa);
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_TaiKhoanChiTiet AS
SELECT t.TenDangNhap,t.VaiTro,t.MaGV,t.MaSV,t.HoatDong,COALESCE(s.HoTen,g.HoTen) AS HoTen
FROM dbo.TaiKhoan t LEFT JOIN dbo.SinhVien s ON s.MaSV=t.MaSV
LEFT JOIN dbo.GiangVien g ON g.MaGV=t.MaGV;';
 EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_GiangVienChiTiet AS
SELECT g.*, (SELECT COUNT(*) FROM dbo.LopHocPhan l WHERE l.MaGV=g.MaGV) AS SoLop
FROM dbo.GiangVien g;';
 EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_Toi AS
SELECT * FROM dbo.v_TaiKhoanChiTiet WHERE TenDangNhap=USER_NAME() AND HoatDong=1;';
 EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_DiemCaNhan AS
SELECT k.*,dbo.fn_DiemTongKet(k.DiemQT,k.DiemThi) AS DiemTK,
 dbo.fn_KetQua(dbo.fn_DiemTongKet(k.DiemQT,k.DiemThi)) AS KetQua
FROM dbo.v_KetQuaHocTap k JOIN dbo.v_Toi t ON t.MaSV=k.MaSV AND t.VaiTro=''SV'';';
 EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_BangDiem AS
SELECT k.* FROM dbo.v_KetQuaHocTap k JOIN dbo.v_Toi t ON k.MaGV=t.MaGV AND t.VaiTro=''GV'';';
 EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_LopHocPhan AS
SELECT l.* FROM dbo.v_LopHocPhanChiTiet l CROSS JOIN dbo.v_Toi t
WHERE t.VaiTro=''GIAOVU'' OR t.MaGV=l.MaGV OR EXISTS
(SELECT 1 FROM dbo.KetQuaHocTap k WHERE k.MaLHP=l.MaLHP AND k.MaSV=t.MaSV);';
 EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_HoSoCaNhan AS
SELECT t.TenDangNhap,t.VaiTro,t.HoTen,t.MaSV,t.MaGV,
 COALESCE(g.Email,s.Email) AS Email, COALESCE(g.DienThoai,s.DienThoai) AS DienThoai,
 g.BoMon,s.MaLopHC,s.NgaySinh,s.GioiTinh,s.DiaChi
FROM dbo.v_Toi t LEFT JOIN dbo.GiangVien g ON g.MaGV=t.MaGV
LEFT JOIN dbo.SinhVien s ON s.MaSV=t.MaSV;';
 -- 03_procedures
 EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_LuuSinhVien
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
    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''GIAOVU'',''ADMIN''))
        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
    IF @ThaoTac IS NULL OR @ThaoTac NOT IN (''THEM'',''SUA'',''XOA'')
        THROW 50001, N''Thao tác không hợp lệ.'', 1;
 
    IF @ThaoTac = ''THEM''
        INSERT INTO dbo.SinhVien (MaSV, HoTen, NgaySinh,
            GioiTinh, Email, DienThoai,
            DiaChi, MaLopHC)
        VALUES (@MaSV, @HoTen, @NgaySinh,
            @GioiTinh, @Email, @DienThoai,
            @DiaChi, @MaLopHC);
    ELSE IF @ThaoTac = ''SUA''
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
            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
    END
    ELSE
    BEGIN
        DELETE FROM dbo.SinhVien WHERE MaSV = @MaSV;
        IF @@ROWCOUNT = 0
            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
    END
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_LuuGiangVien
    @ThaoTac VARCHAR(4),
    @MaGV VARCHAR(15),
    @HoTen NVARCHAR(100) = NULL,
    @Email VARCHAR(150) = NULL,
    @DienThoai VARCHAR(20) = NULL,
    @BoMon NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''GIAOVU'',''ADMIN''))
        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
    IF @ThaoTac IS NULL OR @ThaoTac NOT IN (''THEM'',''SUA'',''XOA'')
        THROW 50001, N''Thao tác không hợp lệ.'', 1;
 
    IF @ThaoTac = ''THEM''
        INSERT INTO dbo.GiangVien (MaGV, HoTen, Email,
            DienThoai, BoMon)
        VALUES (@MaGV, @HoTen, @Email,
            @DienThoai, @BoMon);
    ELSE IF @ThaoTac = ''SUA''
    BEGIN
        UPDATE dbo.GiangVien
        SET HoTen = @HoTen,
            Email = @Email,
            DienThoai = @DienThoai,
            BoMon = @BoMon
        WHERE MaGV = @MaGV;
        IF @@ROWCOUNT = 0
            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
    END
    ELSE
    BEGIN
        DELETE FROM dbo.GiangVien WHERE MaGV = @MaGV;
        IF @@ROWCOUNT = 0
            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
    END
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_LuuMonHoc
    @ThaoTac VARCHAR(4),
    @MaMon VARCHAR(15),
    @TenMon NVARCHAR(100) = NULL,
    @SoTinChi INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''GIAOVU'',''ADMIN''))
        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
    IF @ThaoTac IS NULL OR @ThaoTac NOT IN (''THEM'',''SUA'',''XOA'')
        THROW 50001, N''Thao tác không hợp lệ.'', 1;
 
    IF @ThaoTac = ''THEM''
        INSERT INTO dbo.MonHoc (MaMon, TenMon, SoTinChi)
        VALUES (@MaMon, @TenMon, @SoTinChi);
    ELSE IF @ThaoTac = ''SUA''
    BEGIN
        UPDATE dbo.MonHoc
        SET TenMon = @TenMon,
            SoTinChi = @SoTinChi
        WHERE MaMon = @MaMon;
        IF @@ROWCOUNT = 0
            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
    END
    ELSE
    BEGIN
        DELETE FROM dbo.MonHoc WHERE MaMon = @MaMon;
        IF @@ROWCOUNT = 0
            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
    END
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_LuuLopHocPhan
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
    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''GIAOVU'',''ADMIN''))
        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
    IF @ThaoTac IS NULL OR @ThaoTac NOT IN (''THEM'',''SUA'',''XOA'')
        THROW 50001, N''Thao tác không hợp lệ.'', 1;
 
    IF @ThaoTac = ''THEM''
        INSERT INTO dbo.LopHocPhan (MaLHP, MaMon, MaGV,
            HocKy, NamHoc, SiSoToiDa)
        VALUES (@MaLHP, @MaMon, @MaGV,
            @HocKy, @NamHoc, @SiSoToiDa);
    ELSE IF @ThaoTac = ''SUA''
    BEGIN
        UPDATE dbo.LopHocPhan
        SET MaMon = @MaMon,
            MaGV = @MaGV,
            HocKy = @HocKy,
            NamHoc = @NamHoc,
            SiSoToiDa = @SiSoToiDa
        WHERE MaLHP = @MaLHP;
        IF @@ROWCOUNT = 0
            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
    END
    ELSE
    BEGIN
        DELETE FROM dbo.LopHocPhan WHERE MaLHP = @MaLHP;
        IF @@ROWCOUNT = 0
            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
    END
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_CapNhatDiem
    @MaSV VARCHAR(15), @MaLHP VARCHAR(15),
    @DiemQT DECIMAL(4,2), @DiemThi DECIMAL(4,2)
AS
BEGIN
    SET NOCOUNT ON;
    IF @DiemQT NOT BETWEEN 0 AND 10
       OR @DiemThi NOT BETWEEN 0 AND 10
        THROW 50003, N''Điểm phải nằm trong khoảng 0 đến 10.'', 1;
 
    IF USER_NAME()<>N''dbo'' AND NOT EXISTS
        (SELECT 1 FROM dbo.v_BangDiem WHERE MaSV=@MaSV AND MaLHP=@MaLHP)
        THROW 50101, N''Không thuộc lớp phụ trách.'', 1;
    UPDATE dbo.KetQuaHocTap
    SET DiemQT = @DiemQT, DiemThi = @DiemThi
    WHERE MaSV = @MaSV AND MaLHP = @MaLHP
      AND (USER_NAME()=N''dbo'' OR EXISTS
        (SELECT 1 FROM dbo.v_BangDiem WHERE MaSV=@MaSV AND MaLHP=@MaLHP));
    IF @@ROWCOUNT = 0
        THROW 50004, N''Sinh viên chưa được xếp vào lớp.'', 1;
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_XepSinhVien
    @MaSV VARCHAR(15), @MaLHP VARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''GIAOVU''))
        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @SiSoToiDa INT, @DaXep BIGINT;
        SELECT @SiSoToiDa = SiSoToiDa
        FROM dbo.LopHocPhan WITH (UPDLOCK, HOLDLOCK)
        WHERE MaLHP = @MaLHP;
 
        IF @SiSoToiDa IS NULL
            THROW 50008, N''Không tìm thấy lớp học phần.'', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.SinhVien
                       WHERE MaSV = @MaSV)
            THROW 50009, N''Không tìm thấy sinh viên.'', 1;
        IF EXISTS (SELECT 1 FROM dbo.KetQuaHocTap
                   WHERE MaSV = @MaSV AND MaLHP = @MaLHP)
            THROW 50010, N''Sinh viên đã có trong lớp.'', 1;
 
        SELECT @DaXep = COUNT_BIG(*)
        FROM dbo.KetQuaHocTap WHERE MaLHP = @MaLHP;
        IF @DaXep >= @SiSoToiDa
            THROW 50011, N''Lớp đã đủ sĩ số.'', 1;
 
        INSERT INTO dbo.KetQuaHocTap
            (MaSV, MaLHP, DiemQT, DiemThi)
        VALUES (@MaSV, @MaLHP, NULL, NULL);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_User66
 @TenDangNhap VARCHAR(40), @HoatDong BIT
AS
BEGIN
 SET NOCOUNT ON;
    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''ADMIN''))
        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
 IF @TenDangNhap=USER_NAME() THROW 50102,N''Không tự khóa tài khoản.'',1;
 UPDATE dbo.TaiKhoan SET HoatDong=@HoatDong WHERE TenDangNhap=@TenDangNhap;
 IF @@ROWCOUNT=0 THROW 50103,N''Không tìm thấy tài khoản.'',1;
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_ThongKe @MaLHP VARCHAR(15)=NULL
AS
BEGIN
 SET NOCOUNT ON;
    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''GIAOVU'',''GV''))
        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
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
 AND (USER_NAME()=''dbo'' OR EXISTS(SELECT 1 FROM dbo.v_LopHocPhan a WHERE a.MaLHP=l.MaLHP))
 GROUP BY l.MaLHP,l.TenMon,l.SiSoToiDa ORDER BY l.MaLHP;
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_ChuyenLop
 @MaSV VARCHAR(15),@Tu VARCHAR(15),@Den VARCHAR(15)=NULL
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''GIAOVU''))
        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
 BEGIN TRY
  BEGIN TRANSACTION;
  IF @Tu=@Den THROW 50120,N''Lớp đích phải khác lớp nguồn.'',1;
  IF @Den IS NOT NULL AND NOT EXISTS
   (SELECT 1 FROM dbo.LopHocPhan a JOIN dbo.LopHocPhan b ON a.MaMon=b.MaMon
    AND a.NamHoc=b.NamHoc AND a.HocKy=b.HocKy WHERE a.MaLHP=@Tu AND b.MaLHP=@Den)
   THROW 50121,N''Phải cùng môn và học kỳ.'',1;
  DELETE dbo.KetQuaHocTap WHERE MaSV=@MaSV AND MaLHP=@Tu AND DiemQT IS NULL AND DiemThi IS NULL;
  IF @@ROWCOUNT<>1 THROW 50122,N''Không có đăng ký hoặc đã có điểm.'',1;
  IF @Den IS NOT NULL
   INSERT dbo.KetQuaHocTap(MaSV,MaLHP) VALUES(@MaSV,@Den);
  COMMIT;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_LienHe66 @Email VARCHAR(150), @DienThoai VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro=''SV'')
 BEGIN
  IF DATALENGTH(@Email)>100 OR DATALENGTH(@DienThoai)>15 THROW 50123,N''Liên hệ quá dài.'',1;
  UPDATE dbo.SinhVien SET Email=@Email,DienThoai=@DienThoai WHERE MaSV=(SELECT MaSV FROM dbo.v_Toi);
 END
 ELSE IF EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro=''GV'')
  UPDATE dbo.GiangVien SET Email=@Email,DienThoai=@DienThoai WHERE MaGV=(SELECT MaGV FROM dbo.v_Toi);
 ELSE THROW 50124,N''Không có hồ sơ cá nhân.'',1;
END';
 EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_TaoTaiKhoan
 @TenDangNhap VARCHAR(40), @MatKhauHash VARCHAR(255), @VaiTro VARCHAR(15),
 @MaSV VARCHAR(15)=NULL, @MaGV VARCHAR(15)=NULL
AS
BEGIN
 SET XACT_ABORT ON;
 SET NOCOUNT ON;
 IF USER_NAME()<>''dbo'' THROW 50130,N''Chỉ chủ CSDL được cấp danh tính thử.'',1;
 IF @TenDangNhap IS NULL OR LEFT(@TenDangNhap,4)<>''q66_''
  OR @TenDangNhap COLLATE Latin1_General_100_BIN2 LIKE ''%[^a-z0-9_]%''
  OR @VaiTro IS NULL OR @VaiTro NOT IN (''ADMIN'',''GIAOVU'',''GV'',''SV'')
  THROW 50131,N''Tên hoặc vai trò không hợp lệ.'',1;
 DECLARE @cmd NVARCHAR(500)=N''CREATE USER ''+QUOTENAME(@TenDangNhap)
  +N'' WITHOUT LOGIN; ALTER ROLE ''+QUOTENAME(''q66_r_''+LOWER(@VaiTro))
  +N'' ADD MEMBER ''+QUOTENAME(@TenDangNhap)+N'';'';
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
END';
 -- 04_demo
 EXEC sys.sp_executesql N'BEGIN TRANSACTION;
INSERT dbo.ChuyenNganh VALUES (''HTTT'',N''Hệ thống thông tin''),(''ATTT'',N''An toàn thông tin''),(''KTPM'',N''Kỹ thuật phần mềm''),(''TTNT'',N''Trí tuệ nhân tạo'');
INSERT dbo.LopHanhChinh VALUES (''66HTTT1'',N''66HTTT1'',''HTTT'',N''66''),(''66HTTT2'',N''66HTTT2'',''HTTT'',N''66'');
INSERT dbo.MonHoc VALUES (''CSDL'',N''Hệ quản trị cơ sở dữ liệu'',3),(''PTW'',N''Nền tảng phát triển web'',3);

INSERT INTO dbo.GiangVien (MaGV, HoTen, Email)
VALUES
(N''GV01'', N''Nguyễn Minh Anh'', N''gv01@example.org''),
(N''GV02'', N''Trần Hải Nam'', N''gv02@example.org'');
INSERT INTO dbo.SinhVien (MaSV, HoTen, MaLopHC, Email)
VALUES
(N''SV01'', N''Dương Thế Sơn'', N''66HTTT1'', N''sv01@example.org''),
(N''SV02'', N''Lê Phương Linh'', N''66HTTT1'', N''sv02@example.org''),
(N''SV03'', N''Phạm Đức Huy'', N''66HTTT2'', N''sv03@example.org'');
INSERT INTO dbo.TaiKhoan (TenDangNhap, MatKhauHash, VaiTro, MaSV, MaGV)
VALUES
(N''q66_admin'', ''DEMO_ONLY'', N''ADMIN'', NULL, NULL),
(N''q66_giaovu'', ''DEMO_ONLY'', N''GIAOVU'', NULL, NULL),
(N''q66_gv01'', ''DEMO_ONLY'', N''GV'', NULL, N''GV01''),
(N''q66_gv02'', ''DEMO_ONLY'', N''GV'', NULL, N''GV02''),
(N''q66_sv01'', ''DEMO_ONLY'', N''SV'', N''SV01'', NULL),
(N''q66_sv02'', ''DEMO_ONLY'', N''SV'', N''SV02'', NULL),
(N''q66_sv03'', ''DEMO_ONLY'', N''SV'', N''SV03'', NULL);
INSERT INTO dbo.LopHocPhan (MaLHP, MaMon, MaGV, HocKy, NamHoc, SiSoToiDa)
VALUES
(N''HP01'', N''CSDL'', N''GV01'', 1, 2026, 40),
(N''HP02'', N''CSDL'', N''GV02'', 1, 2026, 1),
(N''HP03'', N''CSDL'', N''GV02'', 1, 2026, 30),
(N''HP04'', N''PTW'', N''GV01'', 2, 2025, 30);
INSERT INTO dbo.KetQuaHocTap (MaLHP, MaSV, DiemQT, DiemThi)
VALUES
(N''HP01'', N''SV01'', 8, 7.5),
(N''HP01'', N''SV02'', NULL, NULL),
(N''HP02'', N''SV03'', NULL, NULL),
(N''HP04'', N''SV01'', 9, 8),
(N''HP04'', N''SV02'', 6, 7);
COMMIT;';
 -- 05_roles
 EXEC sys.sp_executesql N'CREATE ROLE q66_r_admin AUTHORIZATION dbo;
GRANT SELECT ON dbo.v_Toi TO q66_r_admin;
GRANT SELECT ON dbo.v_TaiKhoanChiTiet TO q66_r_admin;
GRANT EXECUTE ON dbo.sp_User66 TO q66_r_admin;
GRANT SELECT ON dbo.v_SinhVienChiTiet TO q66_r_admin;
GRANT SELECT ON dbo.v_GiangVienChiTiet TO q66_r_admin;
GRANT SELECT ON dbo.v_LopHocPhanChiTiet TO q66_r_admin;
GRANT SELECT ON dbo.ChuyenNganh TO q66_r_admin;
GRANT SELECT ON dbo.LopHanhChinh TO q66_r_admin;
GRANT SELECT ON dbo.MonHoc TO q66_r_admin;
GRANT EXECUTE ON dbo.sp_LuuSinhVien TO q66_r_admin;
GRANT EXECUTE ON dbo.sp_LuuGiangVien TO q66_r_admin;
GRANT EXECUTE ON dbo.sp_LuuMonHoc TO q66_r_admin;
GRANT EXECUTE ON dbo.sp_LuuLopHocPhan TO q66_r_admin;
CREATE ROLE q66_r_giaovu AUTHORIZATION dbo;
GRANT SELECT ON dbo.v_Toi TO q66_r_giaovu;
GRANT SELECT ON dbo.v_LopHocPhan TO q66_r_giaovu;
GRANT EXECUTE ON dbo.sp_XepSinhVien TO q66_r_giaovu;
GRANT EXECUTE ON dbo.sp_ThongKe TO q66_r_giaovu;
GRANT SELECT ON dbo.v_SinhVienChiTiet TO q66_r_giaovu;
GRANT SELECT ON dbo.v_GiangVienChiTiet TO q66_r_giaovu;
GRANT SELECT ON dbo.v_LopHocPhanChiTiet TO q66_r_giaovu;
GRANT SELECT ON dbo.ChuyenNganh TO q66_r_giaovu;
GRANT SELECT ON dbo.LopHanhChinh TO q66_r_giaovu;
GRANT SELECT ON dbo.MonHoc TO q66_r_giaovu;
GRANT EXECUTE ON dbo.sp_LuuSinhVien TO q66_r_giaovu;
GRANT EXECUTE ON dbo.sp_LuuGiangVien TO q66_r_giaovu;
GRANT EXECUTE ON dbo.sp_LuuMonHoc TO q66_r_giaovu;
GRANT EXECUTE ON dbo.sp_LuuLopHocPhan TO q66_r_giaovu;
CREATE ROLE q66_r_gv AUTHORIZATION dbo;
GRANT SELECT ON dbo.v_Toi TO q66_r_gv;
GRANT SELECT ON dbo.v_LopHocPhan TO q66_r_gv;
GRANT SELECT ON dbo.v_BangDiem TO q66_r_gv;
GRANT EXECUTE ON dbo.sp_CapNhatDiem TO q66_r_gv;
GRANT EXECUTE ON dbo.sp_ThongKe TO q66_r_gv;
CREATE ROLE q66_r_sv AUTHORIZATION dbo;
GRANT SELECT ON dbo.v_Toi TO q66_r_sv;
GRANT SELECT ON dbo.v_LopHocPhan TO q66_r_sv;
GRANT SELECT ON dbo.v_DiemCaNhan TO q66_r_sv;';
 EXEC sys.sp_executesql N'GRANT SELECT ON dbo.v_HoSoCaNhan TO q66_r_sv,q66_r_gv;
GRANT EXECUTE ON dbo.sp_ChuyenLop TO q66_r_giaovu;
GRANT EXECUTE ON dbo.sp_LienHe66 TO q66_r_gv,q66_r_sv;';
 -- 06_users
 EXEC sys.sp_executesql N'CREATE USER q66_admin WITHOUT LOGIN;
ALTER ROLE q66_r_admin ADD MEMBER q66_admin;
CREATE USER q66_giaovu WITHOUT LOGIN;
ALTER ROLE q66_r_giaovu ADD MEMBER q66_giaovu;
CREATE USER q66_gv01 WITHOUT LOGIN;
ALTER ROLE q66_r_gv ADD MEMBER q66_gv01;
CREATE USER q66_gv02 WITHOUT LOGIN;
ALTER ROLE q66_r_gv ADD MEMBER q66_gv02;
CREATE USER q66_sv01 WITHOUT LOGIN;
ALTER ROLE q66_r_sv ADD MEMBER q66_sv01;
CREATE USER q66_sv02 WITHOUT LOGIN;
ALTER ROLE q66_r_sv ADD MEMBER q66_sv02;
CREATE USER q66_sv03 WITHOUT LOGIN;
ALTER ROLE q66_r_sv ADD MEMBER q66_sv03;';
 COMMIT;
 PRINT N'Đã cài đặt. Chạy kiểm tra cấu trúc và nghiệp vụ.';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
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
-- B1. Chạy trên dữ liệu vừa cài, bằng dbo. Mỗi ca độc lập với giao dịch của ứng dụng.
IF @@TRANCOUNT<>0 THROW 51000,N'Hãy mở cửa sổ mới.',1;
DECLARE @kq TABLE (Ma VARCHAR(5), TinhHuong NVARCHAR(120), KetQua VARCHAR(8), ChiTiet NVARCHAR(350));
DECLARE @err INT,@msg NVARCHAR(350),@ok BIT;

-- T01. Tính điểm và xét đạt
SELECT @err=0,@msg=N'OK',@ok=0;
BEGIN TRY
 BEGIN TRANSACTION;
 SELECT dbo.fn_DiemTongKet(8,7.5) AS DiemTK;
 IF dbo.fn_DiemTongKet(8,7.5)=7.7 AND dbo.fn_KetQua(5)=N'Đạt' AND dbo.fn_KetQua(4.9)=N'Chưa đạt' AND dbo.fn_KetQua(dbo.fn_DiemTongKet(NULL,7))=N'Chưa đủ điểm' SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
INSERT @kq SELECT 'T01',N'Tính điểm và xét đạt',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T02. Thêm, sửa và xóa SinhVien
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_giaovu';
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.sp_LuuSinhVien 'THEM','SV99',@HoTen=N'Sinh viên thử',@Email='sv99@example.org',@MaLopHC='66HTTT1';
 EXEC dbo.sp_LuuSinhVien 'SUA','SV99',@HoTen=N'Sinh viên thử',@Email='sv99@example.org',@MaLopHC='66HTTT1';
 EXEC dbo.sp_LuuSinhVien 'XOA','SV99';
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T02',N'Thêm, sửa và xóa SinhVien',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.SinhVien WHERE MaSV='SV99')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T03. Thêm, sửa và xóa GiangVien
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_giaovu';
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.sp_LuuGiangVien 'THEM','GV99',@HoTen=N'Giảng viên thử',@Email='gv99@example.org';
 EXEC dbo.sp_LuuGiangVien 'SUA','GV99',@HoTen=N'Giảng viên thử',@Email='gv99@example.org';
 EXEC dbo.sp_LuuGiangVien 'XOA','GV99';
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T03',N'Thêm, sửa và xóa GiangVien',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.GiangVien WHERE MaGV='GV99')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T04. Thêm, sửa và xóa MonHoc
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_giaovu';
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.sp_LuuMonHoc 'THEM','MH99',@TenMon=N'Môn thử',@SoTinChi=2;
 EXEC dbo.sp_LuuMonHoc 'SUA','MH99',@TenMon=N'Môn thử',@SoTinChi=2;
 EXEC dbo.sp_LuuMonHoc 'XOA','MH99';
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T04',N'Thêm, sửa và xóa MonHoc',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.MonHoc WHERE MaMon='MH99')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T05. Thêm, sửa và xóa LopHocPhan
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_giaovu';
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.sp_LuuLopHocPhan 'THEM','HP99',@MaMon='CSDL',@MaGV='GV01',@HocKy=1,@NamHoc=2026,@SiSoToiDa=35;
 EXEC dbo.sp_LuuLopHocPhan 'SUA','HP99',@MaMon='CSDL',@MaGV='GV01',@HocKy=1,@NamHoc=2026,@SiSoToiDa=35;
 EXEC dbo.sp_LuuLopHocPhan 'XOA','HP99';
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T05',N'Thêm, sửa và xóa LopHocPhan',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.LopHocPhan WHERE MaLHP='HP99')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T06. Giảng viên sửa điểm lớp của mình
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_gv01';
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.sp_CapNhatDiem 'SV01','HP01',9,8;
 IF EXISTS(SELECT 1 FROM dbo.v_BangDiem WHERE MaSV='SV01' AND MaLHP='HP01' AND DiemQT=9) SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T06',N'Giảng viên sửa điểm lớp của mình',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T07. Từ chối sửa điểm lớp khác
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_gv01';
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.sp_CapNhatDiem 'SV03','HP02',8,7;
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T07',N'Từ chối sửa điểm lớp khác',CASE WHEN @err=50101 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T08. Chặn điểm 11
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_gv01';
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.sp_CapNhatDiem 'SV01','HP01',11,7;
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T08',N'Chặn điểm 11',CASE WHEN @err=50003 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T09. Sinh viên chỉ xem điểm của mình
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_sv01';
BEGIN TRY
 BEGIN TRANSACTION;
 SELECT * FROM dbo.v_DiemCaNhan;
 IF (SELECT COUNT(*) FROM dbo.v_DiemCaNhan)=2 AND NOT EXISTS(SELECT 1 FROM dbo.v_DiemCaNhan WHERE MaSV<>'SV01') SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T09',N'Sinh viên chỉ xem điểm của mình',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T10. Sinh viên không được sửa bảng gốc
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_sv01';
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC(N'UPDATE dbo.KetQuaHocTap SET DiemQT=10 WHERE MaSV=''SV01''');
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T10',N'Sinh viên không được sửa bảng gốc',CASE WHEN @err=229 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T11. Từ chối xếp trùng
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_giaovu';
BEGIN TRY
 EXEC dbo.sp_XepSinhVien 'SV01','HP01';
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T11',N'Từ chối xếp trùng',CASE WHEN @err=50010 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T12. Từ chối xếp lớp đầy
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_giaovu';
BEGIN TRY
 EXEC dbo.sp_XepSinhVien 'SV01','HP02';
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T12',N'Từ chối xếp lớp đầy',CASE WHEN @err=50011 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T13. Không giảm sức chứa dưới sĩ số
SELECT @err=0,@msg=N'OK',@ok=0;
BEGIN TRY
 BEGIN TRANSACTION;
 UPDATE dbo.LopHocPhan SET SiSoToiDa=1 WHERE MaLHP='HP01';
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
INSERT @kq SELECT 'T13',N'Không giảm sức chứa dưới sĩ số',CASE WHEN @err=50007 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T14. Không thêm trực tiếp khi lớp đầy
SELECT @err=0,@msg=N'OK',@ok=0;
BEGIN TRY
 BEGIN TRANSACTION;
 INSERT dbo.KetQuaHocTap(MaSV,MaLHP) VALUES('SV01','HP02');
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
INSERT @kq SELECT 'T14',N'Không thêm trực tiếp khi lớp đầy',CASE WHEN @err=50006 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T15. Chuyển vào lớp đầy phải khôi phục lớp cũ
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_giaovu';
BEGIN TRY
 EXEC dbo.sp_ChuyenLop 'SV02','HP01','HP02';
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T15',N'Chuyển vào lớp đầy phải khôi phục lớp cũ',CASE WHEN @err=50006 AND (@ok=1 OR @err<>0) AND (EXISTS(SELECT 1 FROM dbo.KetQuaHocTap WHERE MaSV='SV02' AND MaLHP='HP01')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T16. Khóa tài khoản thử trong giao dịch
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_admin';
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.sp_User66 'q66_sv01',0;
 IF EXISTS(SELECT 1 FROM dbo.v_TaiKhoanChiTiet WHERE TenDangNhap='q66_sv01' AND HoatDong=0) SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T16',N'Khóa tài khoản thử trong giao dịch',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T17. Chặn liên kết tài khoản sai vai trò
SELECT @err=0,@msg=N'OK',@ok=0;
BEGIN TRY
 BEGIN TRANSACTION;
 INSERT dbo.TaiKhoan(TenDangNhap,MatKhauHash,VaiTro) VALUES('x','DEMO_ONLY','SV');
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
INSERT @kq SELECT 'T17',N'Chặn liên kết tài khoản sai vai trò',CASE WHEN @err=547 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T18. Ràng buộc điểm âm
SELECT @err=0,@msg=N'OK',@ok=0;
BEGIN TRY
 BEGIN TRANSACTION;
 UPDATE dbo.KetQuaHocTap SET DiemQT=-1 WHERE MaSV='SV01';
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
INSERT @kq SELECT 'T18',N'Ràng buộc điểm âm',CASE WHEN @err=547 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T19. Khóa ngoại ngăn xóa sinh viên đang học
SELECT @err=0,@msg=N'OK',@ok=0;
BEGIN TRY
 BEGIN TRANSACTION;
 DELETE dbo.SinhVien WHERE MaSV='SV01';
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
INSERT @kq SELECT 'T19',N'Khóa ngoại ngăn xóa sinh viên đang học',CASE WHEN @err=547 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T20. Xếp lớp hợp lệ trong giao dịch thử
SELECT @err=0,@msg=N'OK',@ok=0;
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.sp_XepSinhVien 'SV01','HP03';
 IF EXISTS (SELECT 1 FROM dbo.KetQuaHocTap WHERE MaSV='SV01' AND MaLHP='HP03' AND DiemQT IS NULL) SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
INSERT @kq SELECT 'T20',N'Xếp lớp hợp lệ trong giao dịch thử',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.KetQuaHocTap WHERE MaSV='SV01' AND MaLHP='HP03')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T21. Cập nhật liên hệ cá nhân
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_sv01';
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.sp_LienHe66 'sv01_new@example.org','0900000000';
 IF (SELECT Email FROM dbo.v_HoSoCaNhan)='sv01_new@example.org' SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T21',N'Cập nhật liên hệ cá nhân',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T22. Khóa ghép chặn trùng đăng ký
SELECT @err=0,@msg=N'OK',@ok=0;
BEGIN TRY
 BEGIN TRANSACTION;
 INSERT dbo.KetQuaHocTap(MaSV,MaLHP) VALUES('SV01','HP01');
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
INSERT @kq SELECT 'T22',N'Khóa ghép chặn trùng đăng ký',CASE WHEN @err=2627 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T23. Chặn ghi nhiều dòng vượt sức chứa
SELECT @err=0,@msg=N'OK',@ok=0;
BEGIN TRY
 BEGIN TRANSACTION;
 UPDATE dbo.LopHocPhan SET SiSoToiDa=1 WHERE MaLHP='HP03'; INSERT dbo.KetQuaHocTap(MaSV,MaLHP) VALUES('SV01','HP03'),('SV02','HP03');
 IF 1=1 SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
INSERT @kq SELECT 'T23',N'Chặn ghi nhiều dòng vượt sức chứa',CASE WHEN @err=50006 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

-- T24. Giảng viên chỉ xem các lớp được giao
SELECT @err=0,@msg=N'OK',@ok=0;
EXECUTE AS USER='q66_gv02';
BEGIN TRY
 BEGIN TRANSACTION;
 SELECT * FROM dbo.v_LopHocPhan;
 IF (SELECT COUNT(*) FROM dbo.v_LopHocPhan)=2 AND NOT EXISTS(SELECT 1 FROM dbo.v_LopHocPhan WHERE MaGV<>'GV02') SET @ok=1;
END TRY
BEGIN CATCH
 SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
END CATCH;
IF XACT_STATE()<>0 ROLLBACK;
REVERT;
INSERT @kq SELECT 'T24',N'Giảng viên chỉ xem các lớp được giao',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);

SELECT * FROM @kq ORDER BY Ma;
SELECT COUNT(*) AS TongSo,SUM(CASE WHEN KetQua='PASS' THEN 1 ELSE 0 END) AS Dat FROM @kq;
IF EXISTS(SELECT 1 FROM @kq WHERE KetQua='FAIL') THROW 51001,N'Có kiểm thử không đạt. Xem bảng chi tiết.',1;
GO
-- B2. Báo cáo sĩ số và kết quả
EXEC dbo.sp_ThongKe;
GO
