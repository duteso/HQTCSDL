# Học vụ 66 · Nhóm 4

Web PHP chạy cục bộ trên Windows. CSDL HocVu66_Nhom4 gồm 8 bảng theo gói HQTCSDL_Nhom4.zip. Bản này không nhập dữ liệu từ MariaDB.

## Chạy web

1. Kiểm tra đăng nhập Windows trong SSMS vào `.\SQLEXPRESS`. Nếu dùng máy chủ khác, đặt biến môi trường HOCVU_SERVER trước khi chạy. Cần tài khoản có quyền tạo CSDL cho lần cài mới, quyền đọc và cấp mật khẩu trên TaiKhoan và quyền EXECUTE AS các user q66_ trong CSDL. Dùng máy thực hành riêng.
2. Chạy **ChayWeb.cmd** ở thư mục gốc. Cần PHP 8.1+ có mbstring, proc_open, .NET Framework 4.x 64 bit và SQL Server 2017 trở lên. Tệp lệnh ưu tiên PHP trong C:\xampp\php và tự biên dịch SqlBridge.cs. Không cần bật MySQL hoặc Apache.
3. Nếu CSDL chưa có, chương trình chạy database/00_CaiDat.sql và kiểm tra tổng 24 ca. Nếu đã có, chương trình giữ nguyên tám bảng và áp dụng phần mở rộng 09_web.sql. Không chạy thêm 01–08 khi đã cài bằng 00. Nếu lần cài trước bị gián đoạn, kiểm tra cấu trúc và lỗi trong SSMS trước khi dùng.
4. Ghi lại mật khẩu in ra trong cửa sổ lệnh. Chỉ 7 tài khoản mẫu còn giá trị DEMO_ONLY được cấp mật khẩu ngẫu nhiên riêng. Lần sau chương trình giữ nguyên mật khẩu đã cấp.
5. Mở http://127.0.0.1:8066/ và giữ cửa sổ lệnh đang chạy. Nhập admin, giaovu, gv01, gv02, sv01, sv02 hoặc sv03. Có thể dùng cả tiền tố q66_. Nhấn Ctrl+C để dừng.

Nếu báo Cannot generate SSPI context, kiểm tra kết nối Windows Authentication trên cùng máy chủ bằng SSMS trong phiên Windows của bạn. Web chưa khởi động nếu bước kiểm tra kết nối thất bại.

## Nghiệp vụ

| Vai trò | Chức năng |
|---|---|
| Quản trị viên | Duyệt đăng ký, thêm, sửa mật khẩu, xóa, khóa và mở tài khoản. Quản lý hồ sơ SV, GV, môn học và lớp học phần. Xem lớp hành chính và chuyên ngành. |
| Giáo vụ | Quản lý các danh mục như quản trị viên. Xếp, rút, chuyển lớp và thống kê. Không quản lý tài khoản. |
| Giảng viên | Lớp phụ trách, điểm, thống kê và liên hệ cá nhân. |
| Sinh viên | Lớp của mình, kết quả học tập và liên hệ cá nhân. |

PHP xác thực bằng password_verify. Cầu nối .NET dùng System.Data.SqlClient, chạy EXECUTE AS USER theo phiên rồi đóng kết nối riêng. Các user WITHOUT LOGIN không đăng nhập trực tiếp vào SQL Server. Quyền lấy theo 05_roles.sql. Giáo vụ không có quyền xem toàn bộ bảng điểm nên chọn mã sinh viên và lớp khi chuyển hoặc rút. CSDL kiểm tra đăng ký và điều kiện chuyển lớp.

## Cấp tài khoản từ thư mục qldiem66

Chỉ chủ CSDL chạy công cụ dòng lệnh sau khi biên dịch. Ví dụ với hồ sơ SV04 đã tạo và chưa gắn tài khoản.

```powershell
php tools/account.php create q66_sv04 SV SV04
php tools/account.php reset q66_sv04
```

Lệnh đầu tạo tài khoản qua sp_TaoTaiKhoan. Lệnh thứ hai chỉ dùng khi cần đặt lại mật khẩu. Không đưa mật khẩu vào Git.

## Kiểm tra

Chạy `php tools/test.php` trong qldiem66 để kiểm tra mô phỏng giao diện, điều hướng, ánh xạ thủ tục và giới hạn quyền. Bộ này không kết nối SQL Server. Kiểm thử SQL thực nằm trong 00_CaiDat.sql, chỉ chạy khi tạo mới. Với dữ liệu mẫu, sv01 xem HP01 có điểm 8 và 7,5, tổng kết 7,7. gv02 không được thấy HP01.
## Đăng ký và duyệt trên web

Bước cài tự chạy thêm database/09_web.sql sau khi xác nhận CSDL tồn tại. Tệp bổ sung người dùng hv_web và thủ tục phục vụ giao diện, không thêm bảng. Chạy lại ChayWeb.cmd sau khi cấp người dùng bằng công cụ CLI để cập nhật quyền ánh xạ phiên. Tài khoản Windows chạy khâu cài đặt cần quyền tạo người dùng và thủ tục trong CSDL. Các kết nối web chuyển sang hv_web trước khi truy vấn, sau đó đổi sang tài khoản đã xác thực. Chỉ dùng trên máy thực hành cục bộ.

1. Giáo vụ tạo hồ sơ sinh viên chưa có tài khoản. Sinh viên mở Đăng ký, nhập đúng mã, họ tên, email và đặt mật khẩu.
2. Yêu cầu chờ nằm tại app/private/requests, ngoài public, được bỏ qua khi commit. Mật khẩu chỉ lưu dạng băm. Khi chạy Apache phải giữ quy tắc chặn app/.htaccess.
3. Admin xác minh người gửi rồi duyệt hoặc từ chối. Thao tác duyệt kiểm tra lại hồ sơ trong giao dịch SQL. Nếu sai hồ sơ, yêu cầu vẫn còn để xử lý. Chưa có gửi email tự động.
4. Admin có thể tạo tài khoản SV, GV và giáo vụ, đổi mật khẩu, khóa, mở khóa hoặc xóa tài khoản thường. Xóa tài khoản giữ hồ sơ và điểm. Tài khoản quản trị mới do chủ CSDL cấp. Thủ tục nội bộ chạy với quyền chủ để gọi sp_TaoTaiKhoan, không cấp quyền trực tiếp lên thủ tục gốc cho Admin.
5. Theo ma trận chương 2 và 05_roles.sql, cả Admin và giáo vụ quản lý môn học và lớp học phần. Hình 1.5–1.6 chỉ vẽ giáo vụ. Nếu cần thay đổi chính sách, cập nhật cả sơ đồ, ma trận và quyền SQL.
