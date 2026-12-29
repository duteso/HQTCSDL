HỌC VỤ 66  |  NHÓM 4 – 66HTTT1
SQL Server 2017 trở lên • SQL Server Management Studio • Windows Authentication

1. Giải nén. Kết nối đúng máy chủ thử, ví dụ .\SQLEXPRESS. Dùng tài khoản có quyền tạo cơ sở dữ liệu mới.
2. Mở tệp 00_CaiDat.sql trong cửa sổ SSMS mới, nhấn F5. Không cần bật SQLCMD Mode.
3. Nếu đã có HocVu66_Nhom4, mã chủ động dừng, không xóa CSDL. Đóng cửa sổ đó để kết thúc NOEXEC. Không chạy lại mã cài trên CSDL đang sử dụng.
4. Sau khi cài, kiểm tra Messages và Results. Chỉ kết luận đạt khi bảng T01–T24 không có FAIL và TongSo = Dat = 24. Cột ChiTiet ghi mã lỗi mong đợi cho ca âm. Chưa có kết quả thực thi được xác nhận trong gói này.
5. 07_verify.sql và 08_quanly.sql có thể chạy lại trên bản mẫu nguyên trạng. 08 dùng tài khoản dbo và EXECUTE AS USER. Không chạy trong giao tác mở hoặc trên dữ liệu thật. Nếu có lỗi bất ngờ, đóng cửa sổ thử và ghi lại Messages.
6. 01–08 là phương án cài từng phần thay cho 00, theo số thứ tự. Dừng ngay khi có lỗi. Không chạy cả hai cách.
7. TV1–TV5 là phần thực hành độc lập sau khi cài. Mỗi người mở tệp tương ứng trong cửa sổ mới bằng dbo. Từng tệp in cấu trúc, dữ liệu, nội dung module và ví dụ thử có hoàn tác.
8. Trong Word, tìm CẦN CHỤP ẢNH, làm theo từng khung rồi cập nhật mục lục bằng Ctrl+A, F9. Ảnh giao diện cũ chỉ minh họa thiết kế. Không dùng tài khoản WITHOUT LOGIN hoặc DEMO_ONLY để đăng nhập web.

LỰA CHỌN THIẾT KẾ
Dùng bảng thuộc tính tại 1.2.1.4 và chữ ký T-SQL chương 3 của Google Docs làm chuẩn. ZIP đầu vào chỉ gồm SQL. Đây là bản cài mới, không chuyển dữ liệu cũ tự động.
• 5 bảng thành 8. Bổ sung ChuyenNganh, LopHanhChinh, MonHoc. Dùng MaLopHC thay chuỗi lớp tự do, NamHoc thay NamBatDau. Không lưu lặp TenMon ở LopHocPhan.
• Theo 4 vai trò, bỏ nhánh TK và trạng thái phê duyệt lớp không có trong bảng thiết kế. HoatDong dùng BIT. Mã dùng VARCHAR, văn bản tiếng Việt dùng NVARCHAR.
• Giữ các mã GV, SV, HP trong nguồn. Bổ sung thông tin danh mục và tín chỉ minh họa, dùng cặp 8 và 7,5 cho SV01 tại HP01 để kiểm thử công thức. MatKhauHash chỉ có giá trị đánh dấu DEMO_ONLY.
• sp_LuuSV/GV → sp_LuuSinhVien/sp_LuuGiangVien. sp_Lop66 → sp_LuuLopHocPhan. sp_Xep66 → sp_XepSinhVien và sp_ChuyenLop. sp_NhapDiem → sp_CapNhatDiem. sp_User66 chỉ khóa, mở. sp_TaoTaiKhoan chỉ dành cho dbo. 08_quanly.sql chuyển sang kiểm thử, mã nghiệp vụ được gom trong 02 và 03.
• Các chức năng web phải được chuyển sang trình điều khiển SQL Server và ánh xạ lại tên đối tượng, tham số, quyền theo phiên. Không có mã PHP trong ZIP nguồn.
• Phân công tham khảo theo nhóm: TV1 Sơn, TV2 Dũng, TV3 Thư, TV4 Vũ, TV5 An.
