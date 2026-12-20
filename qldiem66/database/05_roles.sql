USE qldiem66_demo;
-- Không cấp SELECT, INSERT, UPDATE, DELETE trên bảng gốc cho các vai trò này.
CREATE ROLE q66_r_admin;
GRANT SELECT ON qldiem66_demo.v_Toi TO q66_r_admin;
GRANT SELECT ON qldiem66_demo.v_TaiKhoan TO q66_r_admin;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_TaiKhoan TO q66_r_admin;

CREATE ROLE q66_r_giaovu;
GRANT SELECT ON qldiem66_demo.v_Toi TO q66_r_giaovu;
GRANT SELECT ON qldiem66_demo.v_LopHocPhan TO q66_r_giaovu;
GRANT SELECT ON qldiem66_demo.v_BangDiem TO q66_r_giaovu;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_HoSo TO q66_r_giaovu;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_LuuSV TO q66_r_giaovu;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_LuuGV TO q66_r_giaovu;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Lop TO q66_r_giaovu;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Xep TO q66_r_giaovu;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_ChuyenLop TO q66_r_giaovu;

CREATE ROLE q66_r_gv;
GRANT SELECT ON qldiem66_demo.v_Toi TO q66_r_gv;
GRANT SELECT ON qldiem66_demo.v_LopHocPhan TO q66_r_gv;
GRANT SELECT ON qldiem66_demo.v_BangDiem TO q66_r_gv;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_NhapDiem TO q66_r_gv;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Duyet TO q66_r_gv;

CREATE ROLE q66_r_tk;
GRANT SELECT ON qldiem66_demo.v_Toi TO q66_r_tk;
GRANT SELECT ON qldiem66_demo.v_LopHocPhan TO q66_r_tk;
GRANT SELECT ON qldiem66_demo.v_BangDiem TO q66_r_tk;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Duyet TO q66_r_tk;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_ThongKe TO q66_r_tk;

CREATE ROLE q66_r_sv;
GRANT SELECT ON qldiem66_demo.v_Toi TO q66_r_sv;
GRANT SELECT ON qldiem66_demo.v_DiemCaNhan TO q66_r_sv;
