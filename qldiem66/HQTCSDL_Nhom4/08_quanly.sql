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
