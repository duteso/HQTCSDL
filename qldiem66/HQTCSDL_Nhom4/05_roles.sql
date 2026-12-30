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
CREATE ROLE q66_r_admin AUTHORIZATION dbo;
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
GRANT SELECT ON dbo.v_DiemCaNhan TO q66_r_sv;
GRANT EXECUTE ON dbo.fn_DiemTongKet TO q66_r_sv;
GRANT EXECUTE ON dbo.fn_KetQua TO q66_r_sv;
GO

GRANT SELECT ON dbo.v_HoSoCaNhan TO q66_r_sv,q66_r_gv;
GRANT EXECUTE ON dbo.sp_ChuyenLop TO q66_r_giaovu;
GRANT EXECUTE ON dbo.sp_LienHe66 TO q66_r_gv,q66_r_sv;
GO
