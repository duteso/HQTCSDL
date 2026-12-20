-- Các truy vấn chỉ đọc, dùng sau khi cài với tài khoản quản trị MariaDB.
USE qldiem66_demo;
SELECT TABLE_TYPE, COUNT(*) AS SoLuong FROM information_schema.TABLES
 WHERE TABLE_SCHEMA=DATABASE() GROUP BY TABLE_TYPE;
SELECT ROUTINE_TYPE, COUNT(*) AS SoLuong FROM information_schema.ROUTINES
 WHERE ROUTINE_SCHEMA=DATABASE() GROUP BY ROUTINE_TYPE;
SELECT COUNT(*) AS SoTrigger FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE();
SELECT fn_DiemTongKet(8,7) AS MongDoi74,fn_DiemTongKet(6,3) AS MongDoi42,fn_DiemTongKet(6,NULL) AS ChuaCham;
SELECT MaLHP,TrangThai,fn_ChoTrong(MaLHP) AS ChoTrong FROM LopHocPhan;
SHOW GRANTS FOR q66_r_sv;
SHOW GRANTS FOR q66_r_gv;
-- Đăng nhập riêng bằng q66_sv01 để thử hai câu sau, câu thứ hai phải bị chặn.
-- SELECT * FROM qldiem66_demo.v_DiemCaNhan;
-- SELECT * FROM qldiem66_demo.KetQuaHocTap;
