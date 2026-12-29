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
CREATE OR ALTER FUNCTION dbo.fn_DiemTongKet
    (@DiemQT DECIMAL(4,2), @DiemThi DECIMAL(4,2))
RETURNS DECIMAL(4,1)
AS
BEGIN
    IF @DiemQT IS NULL OR @DiemThi IS NULL RETURN NULL;
    RETURN CAST(ROUND(@DiemQT * 0.4 + @DiemThi * 0.6, 1)
                AS DECIMAL(4,1));
END
GO
CREATE OR ALTER FUNCTION dbo.fn_KetQua
    (@DiemTongKet DECIMAL(4,1))
RETURNS NVARCHAR(15)
AS
BEGIN
    RETURN CASE
        WHEN @DiemTongKet IS NULL THEN N'Chưa đủ điểm'
        WHEN @DiemTongKet >= 5.0 THEN N'Đạt'
        ELSE N'Chưa đạt'
    END;
END
GO
CREATE OR ALTER VIEW dbo.v_SinhVienChiTiet
AS
SELECT s.MaSV, s.HoTen, s.NgaySinh, s.GioiTinh,
       s.Email, s.DienThoai, s.DiaChi,
       l.MaLopHC, l.TenLopHC, c.MaCN, c.TenCN
FROM dbo.SinhVien AS s
JOIN dbo.LopHanhChinh AS l ON l.MaLopHC = s.MaLopHC
JOIN dbo.ChuyenNganh AS c ON c.MaCN = l.MaCN;
GO
CREATE OR ALTER VIEW dbo.v_LopHocPhanChiTiet
AS
SELECT l.MaLHP, l.MaMon, m.TenMon, m.SoTinChi,
       l.MaGV, g.HoTen AS TenGiangVien,
       l.HocKy, l.NamHoc, l.SiSoToiDa
FROM dbo.LopHocPhan AS l
JOIN dbo.MonHoc AS m ON m.MaMon = l.MaMon
JOIN dbo.GiangVien AS g ON g.MaGV = l.MaGV;
GO
CREATE OR ALTER VIEW dbo.v_KetQuaHocTap
AS
SELECT k.MaSV, s.HoTen, k.MaLHP,
       l.MaMon, m.TenMon, l.MaGV, l.HocKy, l.NamHoc,
       k.DiemQT, k.DiemThi
FROM dbo.KetQuaHocTap AS k
JOIN dbo.SinhVien AS s ON s.MaSV = k.MaSV
JOIN dbo.LopHocPhan AS l ON l.MaLHP = k.MaLHP
JOIN dbo.MonHoc AS m ON m.MaMon = l.MaMon;
GO
CREATE OR ALTER TRIGGER dbo.tr_KetQuaHocTap_KiemTra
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
        THROW 50005, N'Điểm phải nằm trong khoảng 0 đến 10.', 1;
 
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
        THROW 50006, N'Lớp đã vượt sĩ số tối đa.', 1;
END
GO
CREATE OR ALTER TRIGGER dbo.tr_LopHocPhan_KiemTraSiSo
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
        THROW 50007, N'Sĩ số tối đa không hợp lệ.', 1;
END
GO

CREATE OR ALTER FUNCTION dbo.fn_ChoTrong(@MaLHP VARCHAR(15))
RETURNS INT AS
BEGIN
    RETURN (SELECT l.SiSoToiDa-COUNT(k.MaSV)
        FROM dbo.LopHocPhan l LEFT JOIN dbo.KetQuaHocTap k ON l.MaLHP=k.MaLHP
        WHERE l.MaLHP=@MaLHP GROUP BY l.SiSoToiDa);
END
GO
CREATE OR ALTER VIEW dbo.v_TaiKhoanChiTiet AS
SELECT t.TenDangNhap,t.VaiTro,t.MaGV,t.MaSV,t.HoatDong,COALESCE(s.HoTen,g.HoTen) AS HoTen
FROM dbo.TaiKhoan t LEFT JOIN dbo.SinhVien s ON s.MaSV=t.MaSV
LEFT JOIN dbo.GiangVien g ON g.MaGV=t.MaGV;
GO
CREATE OR ALTER VIEW dbo.v_GiangVienChiTiet AS
SELECT g.*, (SELECT COUNT(*) FROM dbo.LopHocPhan l WHERE l.MaGV=g.MaGV) AS SoLop
FROM dbo.GiangVien g;
GO
CREATE OR ALTER VIEW dbo.v_Toi AS
SELECT * FROM dbo.v_TaiKhoanChiTiet WHERE TenDangNhap=USER_NAME() AND HoatDong=1;
GO
CREATE OR ALTER VIEW dbo.v_DiemCaNhan AS
SELECT k.*,dbo.fn_DiemTongKet(k.DiemQT,k.DiemThi) AS DiemTK,
 dbo.fn_KetQua(dbo.fn_DiemTongKet(k.DiemQT,k.DiemThi)) AS KetQua
FROM dbo.v_KetQuaHocTap k JOIN dbo.v_Toi t ON t.MaSV=k.MaSV AND t.VaiTro='SV';
GO
CREATE OR ALTER VIEW dbo.v_BangDiem AS
SELECT k.* FROM dbo.v_KetQuaHocTap k JOIN dbo.v_Toi t ON k.MaGV=t.MaGV AND t.VaiTro='GV';
GO
CREATE OR ALTER VIEW dbo.v_LopHocPhan AS
SELECT l.* FROM dbo.v_LopHocPhanChiTiet l CROSS JOIN dbo.v_Toi t
WHERE t.VaiTro='GIAOVU' OR t.MaGV=l.MaGV OR EXISTS
(SELECT 1 FROM dbo.KetQuaHocTap k WHERE k.MaLHP=l.MaLHP AND k.MaSV=t.MaSV);
GO

CREATE OR ALTER VIEW dbo.v_HoSoCaNhan AS
SELECT t.TenDangNhap,t.VaiTro,t.HoTen,t.MaSV,t.MaGV,
 COALESCE(g.Email,s.Email) AS Email, COALESCE(g.DienThoai,s.DienThoai) AS DienThoai,
 g.BoMon,s.MaLopHC,s.NgaySinh,s.GioiTinh,s.DiaChi
FROM dbo.v_Toi t LEFT JOIN dbo.GiangVien g ON g.MaGV=t.MaGV
LEFT JOIN dbo.SinhVien s ON s.MaSV=t.MaSV;
GO
