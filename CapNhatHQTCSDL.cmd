@echo off
setlocal
chcp 65001 >nul
cd /d "C:\xampp\htdocs\HQTCSDL" || goto fail
where git >nul 2>&1 || goto fail
git rev-parse HEAD | findstr /x "f66029fc48f116b3901012b48550e1eaa0d86c9d" >nul || goto fail
git apply --reverse --check --whitespace=nowarn "%~f0" >nul 2>&1 && goto launch
git diff --quiet HEAD -- || goto fail
git apply --check --whitespace=nowarn "%~f0" || goto fail
set "backup=%USERPROFILE%\HQTCSDL-backup-%RANDOM%-%RANDOM%.zip"
if exist "%backup%" goto fail
git archive --format=zip -o "%backup%" HEAD || goto fail
echo Ban sao ma nguon: %backup%
git apply --whitespace=nowarn "%~f0" || goto fail
:launch
echo Da cap nhat ma nguon. Dang kiem tra SQL Server...
call ChayWeb.cmd
exit /b
:fail
echo Khong the cap nhat. Kiem tra Git, quyen ghi va thay doi cuc bo.
pause
exit /b 1
diff --git a/ChayWeb.cmd b/ChayWeb.cmd
new file mode 100644
index 0000000..f599a52
--- /dev/null
+++ b/ChayWeb.cmd
@@ -0,0 +1,14 @@
+@echo off
+chcp 65001 >nul
+setlocal
+cd /d "%~dp0qldiem66"
+set "PHP=C:\xampp\php\php.exe"
+if not exist "%PHP%" set "PHP=php"
+"%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /nowarn:0649 /codepage:65001 /r:System.Web.Extensions.dll /out:tools\SqlBridge.exe tools\SqlBridge.cs
+if errorlevel 1 goto end
+"%PHP%" tools\install.php
+if errorlevel 1 goto end
+echo http://127.0.0.1:8066/
+"%PHP%" -d display_errors=0 -S 127.0.0.1:8066 -t public
+:end
+pause
diff --git a/README.md b/README.md
index 307b78a..5ee6b9b 100644
--- a/README.md
+++ b/README.md
@@ -1,46 +1,48 @@
-# QUẢN LÝ SINH VIÊN
+# Học vụ 66 · Nhóm 4
 
-Ứng dụng PHP MVC thuần, dùng XAMPP trên Windows. Cần PHP 8.0 trở lên, pdo_mysql, openssl, mbstring và MariaDB 10.4 trở lên. Không cần Composer, Node, kết nối mạng hay mod_rewrite. Dùng cục bộ cho bài tập.
+Web PHP chạy cục bộ trên Windows. CSDL HocVu66_Nhom4 gồm 8 bảng theo gói HQTCSDL_Nhom4.zip. Bản này không nhập dữ liệu từ MariaDB.
 
-## Chạy với XAMPP trên Windows
+## Chạy web
 
-1. Clone repo vào C:\xampp\htdocs\HQTCSDL và bật Apache, MySQL.
-2. Mở http://localhost/HQTCSDL/ (đổi tên thư mục hoặc cổng Apache nếu cần).
-3. Đăng nhập bằng tài khoản trong C:\xampp\qldiem66-private\tai-khoan.json. Giữ kín tệp này.
+1. Kiểm tra đăng nhập Windows trong SSMS vào `.\SQLEXPRESS`. Nếu dùng máy chủ khác, đặt biến môi trường HOCVU_SERVER trước khi chạy. Cần tài khoản có quyền tạo CSDL cho lần cài mới, quyền đọc và cấp mật khẩu trên TaiKhoan và quyền EXECUTE AS các user q66_ trong CSDL. Dùng máy thực hành riêng.
+2. Chạy **ChayWeb.cmd** ở thư mục gốc. Cần PHP 8.1+ có mbstring, proc_open, .NET Framework 4.x 64 bit và SQL Server 2017 trở lên. Tệp lệnh ưu tiên PHP trong C:\xampp\php và tự biên dịch SqlBridge.cs. Không cần bật MySQL hoặc Apache.
+3. Nếu CSDL chưa có, chương trình chạy database/00_CaiDat.sql và kiểm tra tổng 24 ca. Nếu đã có, chương trình giữ nguyên tám bảng và áp dụng phần mở rộng 09_web.sql. Không chạy thêm 01–08 khi đã cài bằng 00. Nếu lần cài trước bị gián đoạn, kiểm tra cấu trúc và lỗi trong SSMS trước khi dùng.
+4. Ghi lại mật khẩu in ra trong cửa sổ lệnh. Chỉ 7 tài khoản mẫu còn giá trị DEMO_ONLY được cấp mật khẩu ngẫu nhiên riêng. Lần sau chương trình giữ nguyên mật khẩu đã cấp.
+5. Mở http://127.0.0.1:8066/ và giữ cửa sổ lệnh đang chạy. Nhập admin, giaovu, gv01, gv02, sv01, sv02 hoặc sv03. Có thể dùng cả tiền tố q66_. Nhấn Ctrl+C để dừng.
 
-Lần đầu trên máy mới, ứng dụng tự chạy bộ cài PHP CLI của XAMPP, gồm SQL 01–06 và 08. Cần bật proc_open và có quyền ghi thư mục dự án, thư mục riêng cạnh htdocs. Mặc định MariaDB dùng 127.0.0.1 cổng 3306, root mật khẩu trống. Nếu khác, đặt biến môi trường QL66_DB_PORT, QL66_DB_ADMIN, QL66_DB_PASSWORD cho Apache trước khi khởi động. Không commit mật khẩu.
+Nếu báo Cannot generate SSPI context, kiểm tra kết nối Windows Authentication trên cùng máy chủ bằng SSMS trong phiên Windows của bạn. Web chưa khởi động nếu bước kiểm tra kết nối thất bại.
 
-Nếu đã có CSDL, ứng dụng giữ nguyên dữ liệu và tài khoản. Giữ local.php và thư mục riêng khi chuyển máy. Bản clone thiếu local.php sẽ tạo khóa phiên mới. Nếu thiếu tệp tài khoản cũ, liên hệ người quản trị để khôi phục. Nếu cài dở, kiểm tra trạng thái trước khi tiếp tục thủ công bằng tools/install.php --resume trong qldiem66.
+## Nghiệp vụ
 
-## Di chuyển bản đã cài
+| Vai trò | Chức năng |
+|---|---|
+| Quản trị viên | Duyệt đăng ký, thêm, sửa mật khẩu, xóa, khóa và mở tài khoản. Quản lý hồ sơ SV, GV, môn học và lớp học phần. Xem lớp hành chính và chuyên ngành. |
+| Giáo vụ | Quản lý các danh mục như quản trị viên. Xếp, rút, chuyển lớp và thống kê. Không quản lý tài khoản. |
+| Giảng viên | Lớp phụ trách, điểm, thống kê và liên hệ cá nhân. |
+| Sinh viên | Lớp của mình, kết quả học tập và liên hệ cá nhân. |
 
-Giữ lại local.php của bản cũ khi thay mã nguồn; không đưa tệp này lên GitHub. Giữ nguyên thư mục qldiem66-private cạnh htdocs và CSDL hiện có. Không chạy lại trình cài chỉ vì đổi đường dẫn. Phiên đăng nhập cũ không dùng lại ở URL mới; tải lại trang và đăng nhập lại. Ví dụ URL mới: http://localhost/BTL/Nhom11/quanly/.
+PHP xác thực bằng password_verify. Cầu nối .NET dùng System.Data.SqlClient, chạy EXECUTE AS USER theo phiên rồi đóng kết nối riêng. Các user WITHOUT LOGIN không đăng nhập trực tiếp vào SQL Server. Quyền lấy theo 05_roles.sql. Giáo vụ không có quyền xem toàn bộ bảng điểm nên chọn mã sinh viên và lớp khi chuyển hoặc rút. CSDL kiểm tra đăng ký và điều kiện chuyển lớp.
 
-Nếu cần chạy lại trình cài với trạng thái cũ sau khi di chuyển, đặt `$env:QL66_PREVIOUS_ROOT` bằng đường dẫn tuyệt đối của dự án trước khi di chuyển (đúng như lúc cài). Trình cài xác thực khóa cấu hình trước khi cập nhật định danh. Nếu từng chạy bản lỗi ở thư mục lồng nhau, kiểm tra thư mục qldiem66-private bị tạo nhầm bên trong htdocs; sao lưu và chuyển dữ liệu cần thiết ra ngoài htdocs, không ghi đè dữ liệu hiện có.
+## Cấp tài khoản từ thư mục qldiem66
 
-Tên CSDL và thư mục dữ liệu riêng là định danh ứng dụng cố định, không phụ thuộc tên thư mục mã nguồn. Các bản sao dùng chung CSDL và dữ liệu đăng ký, nhưng có cookie phiên riêng.
+Chỉ chủ CSDL chạy công cụ dòng lệnh sau khi biên dịch. Ví dụ với hồ sơ SV04 đã tạo và chưa gắn tài khoản.
 
-## Trình diễn
+```powershell
+php tools/account.php create q66_sv04 SV SV04
+php tools/account.php reset q66_sv04
+```
 
-- admin xem các tài khoản, khóa sv03, thử đăng nhập bằng sv03 rồi mở lại. Tài khoản quản trị web không có quyền root.
-- giaovu thêm hoặc sửa hồ sơ, mở lớp, xếp và chuyển sinh viên. Thử chuyển SV01 từ HP01 sang HP02 đã đầy, rồi sang HP03 và chuyển lại trước khi chấm.
-- gv02 không được thấy HP01. Dùng gv01 nhập 8 và 7 cho SV01 ở HP01, bấm Lưu. Nhập 6 và để trống điểm thi cho SV02, bấm Lưu. Thử gửi, bổ sung 3 rồi Lưu và gửi lại.
-- tk có thể trả về để sửa. Sau khi gửi lại, thử xem bằng sv01 trước khi dùng tk công bố. Trưởng khoa xem tỷ lệ đạt 50%. Khi công bố thì không mở lại lớp, dùng lớp mới cho lượt trình diễn tiếp theo.
-- sv01 xem HP01 được 7,4. sv02 chỉ thấy 4,2 của mình. HP04 đã được công bố sẵn. Dùng cửa sổ riêng tư hoặc trình duyệt khác để giữ hai phiên.
-- Muốn tạo sinh viên đăng nhập được, trước hết thêm hồ sơ SV04 bằng giaovu. Người quản trị máy chạy & C:\xampp\php\php.exe tools\provision.php sv04 SV SV04. Cú pháp tương tự cho GV. Vai trò ADMIN, GIAOVU, TK chỉ cần tên và vai trò. Chức năng cấp quyền máy chủ chỉ có trên dòng lệnh.
+Lệnh đầu tạo tài khoản qua sp_TaoTaiKhoan. Lệnh thứ hai chỉ dùng khi cần đặt lại mật khẩu. Không đưa mật khẩu vào Git.
 
-## Tổ chức mã nguồn
+## Kiểm tra
 
-- public/index.php tiếp nhận yêu cầu, kiểm tra phiên và CSRF. app/Controllers xác thực đầu vào, kiểm tra vai trò, điều hướng.
-- app/Models/School.php dùng PDO với tham số. app/Views chứa giao diện. CSS và JavaScript nằm ở public.
-- database/01 tới 06 tạo đúng 5 bảng, 5 hàm, 5 khung nhìn, 5 trigger, 10 thủ tục, dữ liệu và 5 role MariaDB. Tệp 06 là mẫu, trình cài thay dấu hỏi bằng mật khẩu mới, không nhập trực tiếp. Tệp 07 dùng kiểm tra trong phpMyAdmin.
-- Tên tài khoản MariaDB là q66_ cộng tên đăng nhập web. Trong SQL dùng USER() để xác định kết nối. Các tài khoản chỉ có quyền đọc view và chạy thủ tục đã cấp. Khóa ứng dụng chặn đọc/ghi khi tài khoản mất hiệu lực, không xóa tài khoản khỏi máy chủ.
-- Điểm là số thập phân từ 0 đến 10. Tổng kết làm tròn một chữ số sau dấu phẩy, 40% quá trình và 60% thi. Một bản ghi chưa có điểm vẫn là một lần xếp lớp.
-- Không chạy mã này trên mạng công cộng. Web dùng đúng danh tính MariaDB của người đang đăng nhập. Thông tin kết nối được mã hóa trong phiên phía máy chủ. Phiên nghỉ quá 30 phút hết hạn. Cấu hình local.php do trình cài tạo riêng và không đưa vào ZIP.
+Chạy `php tools/test.php` trong qldiem66 để kiểm tra mô phỏng giao diện, điều hướng, ánh xạ thủ tục và giới hạn quyền. Bộ này không kết nối SQL Server. Kiểm thử SQL thực nằm trong 00_CaiDat.sql, chỉ chạy khi tạo mới. Với dữ liệu mẫu, sv01 xem HP01 có điểm 8 và 7,5, tổng kết 7,7. gv02 không được thấy HP01.
+## Đăng ký và duyệt trên web
 
-## Kiểm thử và xử lý sự cố
+Bước cài tự chạy thêm database/09_web.sql sau khi xác nhận CSDL tồn tại. Tệp bổ sung người dùng hv_web và thủ tục phục vụ giao diện, không thêm bảng. Chạy lại ChayWeb.cmd sau khi cấp người dùng bằng công cụ CLI để cập nhật quyền ánh xạ phiên. Tài khoản Windows chạy khâu cài đặt cần quyền tạo người dùng và thủ tục trong CSDL. Các kết nối web chuyển sang hv_web trước khi truy vấn, sau đó đổi sang tài khoản đã xác thực. Chỉ dùng trên máy thực hành cục bộ.
 
-Bộ cài tự kiểm tra cấu trúc, đăng nhập, quyền, điểm, chuyển lớp, hoàn tác, duyệt và trả điểm trên dữ liệu mới. Đợi kiểm thử thành công trước khi thao tác. Có thể chạy lại phần kiểm tra không sửa dữ liệu với & C:\xampp\php\php.exe tools\test.php. Cần mở khóa tài khoản mẫu trước khi chạy. Việc sửa dữ liệu mẫu hoặc đổi mật khẩu có thể làm kết quả khác dự kiến.
-
-
-Trang lỗi 403 cần truy cập qua localhost trên chính máy cài và bật Apache của XAMPP. Kiểm tra nhật ký apache/logs/error.log khi có lỗi PHP. Trang lỗi 404 thường do sai đường dẫn htdocs hoặc cổng Apache.
+1. Giáo vụ tạo hồ sơ sinh viên chưa có tài khoản. Sinh viên mở Đăng ký, nhập đúng mã, họ tên, email và đặt mật khẩu.
+2. Yêu cầu chờ nằm tại app/private/requests, ngoài public, được bỏ qua khi commit. Mật khẩu chỉ lưu dạng băm. Khi chạy Apache phải giữ quy tắc chặn app/.htaccess.
+3. Admin xác minh người gửi rồi duyệt hoặc từ chối. Thao tác duyệt kiểm tra lại hồ sơ trong giao dịch SQL. Nếu sai hồ sơ, yêu cầu vẫn còn để xử lý. Chưa có gửi email tự động.
+4. Admin có thể tạo tài khoản SV, GV và giáo vụ, đổi mật khẩu, khóa, mở khóa hoặc xóa tài khoản thường. Xóa tài khoản giữ hồ sơ và điểm. Tài khoản quản trị mới do chủ CSDL cấp. Thủ tục nội bộ chạy với quyền chủ để gọi sp_TaoTaiKhoan, không cấp quyền trực tiếp lên thủ tục gốc cho Admin.
+5. Theo ma trận chương 2 và 05_roles.sql, cả Admin và giáo vụ quản lý môn học và lớp học phần. Hình 1.5–1.6 chỉ vẽ giáo vụ. Nếu cần thay đổi chính sách, cập nhật cả sơ đồ, ma trận và quyền SQL.
diff --git a/qldiem66/.gitignore b/qldiem66/.gitignore
index b8db720..617a20a 100644
--- a/qldiem66/.gitignore
+++ b/qldiem66/.gitignore
@@ -18,3 +18,5 @@
 /.vscode/
 Thumbs.db
 .DS_Store
+/tools/*.exe
+/app/private/
diff --git a/qldiem66/README.md b/qldiem66/README.md
deleted file mode 100644
index ae4087c..0000000
--- a/qldiem66/README.md
+++ /dev/null
@@ -1,49 +0,0 @@
-# QUẢN LÝ SINH VIÊN
-
-Ứng dụng PHP MVC thuần, dùng XAMPP trên Windows. Cần PHP 8.0 trở lên, pdo_mysql, openssl, mbstring và MariaDB 10.4 trở lên. Không cần Composer, Node, kết nối mạng hay mod_rewrite. Dùng cục bộ cho bài tập.
-
-## Chạy với XAMPP trên Windows
-
-1. Clone repo vào C:\xampp\htdocs\HQTCSDL và bật Apache, MySQL.
-2. Mở http://localhost/HQTCSDL/ (đổi tên thư mục hoặc cổng Apache nếu cần).
-3. Đăng nhập bằng tài khoản trong C:\xampp\qldiem66-private\tai-khoan.json. Giữ kín tệp này.
-
-Lần đầu trên máy mới, ứng dụng tự chạy bộ cài PHP CLI của XAMPP, gồm SQL 01–06 và 08. Cần bật proc_open và có quyền ghi thư mục dự án, thư mục riêng cạnh htdocs. Mặc định MariaDB dùng 127.0.0.1 cổng 3306, root mật khẩu trống. Nếu khác, đặt biến môi trường QL66_DB_PORT, QL66_DB_ADMIN, QL66_DB_PASSWORD cho Apache trước khi khởi động. Không commit mật khẩu.
-
-Nếu đã có CSDL, ứng dụng giữ nguyên dữ liệu và tài khoản. Giữ local.php và thư mục riêng khi chuyển máy. Bản clone thiếu local.php sẽ tạo khóa phiên mới. Nếu thiếu tệp tài khoản cũ, liên hệ người quản trị để khôi phục. Nếu cài dở, kiểm tra trạng thái trước khi tiếp tục thủ công bằng tools/install.php --resume trong qldiem66.
-
-## Di chuyển bản đã cài
-
-Giữ lại local.php của bản cũ khi thay mã nguồn; không đưa tệp này lên GitHub. Giữ nguyên thư mục qldiem66-private cạnh htdocs và CSDL hiện có. Không chạy lại trình cài chỉ vì đổi đường dẫn. Phiên đăng nhập cũ không dùng lại ở URL mới; tải lại trang và đăng nhập lại. Ví dụ URL mới: http://localhost/BTL/Nhom11/quanly/.
-
-Nếu cần chạy lại trình cài với trạng thái cũ sau khi di chuyển, đặt `$env:QL66_PREVIOUS_ROOT` bằng đường dẫn tuyệt đối của dự án trước khi di chuyển (đúng như lúc cài). Trình cài xác thực khóa cấu hình trước khi cập nhật định danh. Nếu từng chạy bản lỗi ở thư mục lồng nhau, kiểm tra thư mục qldiem66-private bị tạo nhầm bên trong htdocs; sao lưu và chuyển dữ liệu cần thiết ra ngoài htdocs, không ghi đè dữ liệu hiện có.
-
-Tên CSDL và thư mục dữ liệu riêng là định danh ứng dụng cố định, không phụ thuộc tên thư mục mã nguồn. Các bản sao dùng chung CSDL và dữ liệu đăng ký, nhưng có cookie phiên riêng.
-
-## Trình diễn
-
-- admin xem các tài khoản, khóa sv03, thử đăng nhập bằng sv03 rồi mở lại. Tài khoản quản trị web không có quyền root.
-- giaovu thêm hoặc sửa hồ sơ, mở lớp, xếp và chuyển sinh viên. Thử chuyển SV01 từ HP01 sang HP02 đã đầy, rồi sang HP03 và chuyển lại trước khi chấm.
-- gv02 không được thấy HP01. Dùng gv01 nhập 8 và 7 cho SV01 ở HP01, bấm Lưu. Nhập 6 và để trống điểm thi cho SV02, bấm Lưu. Thử gửi, bổ sung 3 rồi Lưu và gửi lại.
-- tk có thể trả về để sửa. Sau khi gửi lại, thử xem bằng sv01 trước khi dùng tk công bố. Trưởng khoa xem tỷ lệ đạt 50%. Khi công bố thì không mở lại lớp, dùng lớp mới cho lượt trình diễn tiếp theo.
-- sv01 xem HP01 được 7,4. sv02 chỉ thấy 4,2 của mình. HP04 đã được công bố sẵn. Dùng cửa sổ riêng tư hoặc trình duyệt khác để giữ hai phiên.
-- Muốn tạo sinh viên đăng nhập được, trước hết thêm hồ sơ SV04 bằng giaovu. Người quản trị máy chạy & C:\xampp\php\php.exe tools\provision.php sv04 SV SV04. Cú pháp tương tự cho GV. Vai trò ADMIN, GIAOVU, TK chỉ cần tên và vai trò. Chức năng cấp quyền máy chủ chỉ có trên dòng lệnh.
-
-## Tổ chức mã nguồn
-
-- public/index.php tiếp nhận yêu cầu, kiểm tra phiên và CSRF. app/Controllers xác thực đầu vào, kiểm tra vai trò, điều hướng.
-- app/Models/School.php dùng PDO với tham số. app/Views chứa giao diện. CSS và JavaScript nằm ở public.
-- database/01 tới 06 tạo đúng 5 bảng, 5 hàm, 5 khung nhìn, 5 trigger, 10 thủ tục, dữ liệu và 5 role MariaDB. Tệp 06 là mẫu, trình cài thay dấu hỏi bằng mật khẩu mới, không nhập trực tiếp. Tệp 07 dùng kiểm tra trong phpMyAdmin.
-- Tên tài khoản MariaDB là q66_ cộng tên đăng nhập web. Trong SQL dùng USER() để xác định kết nối. Các tài khoản chỉ có quyền đọc view và chạy thủ tục đã cấp. Khóa ứng dụng chặn đọc/ghi khi tài khoản mất hiệu lực, không xóa tài khoản khỏi máy chủ.
-- Điểm là số thập phân từ 0 đến 10. Tổng kết làm tròn một chữ số sau dấu phẩy, 40% quá trình và 60% thi. Một bản ghi chưa có điểm vẫn là một lần xếp lớp.
-- Không chạy mã này trên mạng công cộng. Web dùng đúng danh tính MariaDB của người đang đăng nhập. Thông tin kết nối được mã hóa trong phiên phía máy chủ. Phiên nghỉ quá 30 phút hết hạn. Cấu hình local.php do trình cài tạo riêng và không đưa vào ZIP.
-
-## Kiểm thử và xử lý sự cố
-
-Bộ cài tự kiểm tra cấu trúc, đăng nhập, quyền, điểm, chuyển lớp, hoàn tác, duyệt và trả điểm trên dữ liệu mới. Đợi kiểm thử thành công trước khi thao tác. Có thể chạy lại phần kiểm tra không sửa dữ liệu với & C:\xampp\php\php.exe tools\test.php. Cần mở khóa tài khoản mẫu trước khi chạy. Việc sửa dữ liệu mẫu hoặc đổi mật khẩu có thể làm kết quả khác dự kiến.
-
-
-Trang lỗi 403 cần truy cập qua localhost trên chính máy cài và bật Apache của XAMPP. Kiểm tra nhật ký apache/logs/error.log khi có lỗi PHP. Trang lỗi 404 thường do sai đường dẫn htdocs hoặc cổng Apache.
-
-### Phiên bản sửa CSRF V2
-Giữ local.php và CSDL cũ. Mở lại URL dự án, tải lại trang và đăng nhập lại (cookie phiên đã đổi tên). PHP tự tạo thư mục sessions trong qldiem66-private cạnh htdocs; Apache cần quyền ghi. Không tắt CSRF. Nếu vẫn lỗi, kiểm tra cookie trình duyệt và Apache error.log.
diff --git a/qldiem66/TEST_REPORT.md b/qldiem66/TEST_REPORT.md
deleted file mode 100644
index 9b1407b..0000000
--- a/qldiem66/TEST_REPORT.md
+++ /dev/null
@@ -1,13 +0,0 @@
-# Kết quả kiểm thử
-
-- PASS: php -l trên toàn bộ 29 tệp PHP.
-- PASS: node --check public/app.js.
-- PASS: HTTP trên PHP development server với ba vị trí a, parent/deep/renamed, space name/điểm: chuyển hướng giữ query, trang đăng ký, cookie path, CSRF giữ qua GET, tải CSS/JS, từ chối CSRF sai và hiển thị thông báo.
-- Chưa kiểm thử Apache/.htaccess thực tế, đăng nhập MariaDB, CRUD, phân quyền và giao dịch SQL: môi trường không có MariaDB, pdo_mysql và mbstring. Cần chạy bộ kiểm thử gốc trên XAMPP. PHP development server không áp dụng .htaccess; chỉ dùng cho kiểm thử nội bộ.
-- Không có AJAX/fetch trong mã gốc; JS tìm kiếm/phân trang xử lý tại trình duyệt, giữ nguyên.
-- Không đổi schema, SQL, giao diện hay quyền nghiệp vụ. Không đóng gói local.php hoặc bản sao install.php.bak. Bản đang sử dụng cần giữ local.php cũ.
-
-## Bản sửa phiên V2
-- PASS: PHP lint, JavaScript syntax; HTTP GET liên tiếp giữ CSRF, POST token đúng đi tới kiểm tra dữ liệu, POST token sai bị từ chối, trên đường dẫn lồng nhau có dấu cách.
-- Chưa kiểm thử đăng nhập/CRUD thật trên XAMPP; môi trường thiếu mbstring và MariaDB. Chưa xác định được nguyên nhân chính xác trên máy người dùng.
-- Đổi tên cookie phiên, lưu phiên riêng ngoài htdocs, đồng bộ thời hạn 1800 giây; cần đăng nhập lại. Apache cần quyền ghi qldiem66-private.
diff --git a/qldiem66/app/Controllers/AuthController.php b/qldiem66/app/Controllers/AuthController.php
index 7cd58dd..4d4013a 100644
--- a/qldiem66/app/Controllers/AuthController.php
+++ b/qldiem66/app/Controllers/AuthController.php
@@ -1,37 +1,12 @@
 <?php
-declare(strict_types=1);
-
-final class AuthController {
-    private array $cfg;
-    public function __construct(array $cfg) { $this->cfg=$cfg; }
-
-    public function login(): void {
-        $user = strtolower(input('user',24));
-        if (!str_starts_with($user,'q66_')) $user = 'q66_'.$user;
-        $pw = $_POST['password'] ?? '';
-        if (!is_string($pw) || strlen($pw)>150) throw new DomainException('Mật khẩu không hợp lệ.');
-        new School($this->cfg,$user,$pw);
-        session_regenerate_id(true);
-        $iv = random_bytes(12);
-        $enc = openssl_encrypt($pw,'aes-256-gcm',hex2bin($this->cfg['session_key']),OPENSSL_RAW_DATA,$iv,$tag,$user);
-        if ($enc===false) throw new RuntimeException('Không thể tạo phiên.');
-        $_SESSION = ['user'=>$user,'cipher'=>$enc,'iv'=>$iv,'tag'=>$tag,'seen'=>time()];
-        go();
-    }
-
-    public function resume(): ?School {
-        if (!isset($_SESSION['user'])) return null;
-        if (time() - ($_SESSION['seen'] ?? 0) > 1800) throw new DomainException('Phiên hết hạn. Hãy đăng nhập lại.');
-        $user = $_SESSION['user'];
-        $pw = openssl_decrypt($_SESSION['cipher'],'aes-256-gcm',hex2bin($this->cfg['session_key']),
-            OPENSSL_RAW_DATA,$_SESSION['iv'],$_SESSION['tag'],$user);
-        if ($pw===false) throw new DomainException('Phiên không còn hợp lệ.');
-        $_SESSION['seen']=time();
-        return new School($this->cfg,$user,$pw);
-    }
-
-    public function logout(): void {
-        $_SESSION=[];
-        session_regenerate_id(true);
-    }
+function login(): void {
+    $user=strtolower(trim($_POST['user']??''));
+    if(!str_starts_with($user,'q66_')) $user='q66_'.$user;
+    if(!preg_match('/^q66_[a-z0-9_]{1,36}$/D',$user)) throw new RuntimeException('Tên tài khoản không hợp lệ.');
+    $row=query66('EXEC dbo.sp_WebLogin @p0',[$user])[0]??[];
+    if(!password_verify($_POST['password']??'', $row['MatKhauHash']??'')) throw new RuntimeException('Sai thông tin đăng nhập hoặc tài khoản đã khóa.');
+    $stamp=hash('sha256',$row['MatKhauHash']);
+    if(!query66('SELECT * FROM dbo.v_Toi',[],$user)) throw new RuntimeException('Chưa cấp quyền SQL.');
+    session_regenerate_id(true);
+    $_SESSION=['user'=>$user,'stamp'=>$stamp,'last'=>time()];
 }
diff --git a/qldiem66/app/Controllers/SchoolController.php b/qldiem66/app/Controllers/SchoolController.php
index df62877..19f60e3 100644
--- a/qldiem66/app/Controllers/SchoolController.php
+++ b/qldiem66/app/Controllers/SchoolController.php
@@ -1,136 +1,70 @@
 <?php
-declare(strict_types=1);
-
-final class SchoolController {
-    private School $model;
-    private string $role;
-    public function __construct(School $model) {
-        $this->model=$model;
-        $this->role=$model->me['VaiTro'];
-    }
-    private function score(string $key): ?string {
-        $value=str_replace(',','.',input($key,8,true));
-        if ($value==='') return null;
-        if (!preg_match('/^(?:[0-9](?:\.[0-9]{1,2})?|10(?:\.0{1,2})?)$/D',$value)) {
-            throw new DomainException('Nhập điểm từ 0 đến 10, tối đa hai chữ số thập phân.');
-        }
-        return $value;
-    }
-    private function contact(): array {
-        $mail=input('email',150);
-        $tel=input('phone',20,true);
-        if(!filter_var($mail,FILTER_VALIDATE_EMAIL)) throw new DomainException('Địa chỉ email không hợp lệ.');
-        if($tel!=='' && !preg_match('/^\+?[0-9 .()-]{8,19}$/D',$tel)) throw new DomainException('Kiểm tra số điện thoại.');
-        return [$mail,$tel?:null];
+// The order of fields matches the parameters of each stored procedure.
+const EDITORS=[
+    'students'=>['sp_LuuSinhVien','MaSV HoTen NgaySinh GioiTinh Email DienThoai DiaChi MaLopHC'],
+    'teachers'=>['sp_LuuGiangVien','MaGV HoTen Email DienThoai BoMon'],
+    'subjects'=>['sp_LuuMonHoc','MaMon TenMon SoTinChi'],
+    'classes'=>['sp_LuuLopHocPhan','MaLHP MaMon MaGV HocKy NamHoc SiSoToiDa']
+];
+const SOURCES=[
+    'accounts'=>'v_TaiKhoanChiTiet','students'=>'v_SinhVienChiTiet','teachers'=>'v_GiangVienChiTiet',
+    'subjects'=>'MonHoc','classes'=>'v_LopHocPhanChiTiet','majors'=>'ChuyenNganh','groups'=>'LopHanhChinh',
+    'grades'=>'v_BangDiem','results'=>'v_DiemCaNhan','profile'=>'v_HoSoCaNhan'
+];
+function editor($role,$tab){
+    return in_array($role,['ADMIN','GIAOVU'],true) ? (EDITORS[$tab]??null) : null;
+}
+function getRows($role,$tab){
+    if(!isset(menus($role)[$tab])) throw new RuntimeException('Không có quyền.');
+    if($tab==='report'||$tab==='enroll') return school('EXEC dbo.sp_ThongKe');
+    $source=$tab==='classes' && $role!=='ADMIN' ? 'v_LopHocPhan' : SOURCES[$tab];
+    return school("SELECT * FROM dbo.$source ORDER BY 1");
+}
+function value66($key,$optional=false,$max=15){
+    $v=trim(old($key));
+    if($v==='' && $optional) return null;
+    if($v==='' || mb_strlen($v)>$max) throw new RuntimeException("Kiểm tra trường $key (tối đa $max ký tự).");
+    if(in_array($key,['HocKy','SoTinChi','NamHoc','SiSoToiDa'],true) && !filter_var($v,FILTER_VALIDATE_INT,['options'=>['min_range'=>1,'max_range'=>2147483647]]))
+        throw new RuntimeException('Cần nhập số nguyên dương.');
+    if(str_starts_with($key,'Ma') && !preg_match('/^[a-zA-Z0-9_.-]+$/D',$v)) throw new RuntimeException('Mã không hợp lệ.');
+    if($key==='Email' && !filter_var($v,FILTER_VALIDATE_EMAIL)) throw new RuntimeException('Email không hợp lệ.');
+    if($key==='DienThoai' && !preg_match('/^[+0-9 ().-]+$/D',$v)) throw new RuntimeException('Số điện thoại không hợp lệ.');
+    if($key==='NgaySinh' && ((DateTime::createFromFormat('!Y-m-d',$v) ?: null)?->format('Y-m-d')!==$v)) throw new RuntimeException('Ngày sinh không hợp lệ.');
+    if(in_array($key,['DiemQT','DiemThi'])){
+        $v=str_replace(',','.',$v);
+        if(!preg_match('/^\d{1,2}(\.\d{1,2})?$/D',$v)||$v>10) throw new RuntimeException('Điểm từ 0 đến 10, tối đa 2 chữ số thập phân.');
     }
-    public function post(string $action):void {
-        $staff=['student','teacher','class','enroll','transfer','remove'];
-        $map=['ADMIN'=>array_merge($staff,['account','user']),'GIAOVU'=>$staff,'TK'=>['review'],
-            'GV'=>['score','erase','review','contact'],'SV'=>['contact']];
-        if(!in_array($action,$map[$this->role]??[],true)) throw new DomainException('Vai trò của bạn không được thao tác này.');
-        $back=[];
-        if($action==='student'||$action==='teacher'){
-            $sv=$action==='student';
-            [$mail,$phone]=$this->contact();
-            $birthday=$sv?input('birthday',10,true):'';
-            if($birthday!=='' && (date('Y-m-d',strtotime($birthday)?:0)!==$birthday || $birthday>date('Y-m-d'))) throw new DomainException('Ngày sinh không hợp lệ.');
-            $id=code('id');
-            $args=[$sv?'SV':'GV',$id,input('name',100),input('group',$sv?20:100),$mail,$phone,
-             $birthday?:null,$sv?input('gender',20,true):null,$sv?input('address',200,true):null,$sv?input('major',100,true):null,integer('edit',0,1)];
-            $back=['tab'=>$action,'view'=>$id]; $action='person';
-        }elseif($action==='remove'){
-            $what=code('kind');
-            $back=['tab'=>match($what){'SV'=>'student','GV'=>'teacher','LHP'=>'classes',default=>throw new DomainException('Lựa chọn không hợp lệ.')}];
-            $args=[$what,code('id')];
-        }elseif($action==='contact'){
-            [$mail,$phone]=$this->contact();
-            $args=[$mail,$phone,$this->role==='SV'?input('address',200,true):null];
-            $back=['tab'=>'mine'];
-        }elseif($action==='account'){
-            $args=[input('account',40),integer('active',0,1)];$back=['tab'=>'accounts'];
-        }elseif($action==='user'){
-            $op=code('op'); $name=strtolower(input('login',20));
-            if(!preg_match('/^[a-z0-9_]{2,20}$/D',$name)) throw new DomainException('Tên tài khoản chỉ gồm chữ không dấu, số và gạch dưới.');
-            $role=$op==='DELETE'?'':code('role');
-            $ref=match($role){'GV'=>code('gv'),'SV'=>code('sv'),default=>null};
-            $pw=$_POST['newpass']??'';
-            if(!is_string($pw)||strlen($pw)>128||(($op==='ADD'||$pw!=='')&&mb_strlen($pw)<10)) throw new DomainException('Mật khẩu cần từ 10 ký tự và tối đa 128 byte.');
-            $args=[$op,'q66_'.$name,$role,$ref,$pw];$back=['tab'=>'accounts'];
-        }else{
-            $id=code('class'); $back=['tab'=>'classes','id'=>$id];
-            $args=match($action){
-                'class'=>[$id,code('subject'),input('title',100),code('teacher'),integer('term',1,3),integer('year',2000,2100),integer('max',1,500),integer('edit',0,1)],
-                'enroll'=>[$id,code('student'),input('op',8)],
-                'transfer'=>[$id,code('target'),code('student')],
-                'score'=>[$id,code('student'),$this->score('qt'),$this->score('exam')],
-                'erase'=>[$id,code('student'),null,null],
-                'review'=>[$id,input('op',16)]
-            };
-            if($action==='erase')$action='score';
-            if($action==='review'&&$this->role==='TK'&&$args[1]==='TRA') unset($back['id']);
-        }
-        $this->model->save($action,$args);
-        $_SESSION['flash']=['ok','Đã cập nhật dữ liệu.'];
-        go($back);
+    return $v;
+}
+function save66($role,$tab,$action){
+    if(!isset(menus($role)[$tab])) throw new RuntimeException('Không có quyền.');
+    if($tab==='accounts' && $action!=='toggle'){
+        manageAccount($role,$action);
+        return;
     }
-    public function page():array {
-        $m=$this->model;$r=$this->role;
-        $nav=menus66($r);
-        $tab=$_GET['tab']??(isset($_GET['id'])?'classes':'home');
-        if(!is_string($tab)||!isset($nav[$tab]))$tab='home';
-        $data=['file'=>$tab,'title'=>$nav[$tab],'tab'=>$tab,'nav'=>$nav];
-        $staff=in_array($r,['ADMIN','GIAOVU'],true);
-        if($tab==='home'){
-            if($r==='SV'){
-                $data['registrations']=$m->roster(); $data['grades']=$m->mine();
-            } else {
-                $data['classes']=$m->classes();
-                if($staff||$r==='TK'){
-                    $data['studentCount']=count($m->directory('SV'));
-                    $data['teacherCount']=count($m->directory('GV'));
-                }
-                if($r==='ADMIN')$data['accountCount']=count($m->accounts());
-            }
-        } elseif(in_array($tab,['student','teacher','mine'],true)){
-            $sv=$tab==='student'||($tab==='mine'&&$r==='SV');
-            $people=$m->directory($sv?'SV':'GV');
-            $item=null;$mode='list';
-            if($tab==='mine'){ $item=$people[0]??null;$mode='view'; }
-            elseif(isset($_GET['new'])&&$staff)$mode='new';
-            elseif(isset($_GET['edit'])||isset($_GET['view'])){
-                foreach($people as $person) if($person['Ma']===($_GET['edit']??$_GET['view']??''))$item=$person;
-                if($item)$mode=isset($_GET['edit'])&&$staff?'edit':'view';
-            }
-            $data['file']='directory'; $data+=compact('sv','people','item','mode','staff');
-            if($item&&$mode==='view'){
-                $data['links']=$sv?$m->roster($item['Ma']):array_filter($m->classes(),fn($x)=>$x['MaGV']===$item['Ma']);
-            }
-        } elseif($tab==='accounts'){
-            $data['accounts']=$m->accounts();$data['assigned']=null;
-            foreach($data['accounts'] as $a) if($a['TenDangNhap']===($_GET['edit']??'')&&$a['TenDangNhap']!==$m->me['TenDangNhap'])$data['assigned']=$a;
-            if($data['assigned']||isset($_GET['new'])) {
-                $data['students']=$m->directory('SV'); $data['teachers']=$m->directory('GV');
-            }
-        } elseif($tab==='personal') $data['grades']=$m->mine();
-        elseif($tab==='roster') $data['registrations']=$m->roster();
-        elseif($tab==='classes'||$tab==='report'){
-            $classes=$m->classes(); $current=null;
-            foreach($classes as $c) if($c['MaLHP']===($_GET['id']??''))$current=$c;
-            $data+=compact('classes','current');
-            if($tab==='report'){
-                $data['reports']=[];
-                foreach($classes as $c) if($c['TrangThai']==='DA_CONG_BO') $data['reports'][]=$c+$m->stats($c['MaLHP']);
-                return $data;
-            }
-            if($staff){
-                $data['teachers']=array_map(fn($x)=>['MaGV'=>$x['Ma'],'HoTen'=>$x['HoTen']],$m->directory('GV'));
-                if($current) $data['students']=array_map(fn($x)=>['MaSV'=>$x['Ma'],'HoTen'=>$x['HoTen']],$m->directory('SV'));
-            }
-            if($current){
-                $id=$current['MaLHP'];$data['title']=$current['TenMon'];$data['file']='detail';$data['grades']=$m->grades($id);
-                if($r==='TK'&&$current['TrangThai']==='DA_CONG_BO')$data['stats']=$m->stats($id);
-            }
+    $edit=editor($role,$tab);
+    if($edit && in_array($action,['THEM','SUA','XOA'],true)){
+        [$proc,$columns]=$edit;
+        $args=[$action];
+        $length=['HoTen'=>100,'DiaChi'=>255,'GioiTinh'=>10,'Email'=>$tab==='teachers'?150:100,
+            'DienThoai'=>$tab==='teachers'?20:15,'BoMon'=>100,'TenMon'=>100];
+        foreach(explode(' ',$columns) as $key){
+            $args[]=value66($key,in_array($key,['NgaySinh','GioiTinh','DiaChi','BoMon','DienThoai']),$length[$key]??15);
+            if($action==='XOA') break;
         }
-        return $data;
+        $params=implode(',',array_map(fn($i)=>'@p'.$i,array_keys($args)));
+        return school("EXEC dbo.$proc $params",$args);
     }
+    $sv=fn()=>value66('MaSV');
+    $hp=fn()=>value66('MaLHP');
+    return match("$tab/$action"){
+        'accounts/toggle'=>school('EXEC dbo.sp_User66 @p0,@p1',[value66('TenDangNhap',false,40),value66('HoatDong',false,1)==='1'?1:0]),
+        'grades/grade'=>school('EXEC dbo.sp_CapNhatDiem @p0,@p1,@p2,@p3',[$sv(),$hp(),value66('DiemQT',true),value66('DiemThi',true)]),
+        'profile/contact'=>school('EXEC dbo.sp_LienHe66 @p0,@p1',[value66('Email',false,$role==='GV'?150:100),value66('DienThoai',true,$role==='GV'?20:15)]),
+        'enroll/add'=>school('EXEC dbo.sp_XepSinhVien @p0,@p1',[$sv(),$hp()]),
+        'enroll/move'=>school('EXEC dbo.sp_ChuyenLop @p0,@p1,@p2',[$sv(),$hp(),value66('MaDen')]),
+        'enroll/remove'=>school('EXEC dbo.sp_ChuyenLop @p0,@p1,NULL',[$sv(),$hp()]),
+        default=>throw new RuntimeException('Thao tác không được phép.')
+    };
 }
+
diff --git a/qldiem66/app/Models/Registration.php b/qldiem66/app/Models/Registration.php
index eff7a0f..dbc2f03 100644
--- a/qldiem66/app/Models/Registration.php
+++ b/qldiem66/app/Models/Registration.php
@@ -1,58 +1,68 @@
 <?php
-declare(strict_types=1);
-final class Registration {
-    private static function folder():string {
-        $dir=privateDirectory().'/dang-ky';
-        if(!is_dir($dir)&&!@mkdir($dir,0700,true)&&!is_dir($dir))throw new RuntimeException('Không mở được nơi lưu đăng ký.');
-        return $dir;
-    }
-    public static function pending():array {
-        $rows=[];
-        foreach(glob(self::folder().'/*.json')?:[] as $path){
-            $data=json_decode((string)@file_get_contents($path),true);
-            if(is_array($data))$rows[basename($path,'.json')]=$data;
-        }
-        return $rows;
-    }
-    public static function submit():void {
-        $id=code('student'); $name=input('fullname',100); $email=strtolower(input('email',150)); $login=strtolower(input('username',20));
-        if(!filter_var($email,FILTER_VALIDATE_EMAIL)||!preg_match('/^[a-z0-9_]{2,20}$/D',$login)||str_starts_with($login,'q66_'))
-            throw new DomainException('Kiểm tra email và tên đăng nhập. Không dùng tiền tố q66_.');
-        if(time()-($_SESSION['sent66']??0)<30)throw new DomainException('Đợi 30 giây trước khi gửi lại.');
-        $dir=self::folder();$rows=self::pending();
-        if(count($rows)>=200)throw new DomainException('Danh sách chờ đã đầy. Hãy liên hệ quản trị viên.');
-        $key=hash('sha256',$id.'|'.$email.'|'.$login);
-        $file=$dir.'/'.$key.'.json';
-        $json=json_encode(compact('id','name','email','login'),JSON_THROW_ON_ERROR);
-        if(!is_file($file)&&file_put_contents($file,$json,LOCK_EX)!==strlen($json))throw new RuntimeException('Không thể lưu yêu cầu.');
-        $_SESSION['sent66']=time();
+function accountName(): string {
+    $name=strtolower(value66('TenDangNhap',false,40));
+    if(!str_starts_with($name,'q66_')) $name='q66_'.$name;
+    if(!preg_match('/^q66_[a-z0-9_]{1,36}$/D',$name)) throw new RuntimeException('Tên chỉ gồm chữ thường không dấu, số và dấu gạch dưới.');
+    return $name;
+}
+function newHash():string {
+    $pass=old('newPassword');
+    if(strlen($pass)<8 || strlen($pass)>72 || $pass!==old('repeatPassword'))
+        throw new RuntimeException('Nhập mật khẩu từ 8 đến 72 byte và xác nhận trùng khớp.');
+    return password_hash($pass,PASSWORD_DEFAULT);
+}
+function requestDir():string {
+    $dir=getenv('HOCVU_QUEUE') ?: dirname(__DIR__,2).'/app/private/requests';
+    if(!is_dir($dir)&& !@mkdir($dir,0700,true)&& !is_dir($dir)) throw new RuntimeException('Không tạo được thư mục chờ duyệt.');
+    return $dir;
+}
+function pending(): array {
+    $result=[];
+    foreach(glob(requestDir().'/*.json')?:[] as $path){
+        $data=json_decode(file_get_contents($path),true);
+        if(is_array($data)) $result[basename($path,'.json')]=$data;
     }
-    public static function review(School $model):array {
-        if($model->me['VaiTro']!=='ADMIN')throw new DomainException('Chỉ quản trị viên được duyệt.');
-        $key=input('request',64);
-        if(!preg_match('/^[a-f0-9]{64}$/D',$key))throw new DomainException('Mã yêu cầu sai.');
-        $dir=self::folder();
-        $lock=fopen($dir.'/review.lock','c');
-        if(!$lock||!flock($lock,LOCK_EX))throw new RuntimeException('Không thể khóa yêu cầu.');
-        try{
-            $row=self::pending()[$key]??null;
-            if(!$row)throw new DomainException('Yêu cầu đã được xử lý.');
-            $op=input('decision',10);
-            $msg='Đã từ chối yêu cầu.';
-            $credential=null;
-            if($op==='approve'){
-                $ok=false;
-                foreach($model->directory('SV') as $s){
-                    if($s['Ma']===$row['id'] && strcasecmp($s['Email'],$row['email'])===0 && mb_strtolower(trim($s['HoTen']))===mb_strtolower($row['name']))$ok=true;
-                }
-                if(!$ok)throw new DomainException('Mã, họ tên hoặc email chưa khớp hồ sơ. Kiểm tra mục Sinh viên.');
-                $pw=bin2hex(random_bytes(8)).'Aa7!';
-                $model->save('user',['ADD','q66_'.$row['login'],'SV',$row['id'],$pw]);
-                $msg='Đã duyệt yêu cầu của '.$row['id'].'.';
-                $credential=['id'=>$row['id'],'name'=>$row['name'],'login'=>$row['login'],'password'=>$pw];
-            }elseif($op!=='reject')throw new DomainException('Lựa chọn không hợp lệ.');
-            if(!@unlink($dir.'/'.$key.'.json'))$msg.=' Không xóa được yêu cầu khỏi danh sách chờ.';
-            return ['message'=>$msg,'credential'=>$credential];
+    return $result;
+}
+function registerStudent():void {
+    $data=['name'=>accountName(),'id'=>value66('MaSV'),'full'=>value66('HoTen',false,100),
+           'email'=>value66('Email',false,100),'hash'=>newHash()];
+    $dir=requestDir();
+    $lock=fopen($dir.'/queue.lock','c');
+    if(!$lock || !flock($lock,LOCK_EX)) throw new RuntimeException('Không thể mở hàng chờ.');
+    try{
+        $list=pending();
+        if(count($list)>=200) throw new RuntimeException('Hàng chờ đã đầy.');
+        foreach($list as $r) if(!strcasecmp($data['id'],$r['id']) || $data['name']===$r['name'])
+            throw new RuntimeException('Mã sinh viên hoặc tên tài khoản đã có yêu cầu.');
+        $file=$dir.'/'.bin2hex(random_bytes(16));
+        $json=json_encode($data,JSON_THROW_ON_ERROR);
+        if(file_put_contents($file.'.tmp',$json)!==strlen($json)||!rename($file.'.tmp',$file.'.json'))
+            throw new RuntimeException('Chưa lưu được yêu cầu.');
+    }finally{fclose($lock);}
+}
+function manageAccount($role,$op):void {
+    if($role!=='ADMIN') throw new RuntimeException('Không có quyền.');
+    if(in_array($op,['approve','reject'],true)){
+        $key=old('requestId');
+        if(!preg_match('/^[a-f0-9]{32}$/D',$key)) throw new RuntimeException('Yêu cầu không hợp lệ.');
+        $lock=fopen(requestDir().'/queue.lock','c');
+        if(!$lock || !flock($lock,LOCK_EX)) throw new RuntimeException('Không mở được hàng chờ.');
+        try {
+            $r=pending()[$key]??throw new RuntimeException('Yêu cầu đã xử lý.');
+            if($op==='approve') school('EXEC dbo.sp_WebAccount @p0,@p1,@p2,@p3,@p4,@p5,@p6',
+                 [$op,$r['name'],$r['hash'],'SV',$r['id'],$r['email'],$r['full']]);
+            if(!unlink(requestDir().'/'.$key.'.json')) throw new RuntimeException('Đã xử lý nhưng chưa dọn được hàng chờ.');
         }finally{fclose($lock);}
+        return;
     }
+    $name=accountName();
+    if($name===($_SESSION['user']??'')) throw new RuntimeException('Không được thao tác trên chính mình.');
+    if($op==='add'){
+        $type=value66('VaiTro');
+        $id=match($type){'SV'=>value66('MaSV'),'GV'=>value66('MaGV'),'GIAOVU'=>null,default=>throw new RuntimeException('Sai vai trò.')};
+        school('EXEC dbo.sp_WebAccount @p0,@p1,@p2,@p3,@p4',[$op,$name,newHash(),$type,$id]);
+    }elseif($op==='edit') school('EXEC dbo.sp_WebAccount @p0,@p1,@p2',[$op,$name,newHash()]);
+    elseif($op==='delete') school('EXEC dbo.sp_WebAccount @p0,@p1',[$op,$name]);
+    else throw new RuntimeException('Thao tác tài khoản không hợp lệ.');
 }
diff --git a/qldiem66/app/Models/School.php b/qldiem66/app/Models/School.php
index fed239f..36d99eb 100644
--- a/qldiem66/app/Models/School.php
+++ b/qldiem66/app/Models/School.php
@@ -1,66 +1,39 @@
 <?php
-declare(strict_types=1);
+require_once __DIR__.'/../../config.php';
 
-final class School {
-    private PDO $db;
-    public array $me;
-
-    public function __construct(array $config, string $user, string $password) {
-        if (!preg_match('/^q66_[a-z0-9_]{1,20}$/D', $user) || $password === '') {
-            throw new DomainException('Tên đăng nhập hoặc mật khẩu không hợp lệ.');
-        }
-        $dsn = sprintf('mysql:host=%s;port=%d;dbname=%s;charset=utf8mb4',
-            $config['host'], $config['port'], $config['name']);
-        $this->db = new PDO($dsn, $user, $password, [
-            PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC,
-            PDO::ATTR_EMULATE_PREPARES=>false, PDO::MYSQL_ATTR_MULTI_STATEMENTS=>false
-        ]);
-        $this->db->exec("SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci");
-        $me = $this->rows('SELECT * FROM v_Toi')[0] ?? null;
-        if (!$me || $me['TenDangNhap'] !== $user) {
-            throw new DomainException('Tài khoản bị khóa hoặc chưa được gắn hồ sơ.');
-        }
-        $this->me = $me;
-    }
-
-    private function rows(string $sql, array $values=[]): array {
-        $stmt = $this->db->prepare($sql);
-        $stmt->execute($values);
-        try {
-            return $stmt->columnCount() ? $stmt->fetchAll() : [];
-        } finally {
-            $stmt->closeCursor();
-        }
-    }
-
-    public function accounts(): array { return $this->rows('SELECT * FROM v_TaiKhoan ORDER BY TenDangNhap'); }
-    public function classes(): array { return $this->rows('SELECT * FROM v_Lop66 ORDER BY TrangThai,MaLHP'); }
-    public function grades(string $id): array { return $this->rows('SELECT * FROM v_Bang66 WHERE MaLHP=? ORDER BY MaSV',[$id]); }
-    public function mine(): array { return $this->rows('SELECT * FROM v_DiemCaNhan ORDER BY NamBatDau DESC,HocKy DESC,MaLHP'); }
-    public function profiles(string $type): array { return $this->rows('CALL sp_HoSo(?)',[$type]); }
-    public function stats(string $id): array { return $this->rows('CALL sp_ThongKe(?)',[$id])[0] ?? []; }
-
-    public function directory(string $type):array {
-        return $this->rows('SELECT * FROM v_DanhBa66 WHERE Loai=? ORDER BY Ma',[$type]);
-    }
-    public function roster(string $student=''):array {
-        return $this->rows('SELECT * FROM v_DangKy66'.($student!==''?' WHERE MaSV=?':'').' ORDER BY NamBatDau DESC,HocKy DESC,MaLHP',$student!==''?[$student]:[]);
+function query66(string $sql, array $args=[], ?string $user=null, string $database=DATABASE, bool $script=false): array {
+    $exe=__DIR__.'/../../tools/SqlBridge.exe';
+    if (!is_file($exe)) throw new RuntimeException('Hãy chạy ChayWeb.cmd để khởi tạo kết nối.');
+    $proc=proc_open([$exe], [['pipe','r'],['pipe','w'],['pipe','w']], $pipes);
+    if (!$proc) throw new RuntimeException('Không khởi động được kết nối.');
+    $server=SERVER66;
+    $web=PHP_SAPI!=='cli' || $user!==null;
+    $payload=json_encode(compact('web','server','database','sql','user','args','script'),JSON_THROW_ON_ERROR|JSON_UNESCAPED_UNICODE);
+    for($offset=0;$offset<strlen($payload);$offset+=$written){
+        $written=fwrite($pipes[0],substr($payload,$offset));
+        if(!$written) throw new RuntimeException('Không gửi được truy vấn.');
     }
+    fclose($pipes[0]);
+    $result=stream_get_contents($pipes[1]);
+    fclose($pipes[1]);
+    fclose($pipes[2]);
+    proc_close($proc);
+    $out=json_decode($result,true);
+    if(isset($out['rows'])) return $out['rows'];
+    $n=$out['number']??-1;
+    $error=$out['error']??'Không nhận được dữ liệu từ SQL Server.';
+    if(PHP_SAPI==='cli'||($n>=50000 && $n<50200)) throw new RuntimeException($error,$n);
+    throw new RuntimeException(match($n){
+        2627,2601=>'Mã hoặc email đã tồn tại.',
+        547=>'Kiểm tra dữ liệu liên kết và các ràng buộc trước khi lưu.',
+        229,15517=>'Tài khoản chưa được cấp quyền.',
+        245,8114,8115,2628,8152=>'Kiểm tra định dạng và độ dài dữ liệu.',
+        default=>'Không truy cập được SQL Server. Kiểm tra cửa sổ ChayWeb.cmd.'
+    },$n);
+}
 
-    public function save(string $action, array $values): void {
-        $sql = [
-            'account'=>'CALL sp_TaiKhoan(?,?)',
-            'person'=>'CALL sp_HoSo66(?,?,?,?,?,?,?,?,?,?,?)',
-            'contact'=>'CALL sp_LienHe66(?,?,?)',
-            'remove'=>'CALL sp_Xoa66(?,?)',
-            'user'=>'CALL sp_User66(?,?,?,?,?)',
-            'class'=>'CALL sp_Lop66(?,?,?,?,?,?,?,?)',
-            'enroll'=>'CALL sp_Xep66(?,?,?)',
-            'transfer'=>'CALL sp_Chuyen66(?,?,?)',
-            'score'=>'CALL sp_NhapDiem(?,?,?,?)',
-            'review'=>'CALL sp_Duyet(?,?)'
-        ];
-        if (!isset($sql[$action])) throw new DomainException('Thao tác không tồn tại.');
-        $this->rows($sql[$action], $values);
-    }
+function school(string $sql, array $args=[]): array {
+    $user=$_SESSION['user']??'';
+    if(!preg_match('/^q66_[a-z0-9_]{1,36}$/D',$user)) throw new RuntimeException('Phiên không hợp lệ.');
+    return query66($sql,$args,$user);
 }
diff --git a/qldiem66/app/Views/accounts.php b/qldiem66/app/Views/accounts.php
index f858f30..e9ec6f0 100644
--- a/qldiem66/app/Views/accounts.php
+++ b/qldiem66/app/Views/accounts.php
@@ -1,44 +1,25 @@
-<?php if(isset($students)): $a=$assigned; $oldRole=old('role',$a['VaiTro']??'SV','user'); ?>
-<section class="panel"><h2><?=$a?'Sửa tài khoản':'Tạo tài khoản'?></h2>
-<form method="post">
-<?php fields('user',['op'=>$a?'EDIT':'ADD']) ?>
-<div class="formgrid"><label>Tên đăng nhập<input name="login" required minlength="2" maxlength="20" pattern="[a-z0-9_]+" value="<?=e($a?substr($a['TenDangNhap'],4):old('login','','user'))?>" <?=$a?'readonly':''?>></label>
-<label>Vai trò<select name="role" data-role><?php foreach(['SV','GV','TK','GIAOVU','ADMIN'] as $r): ?><option value="<?=$r?>" <?=$oldRole===$r?'selected':''?>><?=e(roleName($r))?></option><?php endforeach ?></select></label>
-<?php foreach(['SV'=>$students,'GV'=>$teachers] as $r=>$opts): $picked=old(strtolower($r),$a['Ma'.$r]??'','user'); ?>
-<label data-ref="<?=$r?>">Hồ sơ <?=e(roleName($r))?><select name="<?=strtolower($r)?>"><option value="">Chọn hồ sơ</option>
-<?php foreach($opts as $p): ?><option value="<?=e($p['Ma'])?>" <?=$picked===$p['Ma']?'selected':''?>><?=e($p['Ma'].' / '.$p['HoTen'])?></option><?php endforeach ?></select></label>
-<?php endforeach ?>
-<label>Mật khẩu <?=$a?'mới':''?><input type="password" name="newpass" autocomplete="new-password" minlength="10" maxlength="128" <?=$a?'':'required'?> placeholder="<?=$a?'Để trống nếu giữ nguyên':'Tối thiểu 10 ký tự'?>"></label>
-</div>
-<p>Mỗi hồ sơ chỉ liên kết với một tài khoản. Khi đổi vai trò, hãy đăng nhập lại. Mật khẩu do bạn tự đặt sẽ không cập nhật vào tệp tài khoản mẫu.</p>
-<div class="row"><button>Lưu tài khoản</button><a href="?tab=accounts">Hủy</a></div></form></section>
-<?php else: require_once dirname(__DIR__).'/Models/Registration.php'; $pending=Registration::pending(); $cred=$_SESSION['approved_cred']??null; ?>
-<?php if(is_array($cred)): ?>
-<section class="panel credbox" role="status"><h2>Thông tin tài khoản vừa duyệt</h2>
-<p>Ghi lại và chuyển riêng cho đúng sinh viên đã xác minh. Thông tin này chỉ bị ẩn khi bạn bấm nút xác nhận bên dưới.</p>
-<dl class="facts"><div><dt>Sinh viên</dt><dd><?=e($cred['id'].' · '.$cred['name'])?></dd></div>
-<div><dt>Tên đăng nhập</dt><dd><code><?=e($cred['login'])?></code></dd></div>
-<div><dt>Mật khẩu tạm</dt><dd><code><?=e($cred['password'])?></code></dd></div></dl>
-<form method="post"><?php fields('dismiss_cred') ?><button class="light">Đã ghi lại, ẩn mật khẩu</button></form></section>
-<?php endif ?>
-<section class="panel"><h2>Đăng ký chờ duyệt (<?=count($pending)?>)</h2>
-<?php if(!$pending): ?><p>Chưa có yêu cầu mới.</p><?php else: ?>
-<p>Đối chiếu hồ sơ và xác minh trực tiếp trước khi duyệt. Chỉ giao mật khẩu cho đúng sinh viên.</p>
-<?php foreach($pending as $key=>$row): ?>
-<form method="post" class="row">
-<?php fields('registration',['request'=>$key]) ?>
-<strong><?=e($row['id'].' · '.$row['name'])?></strong><span><?=e($row['email'])?></span><span>Đăng nhập <?=e($row['login'])?></span>
-<button name="decision" value="approve" data-confirm="Duyệt yêu cầu của <?=e($row['id'])?> và tạo tài khoản <?=e($row['login'])?>?">Duyệt</button><button class="danger" name="decision" value="reject" data-confirm="Từ chối và xóa yêu cầu đăng ký của <?=e($row['id'])?>?">Từ chối</button>
-</form><?php endforeach;endif ?></section>
-<div class="row toolbar"><?php search66('Tìm tên, mã hoặc vai trò…') ?><a class="primary" href="?tab=accounts&amp;new=1">+ Tạo tài khoản</a></div>
-<section class="panel scroll"><table><thead><tr><th>Tài khoản</th><th>Vai trò</th><th>Hồ sơ</th><th>Trạng thái</th><th>Thao tác</th></tr></thead><tbody>
-<?php foreach($accounts as $a): $on=(bool)$a['HoatDong'];$un=$a['TenDangNhap'];$short=substr($un,4); ?>
-<tr data-entry><td><b><?=e($short)?></b></td><td><?=e(roleName($a['VaiTro']))?></td><td><?=e(($a['MaGV']??$a['MaSV']??'').' '.$a['HoTen'])?></td><td><?=badge($on?'ON':'OFF')?></td>
-<td><?php if($un===$me['TenDangNhap']): ?>Đang sử dụng<?php else: ?>
-<div class="row"><a href="?tab=accounts&amp;edit=<?=urlencode($un)?>">Sửa</a>
-<form method="post" data-confirm="Đổi trạng thái <?=e($short)?>?"><?php fields('account',['account'=>$un,'active'=>(int)!$on]) ?>
-<button class="light"><?=$on?'Khóa':'Mở'?></button></form>
-<form method="post" data-confirm="Xóa đăng nhập <?=e($short)?> và quyền MariaDB tương ứng? Hồ sơ học tập vẫn được giữ.">
-<?php fields('user',['op'=>'DELETE','login'=>$short]) ?><button class="danger">Xóa</button></form></div>
-<?php endif ?></td></tr><?php endforeach ?></tbody></table><?php pager66() ?></section>
-<?php endif ?>
+<section class="panel"><h2>Yêu cầu đăng ký (<?=count($requests??[])?>)</h2>
+<?php if(empty($requests)): ?>Chưa có yêu cầu chờ duyệt.<?php else: ?>
+<p>Xác minh người gửi trước khi duyệt. Hệ thống đối chiếu mã sinh viên, họ tên và email với hồ sơ có sẵn.</p>
+<?php foreach($requests as $id=>$r): ?>
+<div class="row"><strong><?=e($r['id'].' · '.$r['full'])?></strong><span><?=e($r['email'].' · '.$r['name'])?></span>
+<?php foreach(['approve'=>'Duyệt','reject'=>'Từ chối'] as $op=>$label): ?>
+<form method="post" data-confirm><?php fields($op); ?><input type="hidden" name="requestId" value="<?=e($id)?>"><button><?=$label?></button></form>
+<?php endforeach ?></div>
+<?php endforeach;endif ?></section>
+<details class="panel"><summary>+ Thêm tài khoản</summary>
+<form method="post" class="grid"><?php fields('add'); ?>
+<label>Tên đăng nhập<input name="TenDangNhap" required maxlength="40" placeholder="Ví dụ sv04"></label>
+<label>Vai trò<select name="VaiTro" id="role-select"><option value="SV">Sinh viên</option><option value="GV">Giảng viên</option><option value="GIAOVU">Giáo vụ</option></select></label>
+<?php foreach(['MaSV'=>'Sinh viên','MaGV'=>'Giảng viên'] as $key=>$name): ?>
+<label data-link="<?=$key?>"><?=$name?><select name="<?=$key?>"><option value="">Chọn hồ sơ chưa có tài khoản</option>
+<?php foreach($choices[$key]??[] as $code=>$full): ?><option value="<?=e($code)?>"><?=e("$code · $full")?></option><?php endforeach ?></select></label>
+<?php endforeach; require __DIR__.'/password.php'; ?>
+<button>Tạo tài khoản</button></form></details>
+<?php foreach($rows as $account): if($account['TenDangNhap']===($_GET['change']??null) && ($account['VaiTro']??'')!=='ADMIN'): ?>
+<section class="panel"><h2>Sửa tài khoản <?=e($account['TenDangNhap'])?></h2>
+<p>Đổi mật khẩu sẽ yêu cầu người dùng đăng nhập lại. Mã hồ sơ và vai trò được giữ nguyên.</p>
+<form class="grid" method="post" action="?tab=accounts"><?php fields('edit'); ?>
+<input type="hidden" name="TenDangNhap" value="<?=e($account['TenDangNhap'])?>">
+<?php require __DIR__.'/password.php'; ?><button>Lưu mật khẩu</button><a href="?tab=accounts">Hủy</a></form></section>
+<?php endif;endforeach ?>
diff --git a/qldiem66/app/Views/classes.php b/qldiem66/app/Views/classes.php
deleted file mode 100644
index a8d2f3a..0000000
--- a/qldiem66/app/Views/classes.php
+++ /dev/null
@@ -1,14 +0,0 @@
-<?php if(in_array($role,['ADMIN','GIAOVU'],true)) require __DIR__.'/classform.php'; ?>
-<div class="row spread">
-<p><?=count($classes)?> lớp <?=$role==='TK'?'đang chờ duyệt hoặc đã công bố':'trong danh sách'?></p>
-<label class="search"><input type="search" placeholder="Tìm lớp, môn, giảng viên…" data-search aria-label="Tìm lớp"></label></div>
-<div class="cards">
-<?php foreach($classes as $c): ?>
-<a class="panel course" href="?tab=classes&amp;id=<?=urlencode($c['MaLHP'])?>" data-course>
- <div class="row spread"><b><?=e($c['MaLHP'])?></b><?=badge($c['TrangThai'])?></div>
- <h2><?=e($c['TenMon'])?></h2>
- <p><?=e($c['MaGV'].' / '.$c['GiangVien'])?></p>
- <div class="row spread foot"><span>HK <?=e($c['HocKy'].' · '.$c['NamBatDau'])?></span><b><?=e($c['SiSo'].'/'.$c['SiSoToiDa'])?> SV</b></div>
-</a><?php endforeach ?>
-</div>
-<p data-empty <?=$classes?'hidden':''?>>Không tìm thấy lớp phù hợp.</p>
diff --git a/qldiem66/app/Views/classform.php b/qldiem66/app/Views/classform.php
deleted file mode 100644
index 5f57287..0000000
--- a/qldiem66/app/Views/classform.php
+++ /dev/null
@@ -1,15 +0,0 @@
-<?php $edit=(bool)$current; $fixed=$edit&&(int)$current['SiSo']>0; $pickedTeacher=old('teacher',$current['MaGV']??'','class'); ?>
-<details class="panel"<?=old('action','','class')==='class'?' open':''?>>
-<summary><?=$edit?'Sửa thông tin lớp':'Mở lớp học phần mới'?></summary>
-<form method="post" class="grid">
-<?php fields('class',['edit'=>(int)$edit]) ?>
-<label>Mã lớp<input required maxlength="15" name="class" value="<?=e($edit?$current['MaLHP']:old('class','','class'))?>" <?=$edit?'readonly':''?>></label>
-<label>Mã môn<input required maxlength="15" name="subject" value="<?=e($fixed?$current['MaMon']:old('subject',$current['MaMon']??'','class'))?>" <?=$fixed?'readonly':''?>></label>
-<label>Tên môn<input required maxlength="100" name="title" value="<?=e($fixed?$current['TenMon']:old('title',$current['TenMon']??'','class'))?>" <?=$fixed?'readonly':''?>></label>
-<label>Giảng viên<select name="teacher" required><?php foreach($teachers as $t): ?>
-<option value="<?=e($t['MaGV'])?>" <?=$pickedTeacher===$t['MaGV']?'selected':''?>><?=e($t['MaGV'].' / '.$t['HoTen'])?></option><?php endforeach ?></select></label>
-<label>Học kỳ<input type="number" min="1" max="3" name="term" value="<?=e($fixed?$current['HocKy']:old('term',$current['HocKy']??1,'class'))?>" required <?=$fixed?'readonly':''?>></label>
-<label>Năm bắt đầu<input type="number" min="2000" max="2100" name="year" value="<?=e($fixed?$current['NamBatDau']:old('year',$current['NamBatDau']??date('Y'),'class'))?>" required <?=$fixed?'readonly':''?>></label>
-<label>Sĩ số tối đa<input type="number" min="1" max="500" name="max" value="<?=e(old('max',$current['SiSoToiDa']??40,'class'))?>" required></label>
-<button><?=$edit?'Cập nhật lớp':'Tạo lớp'?></button>
-</form></details>
diff --git a/qldiem66/app/Views/contact.php b/qldiem66/app/Views/contact.php
deleted file mode 100644
index 6d71774..0000000
--- a/qldiem66/app/Views/contact.php
+++ /dev/null
@@ -1,4 +0,0 @@
-<?php $oldAction=($mine??false)?'contact':$tab; ?>
-<label>Email<input name="email" type="email" maxlength="150" required value="<?=e(old('email',$item['Email']??'',$oldAction))?>"></label>
-<label>Điện thoại<input type="tel" name="phone" maxlength="20" value="<?=e(old('phone',$item['DienThoai']??'',$oldAction))?>"></label>
-<?php if($sv): ?><label>Địa chỉ<input name="address" maxlength="200" value="<?=e(old('address',$item['DiaChi']??'',$oldAction))?>"></label><?php endif ?>
diff --git a/qldiem66/app/Views/dashboard.php b/qldiem66/app/Views/dashboard.php
new file mode 100644
index 0000000..efe5b11
--- /dev/null
+++ b/qldiem66/app/Views/dashboard.php
@@ -0,0 +1,90 @@
+<?php
+$labels=[
+ 'MaSV'=>'Mã SV','HoTen'=>'Họ tên','MaGV'=>'Mã GV','MaLHP'=>'Mã lớp HP','MaMon'=>'Mã môn','TenMon'=>'Tên môn',
+ 'HocKy'=>'Học kỳ','NamHoc'=>'Năm học','SiSoToiDa'=>'Sĩ số tối đa','SiSo'=>'Sĩ số','ChoTrong'=>'Chỗ trống',
+ 'NgaySinh'=>'Ngày sinh','GioiTinh'=>'Giới tính','DiaChi'=>'Địa chỉ','MaLopHC'=>'Mã lớp HC','TenLopHC'=>'Lớp hành chính',
+ 'KhoaHoc'=>'Khóa học','MaCN'=>'Mã ngành','TenCN'=>'Chuyên ngành','BoMon'=>'Bộ môn','SoLop'=>'Số lớp',
+ 'SoTinChi'=>'Tín chỉ','TenGiangVien'=>'Giảng viên','DienThoai'=>'Điện thoại','TenDangNhap'=>'Tài khoản','VaiTro'=>'Vai trò',
+ 'HoatDong'=>'Trạng thái','DiemQT'=>'Điểm QT','DiemThi'=>'Điểm thi','DiemTK'=>'Tổng kết','KetQua'=>'Kết quả',
+ 'DuDiem'=>'Đủ điểm','SoDat'=>'Đạt','ChuaDat'=>'Chưa đạt','TyLeDat'=>'Tỷ lệ đạt (%)','TrungBinh'=>'Trung bình','MaDen'=>'Lớp đích'
+];
+$input=function($key,$row=[],$locked=false) use($labels,$choices){
+    $v=$row[$key]??'';
+    $required=in_array($key,['NgaySinh','GioiTinh','DienThoai','DiaChi','BoMon','DiemQT','DiemThi'])?'':'required';
+    echo '<label>'.e($labels[$key]??$key);
+    if(isset($choices[$key])){
+        echo '<select name="'.$key.'" required><option value="">Chọn…</option>';
+        foreach($choices[$key] as $id=>$name) echo '<option value="'.e($id).'" '.((string)$id===(string)$v?'selected':'').'>'.e("$id · $name").'</option>';
+        echo '</select>';
+    }else{
+        $type=match($key){
+            'Email'=>'email','NgaySinh'=>'date','HocKy','NamHoc','SoTinChi','SiSoToiDa','DiemQT','DiemThi'=>'number',default=>'text'
+        };
+        $extra=$type==='number'?(str_starts_with($key,'Diem')?'min="0" max="10" step="0.01"':'min="1"'):'';
+        echo '<input name="'.$key.'" type="'.$type.'" value="'.e($v).'" '.$extra.' '.$required.($locked?' readonly':'').'>';
+    }
+    echo '</label>';
+};
+if($tab==='home'): ?>
+<section class="panel"><h2>Xin chào, <?=e($me['HoTen']??$me['TenDangNhap'])?></h2>
+<p><?=e(match($role){
+ 'ADMIN'=>'Quản lý tài khoản, hồ sơ và danh mục đào tạo.',
+ 'GIAOVU'=>'Cập nhật hồ sơ, tổ chức lớp học phần và theo dõi sĩ số.',
+ 'GV'=>'Xem lớp phụ trách, cập nhật điểm và thống kê kết quả.',
+ 'SV'=>'Tra cứu lớp đã đăng ký, điểm từng môn và thông tin cá nhân.'
+})?></p></section>
+<div class="cards"><?php foreach(array_slice($nav,1) as $key=>$name): ?>
+<a class="panel row spread" href="?tab=<?=$key?>"><strong><?=e($name)?></strong><span>→</span></a>
+<?php endforeach ?></div>
+<?php return; endif;
+$edit=editor($role,$tab);
+if($tab==='accounts') require __DIR__.'/accounts.php';
+if($edit):
+    $keys=explode(' ',$edit[1]);
+    $pk=$keys[0];
+    $record=[];
+    foreach($rows as $row) if($row[$pk]===($_GET['edit']??null)) $record=$row;
+?>
+<details class="panel" <?=$record?'open':''?>><summary><?=$record?'Chỉnh sửa · '.e($record[$pk]):'+ Thêm mới'?></summary>
+<form method="post" class="grid"><?php fields($record?'SUA':'THEM');
+foreach($keys as $key) $input($key,$record,$record && $key===$pk); ?>
+<button>Lưu</button><?php if($record): ?><a href="?tab=<?=$tab?>">Hủy sửa</a><?php endif ?></form></details>
+<?php elseif($tab==='enroll'): ?>
+<section class="panel"><p>Chỉ chuyển hoặc rút khi chưa có điểm. Lớp đích phải cùng môn, học kỳ và năm học.</p>
+<?php foreach(['add'=>'Xếp vào lớp','move'=>'Chuyển lớp','remove'=>'Rút khỏi lớp'] as $op=>$label): ?>
+<form class="grid" method="post" <?=$op==='remove'?'data-confirm':''?>><?php fields($op);$input('MaSV');$input('MaLHP');if($op==='move') $input('MaDen'); ?>
+<button><?=$label?></button></form><?php endforeach ?></section>
+<?php elseif($tab==='profile' && $rows): ?>
+<form method="post" class="panel grid"><?php fields('contact');$input('Email',$rows[0]);$input('DienThoai',$rows[0]);?><button>Lưu liên hệ</button></form>
+<?php elseif($tab==='grades'): ?><p>Để trống cột chưa có điểm. Mỗi lần lưu áp dụng cho một sinh viên trong một lớp.</p>
+<?php endif; ?>
+<section class="panel">
+<?php if(!$rows): ?>Chưa có dữ liệu.
+<?php else:
+$cols=array_keys($rows[0]);
+if($tab==='grades') $cols=array_diff($cols,['DiemQT','DiemThi']);
+$actions=$edit||in_array($tab,['accounts','grades']);
+?>
+<div class="row spread"><strong id="count"><?=count($rows)?> bản ghi</strong><input type="search" placeholder="Tìm trong bảng…" aria-label="Tìm trong bảng" id="search"></div>
+<div class="scroll"><table><thead><tr><?php if($actions): ?><th>Thao tác</th><?php endif ?>
+<?php foreach($cols as $key): ?><th><?=e($labels[$key]??$key)?></th><?php endforeach ?></tr></thead>
+<tbody><?php foreach($rows as $row): ?><tr>
+<?php if($actions): ?><td>
+<?php if($edit): ?>
+<a href="?tab=<?=$tab?>&amp;edit=<?=rawurlencode($row[$pk])?>">Sửa</a>
+<form method="post" data-confirm><?php fields('XOA');?><input type="hidden" name="<?=$pk?>" value="<?=e($row[$pk])?>"><button class="light">Xóa</button></form>
+<?php elseif($tab==='accounts' && $row['TenDangNhap']!==$me['TenDangNhap']): ?>
+<form method="post" data-confirm><?php fields('toggle');?><input type="hidden" name="TenDangNhap" value="<?=e($row['TenDangNhap'])?>">
+<input type="hidden" name="HoatDong" value="<?=$row['HoatDong']?0:1?>"><button><?=$row['HoatDong']?'Khóa':'Mở khóa'?></button></form>
+<?php if(($row['VaiTro']??'')!=='ADMIN'): ?>
+<a href="?tab=accounts&amp;change=<?=rawurlencode($row['TenDangNhap'])?>">Sửa</a>
+<form method="post" data-confirm><?php fields('delete');?><input type="hidden" name="TenDangNhap" value="<?=e($row['TenDangNhap'])?>"><button class="light">Xóa tài khoản</button></form>
+<?php endif ?>
+<?php elseif($tab==='grades'): ?>
+<form method="post"><?php fields('grade');foreach(['MaSV','MaLHP'] as $key): ?><input type="hidden" name="<?=$key?>" value="<?=e($row[$key])?>"><?php endforeach ?>
+<div class="row end"><?php $input('DiemQT',$row);$input('DiemThi',$row);?><button>Lưu</button><button type="submit" class="light" data-clear>Xóa điểm</button></div></form>
+<?php endif ?></td><?php endif ?>
+<?php foreach($cols as $key): ?><td><?=e(match($key){
+    'HoatDong'=>$row[$key]?'Hoạt động':'Đã khóa','VaiTro'=>roleName($row[$key]),default=>$row[$key]??'—'
+})?></td><?php endforeach ?></tr><?php endforeach ?></tbody></table></div>
+<?php endif ?></section>
diff --git a/qldiem66/app/Views/detail.php b/qldiem66/app/Views/detail.php
deleted file mode 100644
index c8991b1..0000000
--- a/qldiem66/app/Views/detail.php
+++ /dev/null
@@ -1,61 +0,0 @@
-<?php
-$id=$current['MaLHP']; $state=$current['TrangThai']; $open=$state==='MO';
-$roster=in_array($role,['ADMIN','GIAOVU'],true); $grading=$role==='GV' && $open;
-?>
-<div class="row spread"><a href="?tab=classes">← <?=e($nav['classes']??'Danh sách lớp')?></a><?=badge($state)?></div>
-<p><?=e($id.' / '.$current['GiangVien'].' / HK '.$current['HocKy'].' năm '.$current['NamBatDau'])?> &nbsp; · &nbsp; <?=count($grades)?>/<?=e($current['SiSoToiDa'])?> sinh viên</p>
-<?php if($roster && $open): ?>
-<?php require __DIR__.'/classform.php'; if(!$grades)actionRemove('LHP',$id); ?>
-<?php $chosen=array_column($grades,'MaSV'); ?>
-<section class="panel"><form method="post" class="row end">
-<?php fields('enroll',['class'=>$id,'op'=>'THEM']) ?>
-<label>Thêm sinh viên<select name="student" required><option value="">Chọn hồ sơ</option>
-<?php foreach($students as $s): if (in_array($s['MaSV'],$chosen,true)) continue; ?>
-<option value="<?=e($s['MaSV'])?>"><?=e($s['MaSV'].' / '.$s['HoTen'])?></option>
-<?php endforeach ?></select></label><button>Xếp lớp</button></form></section>
-<?php endif ?>
-<?php if(!empty($stats)): ?>
-<div class="panel result"><b><?=point($stats['TyLe'])?>% đạt</b> &nbsp; <?=e($stats['Dat'].'/'.$stats['SiSo'])?> sinh viên đạt từ 5 điểm.</div>
-<?php endif ?>
-<?php if(!$roster): ?>
-<p>Điểm trống là chưa chấm. Điểm 0 được tính bình thường. <?=$grading?'Lưu từng dòng trước khi gửi duyệt.':''?></p>
-<?php endif ?>
-<section class="panel scroll"><table>
-<thead><tr><th>Sinh viên</th><th>Lớp</th>
-<?php if(!$roster): ?><th>Quá trình</th><th>Thi</th><th>Tổng kết</th><?php if($grading): ?><th>Lưu</th><?php endif ?>
-<?php elseif($open): ?><th>Chuyển lớp</th><th>Rút</th><?php endif ?></tr></thead>
-<tbody>
-<?php foreach($grades as $i=>$g): $sv=$g['MaSV']; $form='score'.$i; ?>
-<tr><td><?php if($role!=='GV'): ?><a href="?tab=student&amp;view=<?=urlencode($sv)?>"><?=e($g['HoTen'])?></a><?php else: ?><b><?=e($g['HoTen'])?></b><?php endif ?><small><?=e($sv)?></small></td><td><?=e($g['LopHanhChinh'])?></td>
-<?php if($roster && $open): ?>
-<td><form method="post" class="row" data-confirm="Chuyển sinh viên sang lớp đã chọn?">
-<?php fields('transfer',['student'=>$sv,'class'=>$id]) ?>
-<select required name="target" aria-label="Lớp đích của <?=e($sv)?>"><option value="">Lớp đích</option>
-<?php foreach($classes as $c):
- if ($c['MaLHP']===$id || $c['MaMon']!==$current['MaMon'] || $c['HocKy']!=$current['HocKy']
- || $c['NamBatDau']!=$current['NamBatDau'] || $c['TrangThai']!=='MO') continue; ?>
-<option value="<?=e($c['MaLHP'])?>"><?=e($c['MaLHP'].' ('.$c['SiSo'].'/'.$c['SiSoToiDa'].')')?></option>
-<?php endforeach ?></select>
-<button class="light">Chuyển</button></form></td>
-<td><form method="post" data-confirm="Rút sinh viên khỏi lớp?">
-<?php fields('enroll',['class'=>$id,'student'=>$sv,'op'=>'RUT']) ?><button class="danger">Rút</button></form></td>
-<?php elseif(!$roster): ?>
-<?php foreach(['qt'=>'DiemQT','exam'=>'DiemThi'] as $name=>$col): $label=($name==='qt'?'Điểm quá trình':'Điểm thi').' của '.$sv; ?>
-<td><?php if($grading): ?><input class="score" form="<?=$form?>" aria-label="<?=e($label)?>" name="<?=$name?>" type="text" inputmode="decimal" maxlength="8" placeholder="—" value="<?=e(oldScore($id,$sv,$name,$g[$col]))?>">
-<?php else: ?><?=point($g[$col])?><?php endif ?></td><?php endforeach ?>
-<td><b><?=point($g['DiemTK'])?></b></td>
-<?php if($grading): ?><td><form id="<?=$form?>" method="post">
-<?php fields('score',['class'=>$id,'student'=>$sv]) ?><button>Lưu</button></form>
-<?php if($g['DiemQT']!==null||$g['DiemThi']!==null): ?><form method="post" data-confirm="Xóa cả hai điểm của <?=e($sv)?> và giữ sinh viên trong lớp?">
-<?php fields('erase',['class'=>$id,'student'=>$sv]) ?><button class="danger">Xóa điểm</button></form><?php endif ?></td><?php endif ?>
-<?php endif ?></tr>
-<?php endforeach ?>
-</tbody></table>
-<?php if(!$grades): ?><p>Lớp chưa có sinh viên.</p><?php endif ?>
-</section>
-<?php if($grading || ($role==='TK' && $state==='CHO_DUYET')): ?>
-<form method="post" class="row">
-<?php fields('review',['class'=>$id]) ?>
-<?php if($grading): ?><button name="op" value="GUI" data-confirm="Gửi bảng điểm lớp <?=e($id)?> lên trưởng khoa duyệt? Sau khi gửi bạn chưa thể sửa điểm cho tới khi được trả lại.">Gửi trưởng khoa duyệt</button>
-<?php else: ?><button name="op" value="CONG_BO" data-confirm="Công bố điểm lớp <?=e($id)?>? Sau khi công bố không thể sửa điểm.">Công bố điểm</button><button class="light" name="op" value="TRA" data-confirm="Trả bảng điểm lớp <?=e($id)?> về cho giảng viên sửa?">Trả lại để sửa</button><?php endif ?>
-</form><?php endif ?>
diff --git a/qldiem66/app/Views/directory.php b/qldiem66/app/Views/directory.php
deleted file mode 100644
index f57bf0a..0000000
--- a/qldiem66/app/Views/directory.php
+++ /dev/null
@@ -1,40 +0,0 @@
-<?php $type=$sv?'sinh viên':'giảng viên';$group=$sv?'Lớp hành chính':'Bộ môn';$key=$sv?'SV':'GV';$mine=$tab==='mine'; ?>
-<?php if($mode==='list'): ?>
-<div class="row toolbar">
-<?php search66('Tìm theo mã, tên, email…') ?>
-<select data-group aria-label="<?=e($group)?>"><option value="">Tất cả <?=e(mb_strtolower($group))?></option>
-<?php $groups=array_unique(array_filter(array_column($people,'Nhom'))); sort($groups); foreach($groups as $gr): ?><option><?=e($gr)?></option><?php endforeach ?></select>
-<?php if($staff): ?><a class="primary" href="?tab=<?=$tab?>&amp;new=1">+ Thêm <?=$type?></a><?php endif ?></div>
-<section class="panel scroll"><table><thead><tr><th>Mã <?=$key?></th><th>Họ tên</th><th><?=e($group)?></th><th>Liên hệ</th><th>Thao tác</th></tr></thead><tbody>
-<?php foreach($people as $p): $u='?tab='.$tab.'&amp;';$id=urlencode($p['Ma']); ?>
-<tr data-entry data-group-name="<?=e($p['Nhom'])?>"><td><?=e($p['Ma'])?></td><td><a href="<?=$u?>view=<?=$id?>"><?=e($p['HoTen'])?></a><?php if($p['Nganh']): ?><small><?=e($p['Nganh'])?></small><?php endif ?></td><td><?=e($p['Nhom']?:'—')?></td>
-<td><?=e($p['Email'])?><small><?=e($p['DienThoai'])?></small></td><td><div class="row"><a href="<?=$u?>view=<?=$id?>">Xem</a>
-<?php if($staff): ?><a href="<?=$u?>edit=<?=$id?>">Sửa</a><?php actionRemove($key,$p['Ma']);endif ?></div></td></tr>
-<?php endforeach ?></tbody></table><?php pager66() ?></section>
-<?php elseif($mode==='new'||$mode==='edit'): ?>
-<section class="panel"><h2><?=$item?'Chỉnh sửa':'Thêm'?> <?=$type?></h2>
-<form method="post"><?php fields($tab,['edit'=>(int)(bool)$item]) ?>
-<div class="formgrid">
-<label>Mã <?=$key?><input name="id" maxlength="15" required pattern="[A-Za-z0-9_]+" value="<?=e($item?$item['Ma']:old('id','',$tab))?>" <?=$item?'readonly':''?>></label>
-<label>Họ và tên<input name="name" required maxlength="100" value="<?=e(old('name',$item['HoTen']??'',$tab))?>"></label>
-<label><?=e($group)?><input name="group" required maxlength="<?=$sv?20:100?>" value="<?=e(old('group',$item['Nhom']??'',$tab))?>"></label>
-<?php if($sv): $oldGender=old('gender',$item['GioiTinh']??'',$tab); ?>
-<label>Ngành học<input name="major" maxlength="100" value="<?=e(old('major',$item['Nganh']??'',$tab))?>"></label>
-<label>Ngày sinh<input type="date" name="birthday" max="<?=date('Y-m-d')?>" value="<?=e(old('birthday',$item['NgaySinh']??'',$tab))?>"></label>
-<label>Giới tính<select name="gender"><?php foreach(['','Nam','Nữ','Khác'] as $opt): ?><option value="<?=e($opt)?>" <?=$oldGender===$opt?'selected':''?>><?=e($opt?:'Chưa chọn')?></option><?php endforeach ?></select></label>
-<?php endif ?>
-<?php require __DIR__.'/contact.php'; ?></div>
-<div class="row"><button>Lưu hồ sơ</button><a href="?tab=<?=$tab?>">Hủy</a></div>
-</form></section>
-<?php elseif($item): ?>
-<section class="panel"><div class="row spread"><h2><?=e($item['HoTen'])?></h2>
-<?php if(!$mine): ?><div class="row"><a href="?tab=<?=$tab?>">Danh sách</a>
-<?php if($staff): ?><a class="primary" href="?tab=<?=$tab?>&amp;edit=<?=urlencode($item['Ma'])?>">Chỉnh sửa</a><?php endif ?></div><?php endif ?></div>
-<dl class="facts"><?php $labels=['Ma'=>'Mã '.$key,'Nhom'=>$group,'Email'=>'Email','DienThoai'=>'Điện thoại'];
-if($sv) $labels+=['Nganh'=>'Ngành học','NgaySinh'=>'Ngày sinh','GioiTinh'=>'Giới tính','DiaChi'=>'Địa chỉ'];
-foreach($labels as $field=>$label): ?><div><dt><?=e($label)?></dt><dd><?=e($item[$field]?:'Chưa cập nhật')?></dd></div><?php endforeach ?></dl></section>
-<?php if($mine): ?><details class="panel"><summary>Cập nhật thông tin liên hệ</summary>
-<form method="post"><?php fields('contact') ?><div class="formgrid"><?php require __DIR__.'/contact.php'; ?></div><button>Lưu liên hệ</button></form></details><?php endif ?>
-<h2><?=$sv?'Các lớp đang học và đã học':'Lớp phụ trách'?></h2>
-<?php $registrations=$links;require __DIR__.'/roster.php'; ?>
-<?php else: ?><p>Chưa có hồ sơ liên kết.</p><?php endif ?>
diff --git a/qldiem66/app/Views/error.php b/qldiem66/app/Views/error.php
new file mode 100644
index 0000000..5f55844
--- /dev/null
+++ b/qldiem66/app/Views/error.php
@@ -0,0 +1 @@
+<p class="panel"><a href="index.php">Về trang tổng quan</a></p>
diff --git a/qldiem66/app/Views/home.php b/qldiem66/app/Views/home.php
deleted file mode 100644
index 2dc2375..0000000
--- a/qldiem66/app/Views/home.php
+++ /dev/null
@@ -1,20 +0,0 @@
-<?php
-if($role==='SV'){
- $cards=['roster'=>count($registrations),'personal'=>count($grades),'mine'=>$me['MaSV']];
-}else{
- $waiting=count(array_filter($classes,fn($l)=>$l['TrangThai']==='CHO_DUYET'));
- $cards=isset($studentCount)?['student'=>$studentCount,'teacher'=>$teacherCount]:[];
- $cards['classes']=$role==='TK'?$waiting:count($classes);
- if(isset($accountCount))$cards['accounts']=$accountCount;
- if($role==='TK')$cards['report']=count($classes)-$waiting;
-}
-?>
-<div class="row spread"><p>Xin chào, <b><?=e($me['HoTen'])?></b></p>
-<?php if(in_array($role,['ADMIN','GIAOVU'],true)): ?><a class="primary" href="?tab=student&amp;new=1">+ Thêm sinh viên</a><?php endif ?></div>
-<div class="numbers"><?php foreach($cards as $key=>$val): ?><a class="panel" href="?tab=<?=$key?>"><span><?=e($key==='report'?'Đã công bố':($key==='classes'&&$role==='TK'?'Chờ duyệt':$nav[$key]))?></span><strong><?=e($val)?></strong></a><?php endforeach ?></div>
-<?php if($role==='SV'): ?><h2>Kết quả đã công bố</h2><?php require __DIR__.'/personal.php';else: ?>
-<div class="row spread"><h2><?=$role==='TK'?'Bảng điểm chờ duyệt':'Danh sách lớp học phần'?></h2><a href="?tab=classes">Xem tất cả →</a></div>
-<?php $list=array_slice(array_filter($classes,fn($c)=>$role!=='TK'||$c['TrangThai']==='CHO_DUYET'),0,6); ?>
-<section class="panel scroll"><table><thead><tr><th>Mã lớp</th><th>Học phần</th><th>Giảng viên</th><th>Sĩ số</th><th>Trạng thái</th></tr></thead><tbody>
-<?php foreach($list as $l): ?><tr><td><a href="?tab=classes&amp;id=<?=urlencode($l['MaLHP'])?>"><?=e($l['MaLHP'])?></a></td><td><?=e($l['TenMon'])?></td><td><?=e($l['GiangVien'])?></td><td><?=e($l['SiSo'].'/'.$l['SiSoToiDa'])?></td><td><?=badge($l['TrangThai'])?></td></tr><?php endforeach ?></tbody></table>
-<?php if(!$list): ?><p>Chưa có lớp cần xử lý.</p><?php endif ?></section><?php endif ?>
diff --git a/qldiem66/app/Views/layout.php b/qldiem66/app/Views/layout.php
index c937267..291ebf4 100644
--- a/qldiem66/app/Views/layout.php
+++ b/qldiem66/app/Views/layout.php
@@ -1,11 +1,11 @@
 <!doctype html><html lang="vi"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
 <title><?=e($title)?> · Quản lý sinh viên</title><link rel="stylesheet" href="<?=e(PUBLIC_URL)?>style.css?v=3"><script src="<?=e(PUBLIC_URL)?>app.js?v=3" defer></script></head>
 <body class="<?=$me?'portal':'signin'?>">
-<?php if($me): $tab=$tab??'home';$nav=$nav??menus66($role); ?>
+<?php if($me): $tab=$tab??'home';$nav=$nav??menus($role); ?>
 <aside><a class="brand" href="<?=e(PUBLIC_URL)?>index.php"><span>66</span> Học vụ</a>
 <div class="caption">Quản lý sinh viên</div>
 <nav><?php foreach($nav as $key=>$label): ?><a class="<?=$key===$tab?'active':''?>" href="?tab=<?=$key?>"<?=$key===$tab?' aria-current="page"':''?>><?=e($label)?></a><?php endforeach ?></nav>
-<div class="identity"><small><?=e(roleName($role))?></small><strong><?=e($me['HoTen'])?></strong>
+<div class="identity"><small><?=e(roleName($role))?></small><strong><?=e($me['HoTen']??$me['TenDangNhap'])?></strong>
 <form method="post"><?php fields('logout') ?><button class="ghost">Đăng xuất</button></form></div></aside>
 <?php endif ?>
 <main class="wrap">
diff --git a/qldiem66/app/Views/login.php b/qldiem66/app/Views/login.php
index 9d56ded..44ca260 100644
--- a/qldiem66/app/Views/login.php
+++ b/qldiem66/app/Views/login.php
@@ -9,12 +9,12 @@
  <form method="post" class="loginform">
   <?php fields('login') ?>
   <h2>Đăng nhập</h2><p>Dùng tài khoản được cấp khi cài đặt.</p>
-  <label>Tên tài khoản<input name="user" placeholder="Ví dụ: gv01" value="<?=e(old('user','','login'))?>" required maxlength="24" autocomplete="username" autofocus></label>
+  <label>Tên tài khoản<input name="user" placeholder="Ví dụ: q66_gv01" value="<?=e(old('user','','login'))?>" required maxlength="40" autocomplete="username" autofocus></label>
   <label>Mật khẩu<input name="password" required type="password" autocomplete="current-password" maxlength="150"></label>
   <button>Vào hệ thống</button>
-  <a href="?register=1">Chưa có tài khoản? Đăng ký sinh viên</a>
+  <a href="?register=1">Đăng ký tài khoản sinh viên</a>
   <small>Tài khoản mẫu</small>
-  <div class="row"><?php foreach(['admin','giaovu','gv01','gv02','tk','sv01','sv02','sv03'] as $u): ?>
+  <div class="row"><?php foreach(['admin','giaovu','gv01','gv02','sv01','sv02','sv03'] as $u): ?>
     <button type="button" class="tag" data-user="<?=$u?>"><?=$u?></button>
   <?php endforeach ?></div>
  </form>
diff --git a/qldiem66/app/Views/password.php b/qldiem66/app/Views/password.php
new file mode 100644
index 0000000..47a5b2a
--- /dev/null
+++ b/qldiem66/app/Views/password.php
@@ -0,0 +1,2 @@
+<label>Mật khẩu mới<input type="password" name="newPassword" autocomplete="new-password" required minlength="8" maxlength="72"></label>
+<label>Nhập lại mật khẩu<input type="password" name="repeatPassword" autocomplete="new-password" required minlength="8" maxlength="72"></label>
diff --git a/qldiem66/app/Views/personal.php b/qldiem66/app/Views/personal.php
deleted file mode 100644
index e04710c..0000000
--- a/qldiem66/app/Views/personal.php
+++ /dev/null
@@ -1,10 +0,0 @@
-<p><?=e($me['MaSV'])?> / <?=e($me['HoTen'])?>. Chỉ hiển thị kết quả đã công bố.</p>
-<?php if(!$grades): ?><section class="panel">Bạn chưa có điểm đã công bố.</section><?php else: ?>
-<section class="panel scroll"><table><thead><tr><th>Học phần</th><th>Học kỳ</th><th>Quá trình</th><th>Thi</th><th>Tổng kết</th><th>Kết quả</th></tr></thead><tbody>
-<?php foreach($grades as $g): ?><tr>
-<td><b><?=e($g['TenMon'])?></b><small><?=e($g['MaLHP'].' / '.$g['GiangVien'])?></small></td>
-<td><?=e($g['HocKy'].' / '.$g['NamBatDau'])?></td>
-<td><?=point($g['DiemQT'])?></td><td><?=point($g['DiemThi'])?></td><td><b><?=point($g['DiemTK'])?></b></td>
-<td><span class="badge <?=$g['DiemTK']>=5?'ON':'OFF'?>"><?=e($g['KetQua'])?></span></td>
-</tr><?php endforeach ?></tbody></table></section>
-<?php endif ?>
diff --git a/qldiem66/app/Views/profiles.php b/qldiem66/app/Views/profiles.php
deleted file mode 100644
index b62c650..0000000
--- a/qldiem66/app/Views/profiles.php
+++ /dev/null
@@ -1,19 +0,0 @@
-<?php
-$key=$sv?'MaSV':'MaGV'; $editing=null;
-foreach($profiles as $p) if ($p[$key]===($_GET['edit']??'')) $editing=$p;
-?>
-<section class="panel">
-<h2><?=$editing?'Cập nhật hồ sơ':'Thêm hồ sơ'?></h2>
-<form method="post" class="grid">
-<?php fields($tab,['edit'=>(int)(bool)$editing]) ?>
-<label>Mã <?=$sv?'sinh viên':'giảng viên'?><input name="id" maxlength="15" pattern="[a-zA-Z0-9_]+" required value="<?=e($editing[$key]??'')?>" <?=$editing?'readonly':''?>></label>
-<label>Họ và tên<input name="name" maxlength="100" required value="<?=e($editing['HoTen']??'')?>"></label>
-<?php if($sv): ?><label>Lớp hành chính<input name="group" required maxlength="20" value="<?=e($editing['LopHanhChinh']??'')?>"></label><?php endif ?>
-<label>Email<input name="email" type="email" maxlength="150" required value="<?=e($editing['Email']??'')?>"></label>
-<div class="row"><button>Lưu hồ sơ</button><?php if($editing): ?><a href="?tab=<?=$tab?>">Hủy</a><?php endif ?></div>
-</form>
-</section>
-<section class="panel scroll"><table><thead><tr><th>Mã</th><th>Họ tên</th><?php if($sv): ?><th>Lớp</th><?php endif ?><th>Email</th><th>Sửa</th></tr></thead>
-<tbody><?php foreach($profiles as $p): ?><tr><td><?=e($p[$key])?></td><td><?=e($p['HoTen'])?></td>
-<?php if($sv): ?><td><?=e($p['LopHanhChinh'])?></td><?php endif ?><td><?=e($p['Email'])?></td>
-<td><a href="?tab=<?=$tab?>&amp;edit=<?=urlencode($p[$key])?>">Chỉnh sửa</a></td></tr><?php endforeach ?></tbody></table></section>
diff --git a/qldiem66/app/Views/register.php b/qldiem66/app/Views/register.php
index 08ffb60..360141e 100644
--- a/qldiem66/app/Views/register.php
+++ b/qldiem66/app/Views/register.php
@@ -1,12 +1,9 @@
-<section class="login">
-<div class="intro"><div class="brand"><span>66</span> Học vụ</div><div><div class="eyebrow">Hệ thống học vụ</div><h1>Đăng ký<br>sinh viên</h1>
-<p>Dùng thông tin đúng với hồ sơ do giáo vụ lập. Quản trị viên sẽ xác minh và cấp mật khẩu riêng sau khi duyệt.</p></div><div class="lines" aria-hidden="true"></div></div>
-<form class="loginform" method="post" action="?register=1">
-<?php fields('register') ?>
-<h2>Đăng ký tài khoản</h2>
-<label>Mã sinh viên<input name="student" maxlength="15" pattern="[a-zA-Z0-9_]+" value="<?=e(old('student','','register'))?>" required autofocus></label>
-<label>Họ và tên<input name="fullname" maxlength="100" autocomplete="name" value="<?=e(old('fullname','','register'))?>" required></label>
-<label>Email trong hồ sơ<input name="email" type="email" maxlength="150" autocomplete="email" value="<?=e(old('email','','register'))?>" required></label>
-<label>Tên đăng nhập<input name="username" pattern="[a-z0-9_]{2,20}" placeholder="2–20 chữ thường không dấu, số hoặc _" autocomplete="username" value="<?=e(old('username','','register'))?>" required></label>
-<button>Gửi yêu cầu đăng ký</button><a href="index.php">Quay lại đăng nhập</a>
-</form></section>
+<section class="panel">
+<h1>Đăng ký tài khoản sinh viên</h1>
+<p>Dùng thông tin trên hồ sơ đã được giáo vụ tạo. Quản trị viên sẽ đối chiếu trước khi cấp quyền.</p>
+<form method="post" class="formgrid">
+<?php fields('register'); foreach(['MaSV'=>'Mã sinh viên','HoTen'=>'Họ và tên','Email'=>'Email trong hồ sơ','TenDangNhap'=>'Tên đăng nhập'] as $k=>$label): ?>
+<label><?=$label?><input name="<?=$k?>" type="<?=$k==='Email'?'email':'text'?>" value="<?=e(old($k))?>" required></label>
+<?php endforeach; require __DIR__.'/password.php'; ?>
+<button>Gửi yêu cầu</button></form>
+<a href="index.php">Về đăng nhập</a></section>
diff --git a/qldiem66/app/Views/report.php b/qldiem66/app/Views/report.php
deleted file mode 100644
index 58150ec..0000000
--- a/qldiem66/app/Views/report.php
+++ /dev/null
@@ -1,5 +0,0 @@
-<p>Thống kê theo từng lớp đã công bố. Mức đạt từ 5,0 điểm.</p>
-<section class="panel scroll"><table><thead><tr><th>Lớp học phần</th><th>Giảng viên</th><th>Sĩ số</th><th>Đạt</th><th>Chưa đạt</th><th>Tỷ lệ đạt</th></tr></thead><tbody>
-<?php foreach($reports as $row): ?><tr><td><a href="?tab=classes&amp;id=<?=urlencode($row['MaLHP'])?>"><?=e($row['MaLHP'].' / '.$row['TenMon'])?></a></td><td><?=e($row['GiangVien'])?></td>
-<td><?=e($row['SiSo'])?></td><td><?=e($row['Dat'])?></td><td><?=$row['SiSo']-$row['Dat']?></td><td><b><?=point($row['TyLe'])?>%</b></td></tr><?php endforeach ?></tbody></table>
-<?php if(!$reports): ?><p>Chưa có bảng điểm công bố.</p><?php endif ?></section>
diff --git a/qldiem66/app/Views/roster.php b/qldiem66/app/Views/roster.php
deleted file mode 100644
index 7578933..0000000
--- a/qldiem66/app/Views/roster.php
+++ /dev/null
@@ -1,5 +0,0 @@
-<section class="panel scroll"><table><thead><tr><th>Mã lớp</th><th>Môn học</th><th>Giảng viên</th><th>Học kỳ</th><th>Trạng thái</th></tr></thead>
-<tbody><?php foreach($registrations as $l): ?><tr><td>
-<?php if($role==='SV'||($role==='TK'&&$l['TrangThai']==='MO')): ?><?=e($l['MaLHP'])?><?php else: ?><a href="?tab=classes&amp;id=<?=urlencode($l['MaLHP'])?>"><?=e($l['MaLHP'])?></a><?php endif ?>
-</td><td><?=e($l['TenMon'])?></td><td><?=e($l['GiangVien'])?></td><td><?=e($l['HocKy'].' / '.$l['NamBatDau'])?></td><td><?=badge($l['TrangThai'])?></td></tr><?php endforeach ?></tbody></table>
-<?php if(!$registrations): ?><p>Chưa có lớp học phần.</p><?php endif ?></section>
diff --git a/qldiem66/app/helpers.php b/qldiem66/app/helpers.php
index 7b4d946..6e43a05 100644
--- a/qldiem66/app/helpers.php
+++ b/qldiem66/app/helpers.php
@@ -1,100 +1,18 @@
 <?php
-declare(strict_types=1);
-function e($s): string {return htmlspecialchars((string)$s,ENT_QUOTES|ENT_SUBSTITUTE,'UTF-8');}
-function go(array $args=[]): void {
-    if (session_status() === PHP_SESSION_ACTIVE && !session_write_close()) {
-        http_response_code(503); exit('Không thể lưu phiên làm việc.');
-    }
-    header('Location: '.PUBLIC_URL.'index.php'.($args?'?'.http_build_query($args):''),true,303); exit;
-}
-function input(string $key,int $max,bool $optional=false):string {
-    $v=$_POST[$key]??null;
-    if (!is_string($v) || (!$optional && trim($v)==='') || mb_strlen(trim($v),'UTF-8')>$max)
-        throw new DomainException('Kiểm tra trường còn trống hoặc vượt độ dài cho phép.');
-    return trim($v);
-}
-function code(string $key):string {
-    $v=strtoupper(input($key,15));
-    if (!preg_match('/^[A-Z0-9_]+$/D',$v)) throw new DomainException('Mã chỉ gồm chữ không dấu, số và dấu gạch dưới.');
-    return $v;
-}
-function integer(string $key,int $min,int $max):int {
-    $v=filter_var(input($key,8),FILTER_VALIDATE_INT);
-    if ($v===false || $v<$min || $v>$max) throw new DomainException('Giá trị số không hợp lệ.');
-    return $v;
-}
-function friendly(Throwable $e): string {
-    if ($e instanceof DomainException) return $e->getMessage();
-    if ($e instanceof PDOException) {
-        if ($e->getCode()==='45000') return $e->errorInfo[2]??'Vi phạm quy tắc nghiệp vụ.';
-        $out=match((int)($e->errorInfo[1]??0)) {
-            1045=>'Sai tài khoản hoặc mật khẩu.',
-            2002,2003=>'Không kết nối được MariaDB. Kiểm tra MySQL và cổng trong XAMPP.',
-            1049=>'Không tìm thấy qldiem66_demo. Kiểm tra máy chủ và cổng MariaDB.',
-            1044,1142,1370=>'Tài khoản không có quyền thực hiện thao tác này.',
-            1062=>'Trùng mã, email hoặc sinh viên trong lớp.',
-            1451,1452=>'Hồ sơ đang được dùng hoặc mã tham chiếu không tồn tại.',
-            4025,3819=>'Dữ liệu vi phạm ràng buộc của bảng.',
-            1205,1213=>'Dữ liệu đang được cập nhật. Vui lòng thử lại.',
-            default=>null
-        };
-        if ($out) return $out;
-    }
-    error_log('QLD66 '.get_class($e).' '.$e->getCode().' '.$e->getFile().':'.$e->getLine());
-    return 'Có lỗi xử lý. Kiểm tra nhật ký Apache và cấu hình PHP.';
-}
-function hidden(string $key,$value):void {
-    echo '<input type="hidden" name="'.e($key).'" value="'.e($value).'">';
-}
-function fields(string $action,array $data=[]):void {
-    foreach (['action'=>$action,'csrf'=>$_SESSION['csrf']]+$data as $k=>$v) hidden($k,$v);
-}
-function old(string $key, $default='', ?string $action=null): string {
-    $data = $GLOBALS['oldInput'] ?? [];
-    if (!is_array($data) || ($action !== null && ($data['action'] ?? '') !== $action)) {
-        return (string)$default;
-    }
-    $val = $data[$key] ?? null;
-    return is_string($val) ? $val : (string)$default;
-}
-function oldScore(string $classId, string $studentId, string $field, $default): string {
-    $data = $GLOBALS['oldInput'] ?? [];
-    if (!is_array($data) || ($data['action'] ?? '') !== 'score'
-        || strtoupper(trim((string)($data['class'] ?? ''))) !== strtoupper($classId)
-        || strtoupper(trim((string)($data['student'] ?? ''))) !== strtoupper($studentId)) {
-        return (string)$default;
-    }
-    $val = $data[$field] ?? null;
-    return is_string($val) ? $val : (string)$default;
-}
-function point($n):string { return $n===null?'—':str_replace('.',',',rtrim(rtrim(number_format((float)$n,2,'.',''),'0'),'.')); }
-function badge(string $s):string {
-    $labels=['MO'=>'Đang mở','CHO_DUYET'=>'Chờ duyệt','DA_CONG_BO'=>'Đã công bố','ON'=>'Hoạt động','OFF'=>'Đã khóa'];
-    return '<span class="badge '.e($s).'">'.e($labels[$s]??$s).'</span>';
-}
-function roleName(string $r):string {
-    return ['GV'=>'Giảng viên','SV'=>'Sinh viên','ADMIN'=>'Quản trị viên','GIAOVU'=>'Giáo vụ khoa','TK'=>'Trưởng khoa'][$r]??'';
-}
-function renderPage(array $page,?array $me,?array $flash): void {
-    $role=$me['VaiTro']??'';
-    extract($page,EXTR_SKIP);
-    require __DIR__.'/Views/layout.php';
-}
-
-function menus66(string $role):array {
-    $base=['home'=>'Tổng quan'];
-    $staff=['student'=>'Sinh viên','teacher'=>'Giảng viên','classes'=>'Lớp học phần'];
-    return $base+match($role){
-        'ADMIN'=>$staff+['accounts'=>'Tài khoản'],
-        'GIAOVU'=>$staff,
-        'TK'=>['classes'=>'Duyệt bảng điểm','student'=>'Sinh viên','teacher'=>'Giảng viên','report'=>'Thống kê'],
-        'GV'=>['classes'=>'Lớp giảng dạy','mine'=>'Hồ sơ cá nhân'],
-        'SV'=>['mine'=>'Hồ sơ cá nhân','roster'=>'Lớp của tôi','personal'=>'Kết quả học tập'],
-        default=>[]
+function e($s){return htmlspecialchars((string)$s,ENT_QUOTES|ENT_SUBSTITUTE,'UTF-8');}
+function old($key){return is_string($_POST[$key]??null)?$_POST[$key]:'';}
+function fields($action){
+    echo '<input type="hidden" name="csrf" value="'.e($_SESSION['csrf']).'"><input type="hidden" name="action" value="'.e($action).'">';
+}
+function roleName($role){
+    return ['ADMIN'=>'Quản trị viên','GIAOVU'=>'Giáo vụ','SV'=>'Sinh viên','GV'=>'Giảng viên'][$role];
+}
+function menus($role){
+    $catalog=['students'=>'Sinh viên','teachers'=>'Giảng viên','subjects'=>'Môn học','groups'=>'Lớp hành chính','majors'=>'Chuyên ngành','classes'=>'Lớp học phần'];
+    return ['home'=>'Tổng quan']+match($role){
+        'ADMIN'=>['accounts'=>'Tài khoản']+$catalog,
+        'GIAOVU'=>$catalog+['enroll'=>'Xếp và chuyển lớp','report'=>'Thống kê'],
+        'GV'=>['classes'=>'Lớp phụ trách','grades'=>'Nhập điểm','report'=>'Thống kê','profile'=>'Hồ sơ cá nhân'],
+        'SV'=>['classes'=>'Lớp của tôi','results'=>'Kết quả học tập','profile'=>'Hồ sơ cá nhân']
     };
 }
-function actionRemove(string $kind,string $id):void { ?>
-<form method="post" data-confirm="Xóa <?=e($id)?>? Thao tác này không thể hoàn tác."><?php fields('remove',compact('kind','id')) ?><button class="danger">Xóa</button></form>
-<?php }
-function search66(string $label):void { ?><label class="search"><input type="search" data-filter placeholder="<?=e($label)?>" aria-label="<?=e($label)?>"></label><?php }
-function pager66():void { ?><div class="row spread pagination"><span data-range></span><div class="row"><button type="button" data-prev class="light">Trước</button><button type="button" data-next class="light">Sau</button></div></div><?php }
diff --git a/qldiem66/app/session.php b/qldiem66/app/session.php
index d7712fe..2f2fcd4 100644
--- a/qldiem66/app/session.php
+++ b/qldiem66/app/session.php
@@ -4,11 +4,11 @@ declare(strict_types=1);
 function startProjectSession(): void {
     // Dedicated file storage avoids invalid/shared XAMPP session.save_path.
     $id = substr(hash('sha256', BASE_URL), 0, 24);
-    $dir = privateDirectory().'/sessions/'.$id;
+    $dir = sys_get_temp_dir().'/hocvu66-sql'.'/sessions/'.$id;
     if ((!is_dir($dir) && !@mkdir($dir, 0700, true) && !is_dir($dir)) || !is_writable($dir)) {
         error_log('QLD66: session directory unavailable');
         http_response_code(503);
-        exit('Không thể lưu phiên. Kiểm tra quyền ghi thư mục qldiem66-private cạnh htdocs.');
+        exit('Không thể lưu phiên. Kiểm tra quyền ghi thư mục tạm của Windows.');
     }
     ini_set('session.save_handler', 'files');
     session_save_path($dir);
@@ -19,7 +19,7 @@ function startProjectSession(): void {
     ini_set('session.gc_maxlifetime', '1800');
     ini_set('session.gc_probability', '1');
     ini_set('session.gc_divisor', '100');
-    session_name('QLD66V2'.$id);
+    session_name('HVSQL'.$id);
     session_set_cookie_params([
         'lifetime'=>0, 'path'=>BASE_URL, 'domain'=>'', 'httponly'=>true,
         'samesite'=>'Lax', 'secure'=>!empty($_SERVER['HTTPS']) && strtolower((string)$_SERVER['HTTPS'])!=='off'
@@ -30,3 +30,4 @@ function startProjectSession(): void {
         exit('Không thể mở phiên làm việc. Kiểm tra cấu hình PHP và quyền ghi thư mục phiên.');
     }
 }
+
diff --git a/qldiem66/app/startup.php b/qldiem66/app/startup.php
deleted file mode 100644
index 28bf7f8..0000000
--- a/qldiem66/app/startup.php
+++ /dev/null
@@ -1,51 +0,0 @@
-<?php
-declare(strict_types=1);
-if (!defined('BASE')) { http_response_code(403); exit; }
-
-function startLocalDatabase(): array {
-    $dir = privateDirectory();
-    $lock = fopen($dir.'/startup.lock', 'c');
-    if (!$lock || !flock($lock, LOCK_EX)) throw new RuntimeException();
-    try {
-        define('QL66_LOCAL_START', true);
-        $config = require BASE.'/config.php';
-        $state = $dir.'/install.json';
-        if (is_file($state)) {
-            $data = json_decode(file_get_contents($state), true, 512, JSON_THROW_ON_ERROR);
-            if (empty($data['done'])) throw new RuntimeException('Incomplete installation');
-            return $config;
-        }
-        if (is_file($dir.'/tai-khoan.json')) return $config;
-
-        // A database imported independently must never be seeded again.
-        $dsn = 'mysql:host=127.0.0.1;port='.(int)$config['port'].';charset=utf8mb4';
-        $password = getenv('QL66_DB_PASSWORD');
-        $db = new PDO($dsn, getenv('QL66_DB_ADMIN') ?: 'root', $password === false ? '' : $password);
-        if ($db->query("SELECT COUNT(*) FROM information_schema.SCHEMATA WHERE SCHEMA_NAME='qldiem66_demo'")->fetchColumn()) {
-            return $config;
-        }
-        unset($db);
-
-        $php = PHP_BINDIR.'/php.exe';
-        if (!is_file($php)) $php = dirname(documentRoot()).'/php/php.exe';
-        if (PHP_SAPI === 'cli-server') $php = PHP_BINARY;
-        if (!is_file($php)) throw new RuntimeException('PHP CLI unavailable');
-        // Discard CLI output because it contains generated passwords.
-        $null = DIRECTORY_SEPARATOR === '/' ? '/dev/null' : 'NUL';
-        $process = proc_open([$php, BASE.'/tools/install.php'], [
-            0 => ['file',$null,'r'], 1 => ['file',$null,'w'], 2 => ['file',$null,'w']
-        ], $pipes, BASE, null, ['bypass_shell'=>true]);
-        if (!$process || proc_close($process) !== 0) throw new RuntimeException('Installation failed');
-        return $config;
-    } finally {
-        fclose($lock);
-    }
-}
-
-try {
-    $cfg = startLocalDatabase();
-} catch (Throwable $error) {
-    error_log('QL66 startup: '.get_class($error).' code '.$error->getCode());
-    http_response_code(503);
-    exit('Chưa thể khởi động. Kiểm tra MySQL, cấu hình kết nối, quyền ghi và trạng thái cài đặt trong qldiem66-private. Xem README.md để xử lý.');
-}
diff --git a/qldiem66/config.php b/qldiem66/config.php
index b646024..8121172 100644
--- a/qldiem66/config.php
+++ b/qldiem66/config.php
@@ -1,17 +1,3 @@
 <?php
-declare(strict_types=1);
-$configPath=__DIR__.'/local.php';
-if (!is_file($configPath)) {
-    if (PHP_SAPI!=='cli' && !defined('QL66_LOCAL_START')) {
-        http_response_code(503);
-        exit('Mở ứng dụng từ trang chủ.');
-    }
-    $port=(int)(getenv('QL66_DB_PORT')?:3306);
-    if ($port<1 || $port>65535) throw new RuntimeException('Sai cổng MariaDB.');
-    $settings=['port'=>$port,'session_key'=>bin2hex(random_bytes(32))];
-    $fp=fopen($configPath,'x');
-    if (!$fp) throw new RuntimeException('Không tạo được local.php.');
-    fwrite($fp,"<?php\nreturn ".var_export($settings,true).";\n");
-    fclose($fp);
-}
-return (require $configPath)+['host'=>'127.0.0.1','name'=>'qldiem66_demo'];
+const DATABASE = 'HocVu66_Nhom4';
+define('SERVER66', getenv('HOCVU_SERVER') ?: '.\SQLEXPRESS');
diff --git a/qldiem66/database/00_CaiDat.sql b/qldiem66/database/00_CaiDat.sql
new file mode 100644
index 0000000..a54afe3
--- /dev/null
+++ b/qldiem66/database/00_CaiDat.sql
@@ -0,0 +1,1035 @@
+﻿USE master;
+GO
+IF DB_ID(N'HocVu66_Nhom4') IS NOT NULL
+BEGIN
+ RAISERROR(N'CSDL đã tồn tại. Dừng để giữ dữ liệu. Đóng cửa sổ này, mở cửa sổ mới để chạy 07 hoặc 08.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+CREATE DATABASE [HocVu66_Nhom4] COLLATE Vietnamese_CI_AS;
+GO
+IF DB_ID(N'HocVu66_Nhom4') IS NULL SET NOEXEC ON;
+GO
+USE [HocVu66_Nhom4];
+GO
+IF DB_NAME()<>N'HocVu66_Nhom4'
+BEGIN
+ RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+SET ANSI_NULLS ON;
+SET ANSI_PADDING ON;
+SET ANSI_WARNINGS ON;
+SET ARITHABORT ON;
+SET CONCAT_NULL_YIELDS_NULL ON;
+SET QUOTED_IDENTIFIER ON;
+SET NUMERIC_ROUNDABORT OFF;
+SET NOCOUNT ON;
+SET XACT_ABORT ON;
+GO
+BEGIN TRY
+ BEGIN TRANSACTION;
+ -- 01_schema
+ EXEC sys.sp_executesql N'CREATE TABLE dbo.ChuyenNganh (
+    MaCN VARCHAR(10) NOT NULL,
+    TenCN NVARCHAR(100) NOT NULL UNIQUE,
+    CONSTRAINT PK_ChuyenNganh PRIMARY KEY (MaCN)
+);
+CREATE TABLE dbo.LopHanhChinh (
+    MaLopHC VARCHAR(15) NOT NULL,
+    TenLopHC NVARCHAR(50) NOT NULL,
+    MaCN VARCHAR(10) NOT NULL,
+    KhoaHoc NVARCHAR(20) NOT NULL,
+    CONSTRAINT PK_LopHanhChinh PRIMARY KEY (MaLopHC),
+    FOREIGN KEY (MaCN) REFERENCES dbo.ChuyenNganh(MaCN)
+);
+CREATE TABLE dbo.MonHoc (
+    MaMon VARCHAR(15) NOT NULL,
+    TenMon NVARCHAR(100) NOT NULL,
+    SoTinChi INT NOT NULL,
+    CONSTRAINT PK_MonHoc PRIMARY KEY (MaMon),
+    CONSTRAINT CK_MonHoc CHECK (SoTinChi>0)
+);
+CREATE TABLE dbo.GiangVien (
+    MaGV VARCHAR(15) NOT NULL,
+    HoTen NVARCHAR(100) NOT NULL,
+    Email VARCHAR(150) NOT NULL UNIQUE,
+    DienThoai VARCHAR(20) NULL,
+    BoMon NVARCHAR(100) NULL,
+    CONSTRAINT PK_GiangVien PRIMARY KEY (MaGV)
+);
+CREATE TABLE dbo.SinhVien (
+    MaSV VARCHAR(15) NOT NULL,
+    HoTen NVARCHAR(100) NOT NULL,
+    NgaySinh DATE NULL,
+    GioiTinh NVARCHAR(10) NULL,
+    Email VARCHAR(100) NOT NULL UNIQUE,
+    DienThoai VARCHAR(15) NULL,
+    DiaChi NVARCHAR(255) NULL,
+    MaLopHC VARCHAR(15) NOT NULL,
+    CONSTRAINT PK_SinhVien PRIMARY KEY (MaSV),
+    FOREIGN KEY (MaLopHC) REFERENCES dbo.LopHanhChinh(MaLopHC)
+);
+CREATE TABLE dbo.TaiKhoan (
+    TenDangNhap VARCHAR(40) NOT NULL,
+    MatKhauHash VARCHAR(255) NOT NULL,
+    VaiTro VARCHAR(15) NOT NULL,
+    MaSV VARCHAR(15) NULL,
+    MaGV VARCHAR(15) NULL,
+    HoatDong BIT NOT NULL DEFAULT (1),
+    CONSTRAINT PK_TaiKhoan PRIMARY KEY (TenDangNhap),
+    FOREIGN KEY (MaSV) REFERENCES dbo.SinhVien(MaSV),
+    FOREIGN KEY (MaGV) REFERENCES dbo.GiangVien(MaGV),
+    CONSTRAINT CK_TaiKhoan CHECK ((VaiTro=''SV'' AND MaSV IS NOT NULL AND MaGV IS NULL)
+      OR (VaiTro=''GV'' AND MaGV IS NOT NULL AND MaSV IS NULL)
+      OR (VaiTro IN (''ADMIN'',''GIAOVU'') AND MaSV IS NULL AND MaGV IS NULL))
+);
+CREATE TABLE dbo.LopHocPhan (
+    MaLHP VARCHAR(15) NOT NULL,
+    MaMon VARCHAR(15) NOT NULL,
+    MaGV VARCHAR(15) NOT NULL,
+    HocKy INT NOT NULL,
+    NamHoc INT NOT NULL,
+    SiSoToiDa INT NOT NULL,
+    CONSTRAINT PK_LopHocPhan PRIMARY KEY (MaLHP),
+    FOREIGN KEY (MaMon) REFERENCES dbo.MonHoc(MaMon),
+    FOREIGN KEY (MaGV) REFERENCES dbo.GiangVien(MaGV),
+    CONSTRAINT CK_LopHocPhan CHECK (HocKy>0 AND SiSoToiDa>0)
+);
+CREATE TABLE dbo.KetQuaHocTap (
+    MaSV VARCHAR(15) NOT NULL,
+    MaLHP VARCHAR(15) NOT NULL,
+    DiemQT DECIMAL(4,2) NULL,
+    DiemThi DECIMAL(4,2) NULL,
+    CONSTRAINT PK_KetQuaHocTap PRIMARY KEY (MaSV, MaLHP),
+    FOREIGN KEY (MaSV) REFERENCES dbo.SinhVien(MaSV),
+    FOREIGN KEY (MaLHP) REFERENCES dbo.LopHocPhan(MaLHP),
+    CONSTRAINT CK_KetQuaHocTap CHECK ((DiemQT IS NULL OR DiemQT BETWEEN 0 AND 10) AND (DiemThi IS NULL OR DiemThi BETWEEN 0 AND 10))
+);
+
+CREATE UNIQUE INDEX UX_TK_SV ON dbo.TaiKhoan(MaSV) WHERE MaSV IS NOT NULL;
+CREATE UNIQUE INDEX UX_TK_GV ON dbo.TaiKhoan(MaGV) WHERE MaGV IS NOT NULL;
+CREATE INDEX IX_KQ_Lop ON dbo.KetQuaHocTap(MaLHP,MaSV);';
+ -- 02_logic
+ EXEC sys.sp_executesql N'CREATE OR ALTER FUNCTION dbo.fn_DiemTongKet
+    (@DiemQT DECIMAL(4,2), @DiemThi DECIMAL(4,2))
+RETURNS DECIMAL(4,1)
+AS
+BEGIN
+    IF @DiemQT IS NULL OR @DiemThi IS NULL RETURN NULL;
+    RETURN CAST(ROUND(@DiemQT * 0.4 + @DiemThi * 0.6, 1)
+                AS DECIMAL(4,1));
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER FUNCTION dbo.fn_KetQua
+    (@DiemTongKet DECIMAL(4,1))
+RETURNS NVARCHAR(15)
+AS
+BEGIN
+    RETURN CASE
+        WHEN @DiemTongKet IS NULL THEN N''Chưa đủ điểm''
+        WHEN @DiemTongKet >= 5.0 THEN N''Đạt''
+        ELSE N''Chưa đạt''
+    END;
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_SinhVienChiTiet
+AS
+SELECT s.MaSV, s.HoTen, s.NgaySinh, s.GioiTinh,
+       s.Email, s.DienThoai, s.DiaChi,
+       l.MaLopHC, l.TenLopHC, c.MaCN, c.TenCN
+FROM dbo.SinhVien AS s
+JOIN dbo.LopHanhChinh AS l ON l.MaLopHC = s.MaLopHC
+JOIN dbo.ChuyenNganh AS c ON c.MaCN = l.MaCN;';
+ EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_LopHocPhanChiTiet
+AS
+SELECT l.MaLHP, l.MaMon, m.TenMon, m.SoTinChi,
+       l.MaGV, g.HoTen AS TenGiangVien,
+       l.HocKy, l.NamHoc, l.SiSoToiDa
+FROM dbo.LopHocPhan AS l
+JOIN dbo.MonHoc AS m ON m.MaMon = l.MaMon
+JOIN dbo.GiangVien AS g ON g.MaGV = l.MaGV;';
+ EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_KetQuaHocTap
+AS
+SELECT k.MaSV, s.HoTen, k.MaLHP,
+       l.MaMon, m.TenMon, l.MaGV, l.HocKy, l.NamHoc,
+       k.DiemQT, k.DiemThi
+FROM dbo.KetQuaHocTap AS k
+JOIN dbo.SinhVien AS s ON s.MaSV = k.MaSV
+JOIN dbo.LopHocPhan AS l ON l.MaLHP = k.MaLHP
+JOIN dbo.MonHoc AS m ON m.MaMon = l.MaMon;';
+ EXEC sys.sp_executesql N'CREATE OR ALTER TRIGGER dbo.tr_KetQuaHocTap_KiemTra
+ON dbo.KetQuaHocTap
+AFTER INSERT, UPDATE
+AS
+BEGIN
+    SET NOCOUNT ON;
+    IF EXISTS (
+        SELECT 1 FROM inserted
+        WHERE DiemQT NOT BETWEEN 0 AND 10
+           OR DiemThi NOT BETWEEN 0 AND 10
+    )
+        THROW 50005, N''Điểm phải nằm trong khoảng 0 đến 10.'', 1;
+ 
+    DECLARE @SoLop BIGINT;
+    SELECT @SoLop = COUNT_BIG(*)
+    FROM dbo.LopHocPhan AS l WITH (UPDLOCK, HOLDLOCK)
+    JOIN (SELECT DISTINCT MaLHP FROM inserted) AS i
+      ON i.MaLHP = l.MaLHP;
+ 
+    IF EXISTS (
+        SELECT 1 FROM dbo.LopHocPhan AS l
+        JOIN (SELECT DISTINCT MaLHP FROM inserted) AS i
+          ON i.MaLHP = l.MaLHP
+        WHERE (SELECT COUNT_BIG(*) FROM dbo.KetQuaHocTap AS k
+               WHERE k.MaLHP = l.MaLHP) > l.SiSoToiDa
+    )
+        THROW 50006, N''Lớp đã vượt sĩ số tối đa.'', 1;
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER TRIGGER dbo.tr_LopHocPhan_KiemTraSiSo
+ON dbo.LopHocPhan
+AFTER UPDATE
+AS
+BEGIN
+    SET NOCOUNT ON;
+    IF UPDATE(SiSoToiDa) AND EXISTS (
+        SELECT 1 FROM inserted AS i
+        WHERE i.SiSoToiDa < 1 OR
+              i.SiSoToiDa < (
+                  SELECT COUNT_BIG(*)
+                  FROM dbo.KetQuaHocTap AS k
+                  WHERE k.MaLHP = i.MaLHP
+              )
+    )
+        THROW 50007, N''Sĩ số tối đa không hợp lệ.'', 1;
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER FUNCTION dbo.fn_ChoTrong(@MaLHP VARCHAR(15))
+RETURNS INT AS
+BEGIN
+    RETURN (SELECT l.SiSoToiDa-COUNT(k.MaSV)
+        FROM dbo.LopHocPhan l LEFT JOIN dbo.KetQuaHocTap k ON l.MaLHP=k.MaLHP
+        WHERE l.MaLHP=@MaLHP GROUP BY l.SiSoToiDa);
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_TaiKhoanChiTiet AS
+SELECT t.TenDangNhap,t.VaiTro,t.MaGV,t.MaSV,t.HoatDong,COALESCE(s.HoTen,g.HoTen) AS HoTen
+FROM dbo.TaiKhoan t LEFT JOIN dbo.SinhVien s ON s.MaSV=t.MaSV
+LEFT JOIN dbo.GiangVien g ON g.MaGV=t.MaGV;';
+ EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_GiangVienChiTiet AS
+SELECT g.*, (SELECT COUNT(*) FROM dbo.LopHocPhan l WHERE l.MaGV=g.MaGV) AS SoLop
+FROM dbo.GiangVien g;';
+ EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_Toi AS
+SELECT * FROM dbo.v_TaiKhoanChiTiet WHERE TenDangNhap=USER_NAME() AND HoatDong=1;';
+ EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_DiemCaNhan AS
+SELECT k.*,dbo.fn_DiemTongKet(k.DiemQT,k.DiemThi) AS DiemTK,
+ dbo.fn_KetQua(dbo.fn_DiemTongKet(k.DiemQT,k.DiemThi)) AS KetQua
+FROM dbo.v_KetQuaHocTap k JOIN dbo.v_Toi t ON t.MaSV=k.MaSV AND t.VaiTro=''SV'';';
+ EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_BangDiem AS
+SELECT k.* FROM dbo.v_KetQuaHocTap k JOIN dbo.v_Toi t ON k.MaGV=t.MaGV AND t.VaiTro=''GV'';';
+ EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_LopHocPhan AS
+SELECT l.* FROM dbo.v_LopHocPhanChiTiet l CROSS JOIN dbo.v_Toi t
+WHERE t.VaiTro=''GIAOVU'' OR t.MaGV=l.MaGV OR EXISTS
+(SELECT 1 FROM dbo.KetQuaHocTap k WHERE k.MaLHP=l.MaLHP AND k.MaSV=t.MaSV);';
+ EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_HoSoCaNhan AS
+SELECT t.TenDangNhap,t.VaiTro,t.HoTen,t.MaSV,t.MaGV,
+ COALESCE(g.Email,s.Email) AS Email, COALESCE(g.DienThoai,s.DienThoai) AS DienThoai,
+ g.BoMon,s.MaLopHC,s.NgaySinh,s.GioiTinh,s.DiaChi
+FROM dbo.v_Toi t LEFT JOIN dbo.GiangVien g ON g.MaGV=t.MaGV
+LEFT JOIN dbo.SinhVien s ON s.MaSV=t.MaSV;';
+ -- 03_procedures
+ EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_LuuSinhVien
+    @ThaoTac VARCHAR(4),
+    @MaSV VARCHAR(15),
+    @HoTen NVARCHAR(100) = NULL,
+    @NgaySinh DATE = NULL,
+    @GioiTinh NVARCHAR(10) = NULL,
+    @Email VARCHAR(100) = NULL,
+    @DienThoai VARCHAR(15) = NULL,
+    @DiaChi NVARCHAR(255) = NULL,
+    @MaLopHC VARCHAR(15) = NULL
+AS
+BEGIN
+    SET NOCOUNT ON;
+    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''GIAOVU'',''ADMIN''))
+        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
+    IF @ThaoTac IS NULL OR @ThaoTac NOT IN (''THEM'',''SUA'',''XOA'')
+        THROW 50001, N''Thao tác không hợp lệ.'', 1;
+ 
+    IF @ThaoTac = ''THEM''
+        INSERT INTO dbo.SinhVien (MaSV, HoTen, NgaySinh,
+            GioiTinh, Email, DienThoai,
+            DiaChi, MaLopHC)
+        VALUES (@MaSV, @HoTen, @NgaySinh,
+            @GioiTinh, @Email, @DienThoai,
+            @DiaChi, @MaLopHC);
+    ELSE IF @ThaoTac = ''SUA''
+    BEGIN
+        UPDATE dbo.SinhVien
+        SET HoTen = @HoTen,
+            NgaySinh = @NgaySinh,
+            GioiTinh = @GioiTinh,
+            Email = @Email,
+            DienThoai = @DienThoai,
+            DiaChi = @DiaChi,
+            MaLopHC = @MaLopHC
+        WHERE MaSV = @MaSV;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
+    END
+    ELSE
+    BEGIN
+        DELETE FROM dbo.SinhVien WHERE MaSV = @MaSV;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
+    END
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_LuuGiangVien
+    @ThaoTac VARCHAR(4),
+    @MaGV VARCHAR(15),
+    @HoTen NVARCHAR(100) = NULL,
+    @Email VARCHAR(150) = NULL,
+    @DienThoai VARCHAR(20) = NULL,
+    @BoMon NVARCHAR(100) = NULL
+AS
+BEGIN
+    SET NOCOUNT ON;
+    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''GIAOVU'',''ADMIN''))
+        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
+    IF @ThaoTac IS NULL OR @ThaoTac NOT IN (''THEM'',''SUA'',''XOA'')
+        THROW 50001, N''Thao tác không hợp lệ.'', 1;
+ 
+    IF @ThaoTac = ''THEM''
+        INSERT INTO dbo.GiangVien (MaGV, HoTen, Email,
+            DienThoai, BoMon)
+        VALUES (@MaGV, @HoTen, @Email,
+            @DienThoai, @BoMon);
+    ELSE IF @ThaoTac = ''SUA''
+    BEGIN
+        UPDATE dbo.GiangVien
+        SET HoTen = @HoTen,
+            Email = @Email,
+            DienThoai = @DienThoai,
+            BoMon = @BoMon
+        WHERE MaGV = @MaGV;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
+    END
+    ELSE
+    BEGIN
+        DELETE FROM dbo.GiangVien WHERE MaGV = @MaGV;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
+    END
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_LuuMonHoc
+    @ThaoTac VARCHAR(4),
+    @MaMon VARCHAR(15),
+    @TenMon NVARCHAR(100) = NULL,
+    @SoTinChi INT = NULL
+AS
+BEGIN
+    SET NOCOUNT ON;
+    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''GIAOVU'',''ADMIN''))
+        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
+    IF @ThaoTac IS NULL OR @ThaoTac NOT IN (''THEM'',''SUA'',''XOA'')
+        THROW 50001, N''Thao tác không hợp lệ.'', 1;
+ 
+    IF @ThaoTac = ''THEM''
+        INSERT INTO dbo.MonHoc (MaMon, TenMon, SoTinChi)
+        VALUES (@MaMon, @TenMon, @SoTinChi);
+    ELSE IF @ThaoTac = ''SUA''
+    BEGIN
+        UPDATE dbo.MonHoc
+        SET TenMon = @TenMon,
+            SoTinChi = @SoTinChi
+        WHERE MaMon = @MaMon;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
+    END
+    ELSE
+    BEGIN
+        DELETE FROM dbo.MonHoc WHERE MaMon = @MaMon;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
+    END
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_LuuLopHocPhan
+    @ThaoTac VARCHAR(4),
+    @MaLHP VARCHAR(15),
+    @MaMon VARCHAR(15) = NULL,
+    @MaGV VARCHAR(15) = NULL,
+    @HocKy INT = NULL,
+    @NamHoc INT = NULL,
+    @SiSoToiDa INT = NULL
+AS
+BEGIN
+    SET NOCOUNT ON;
+    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''GIAOVU'',''ADMIN''))
+        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
+    IF @ThaoTac IS NULL OR @ThaoTac NOT IN (''THEM'',''SUA'',''XOA'')
+        THROW 50001, N''Thao tác không hợp lệ.'', 1;
+ 
+    IF @ThaoTac = ''THEM''
+        INSERT INTO dbo.LopHocPhan (MaLHP, MaMon, MaGV,
+            HocKy, NamHoc, SiSoToiDa)
+        VALUES (@MaLHP, @MaMon, @MaGV,
+            @HocKy, @NamHoc, @SiSoToiDa);
+    ELSE IF @ThaoTac = ''SUA''
+    BEGIN
+        UPDATE dbo.LopHocPhan
+        SET MaMon = @MaMon,
+            MaGV = @MaGV,
+            HocKy = @HocKy,
+            NamHoc = @NamHoc,
+            SiSoToiDa = @SiSoToiDa
+        WHERE MaLHP = @MaLHP;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
+    END
+    ELSE
+    BEGIN
+        DELETE FROM dbo.LopHocPhan WHERE MaLHP = @MaLHP;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N''Không tìm thấy bản ghi.'', 1;
+    END
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_CapNhatDiem
+    @MaSV VARCHAR(15), @MaLHP VARCHAR(15),
+    @DiemQT DECIMAL(4,2), @DiemThi DECIMAL(4,2)
+AS
+BEGIN
+    SET NOCOUNT ON;
+    IF @DiemQT NOT BETWEEN 0 AND 10
+       OR @DiemThi NOT BETWEEN 0 AND 10
+        THROW 50003, N''Điểm phải nằm trong khoảng 0 đến 10.'', 1;
+ 
+    IF USER_NAME()<>N''dbo'' AND NOT EXISTS
+        (SELECT 1 FROM dbo.v_BangDiem WHERE MaSV=@MaSV AND MaLHP=@MaLHP)
+        THROW 50101, N''Không thuộc lớp phụ trách.'', 1;
+    UPDATE dbo.KetQuaHocTap
+    SET DiemQT = @DiemQT, DiemThi = @DiemThi
+    WHERE MaSV = @MaSV AND MaLHP = @MaLHP
+      AND (USER_NAME()=N''dbo'' OR EXISTS
+        (SELECT 1 FROM dbo.v_BangDiem WHERE MaSV=@MaSV AND MaLHP=@MaLHP));
+    IF @@ROWCOUNT = 0
+        THROW 50004, N''Sinh viên chưa được xếp vào lớp.'', 1;
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_XepSinhVien
+    @MaSV VARCHAR(15), @MaLHP VARCHAR(15)
+AS
+BEGIN
+    SET NOCOUNT ON;
+    SET XACT_ABORT ON;
+    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''GIAOVU''))
+        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
+    BEGIN TRY
+        BEGIN TRANSACTION;
+        DECLARE @SiSoToiDa INT, @DaXep BIGINT;
+        SELECT @SiSoToiDa = SiSoToiDa
+        FROM dbo.LopHocPhan WITH (UPDLOCK, HOLDLOCK)
+        WHERE MaLHP = @MaLHP;
+ 
+        IF @SiSoToiDa IS NULL
+            THROW 50008, N''Không tìm thấy lớp học phần.'', 1;
+        IF NOT EXISTS (SELECT 1 FROM dbo.SinhVien
+                       WHERE MaSV = @MaSV)
+            THROW 50009, N''Không tìm thấy sinh viên.'', 1;
+        IF EXISTS (SELECT 1 FROM dbo.KetQuaHocTap
+                   WHERE MaSV = @MaSV AND MaLHP = @MaLHP)
+            THROW 50010, N''Sinh viên đã có trong lớp.'', 1;
+ 
+        SELECT @DaXep = COUNT_BIG(*)
+        FROM dbo.KetQuaHocTap WHERE MaLHP = @MaLHP;
+        IF @DaXep >= @SiSoToiDa
+            THROW 50011, N''Lớp đã đủ sĩ số.'', 1;
+ 
+        INSERT INTO dbo.KetQuaHocTap
+            (MaSV, MaLHP, DiemQT, DiemThi)
+        VALUES (@MaSV, @MaLHP, NULL, NULL);
+        COMMIT TRANSACTION;
+    END TRY
+    BEGIN CATCH
+        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
+        THROW;
+    END CATCH
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_User66
+ @TenDangNhap VARCHAR(40), @HoatDong BIT
+AS
+BEGIN
+ SET NOCOUNT ON;
+    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''ADMIN''))
+        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
+ IF @TenDangNhap=USER_NAME() THROW 50102,N''Không tự khóa tài khoản.'',1;
+ UPDATE dbo.TaiKhoan SET HoatDong=@HoatDong WHERE TenDangNhap=@TenDangNhap;
+ IF @@ROWCOUNT=0 THROW 50103,N''Không tìm thấy tài khoản.'',1;
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_ThongKe @MaLHP VARCHAR(15)=NULL
+AS
+BEGIN
+ SET NOCOUNT ON;
+    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''GIAOVU'',''GV''))
+        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
+ SELECT l.MaLHP,l.TenMon, COUNT(k.MaSV) AS SiSo, l.SiSoToiDa,
+ dbo.fn_ChoTrong(l.MaLHP) AS ChoTrong, COUNT(v.Diem) AS DuDiem,
+ SUM(CASE WHEN v.Diem>=5 THEN 1 ELSE 0 END) AS SoDat,
+ SUM(CASE WHEN v.Diem<5 THEN 1 ELSE 0 END) AS ChuaDat,
+ CAST(100.0*SUM(CASE WHEN v.Diem>=5 THEN 1 ELSE 0 END)
+ /NULLIF(COUNT(v.Diem),0) AS DECIMAL(5,2)) AS TyLeDat,
+ CAST(AVG(v.Diem) AS DECIMAL(4,2)) AS TrungBinh
+ FROM dbo.v_LopHocPhanChiTiet l LEFT JOIN dbo.KetQuaHocTap k ON l.MaLHP=k.MaLHP
+ CROSS APPLY (VALUES(dbo.fn_DiemTongKet(k.DiemQT,k.DiemThi))) v(Diem)
+ WHERE (@MaLHP IS NULL OR l.MaLHP=@MaLHP)
+ AND (USER_NAME()=''dbo'' OR EXISTS(SELECT 1 FROM dbo.v_LopHocPhan a WHERE a.MaLHP=l.MaLHP))
+ GROUP BY l.MaLHP,l.TenMon,l.SiSoToiDa ORDER BY l.MaLHP;
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_ChuyenLop
+ @MaSV VARCHAR(15),@Tu VARCHAR(15),@Den VARCHAR(15)=NULL
+AS
+BEGIN
+ SET NOCOUNT ON;
+ SET XACT_ABORT ON;
+    IF USER_NAME()<>N''dbo'' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN (''GIAOVU''))
+        THROW 50100, N''Tài khoản bị khóa hoặc thiếu quyền.'', 1;
+ BEGIN TRY
+  BEGIN TRANSACTION;
+  IF @Tu=@Den THROW 50120,N''Lớp đích phải khác lớp nguồn.'',1;
+  IF @Den IS NOT NULL AND NOT EXISTS
+   (SELECT 1 FROM dbo.LopHocPhan a JOIN dbo.LopHocPhan b ON a.MaMon=b.MaMon
+    AND a.NamHoc=b.NamHoc AND a.HocKy=b.HocKy WHERE a.MaLHP=@Tu AND b.MaLHP=@Den)
+   THROW 50121,N''Phải cùng môn và học kỳ.'',1;
+  DELETE dbo.KetQuaHocTap WHERE MaSV=@MaSV AND MaLHP=@Tu AND DiemQT IS NULL AND DiemThi IS NULL;
+  IF @@ROWCOUNT<>1 THROW 50122,N''Không có đăng ký hoặc đã có điểm.'',1;
+  IF @Den IS NOT NULL
+   INSERT dbo.KetQuaHocTap(MaSV,MaLHP) VALUES(@MaSV,@Den);
+  COMMIT;
+ END TRY
+ BEGIN CATCH
+  IF XACT_STATE()<>0 ROLLBACK;
+  THROW;
+ END CATCH
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_LienHe66 @Email VARCHAR(150), @DienThoai VARCHAR(20)
+AS
+BEGIN
+ SET NOCOUNT ON;
+ IF EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro=''SV'')
+ BEGIN
+  IF DATALENGTH(@Email)>100 OR DATALENGTH(@DienThoai)>15 THROW 50123,N''Liên hệ quá dài.'',1;
+  UPDATE dbo.SinhVien SET Email=@Email,DienThoai=@DienThoai WHERE MaSV=(SELECT MaSV FROM dbo.v_Toi);
+ END
+ ELSE IF EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro=''GV'')
+  UPDATE dbo.GiangVien SET Email=@Email,DienThoai=@DienThoai WHERE MaGV=(SELECT MaGV FROM dbo.v_Toi);
+ ELSE THROW 50124,N''Không có hồ sơ cá nhân.'',1;
+END';
+ EXEC sys.sp_executesql N'CREATE OR ALTER PROCEDURE dbo.sp_TaoTaiKhoan
+ @TenDangNhap VARCHAR(40), @MatKhauHash VARCHAR(255), @VaiTro VARCHAR(15),
+ @MaSV VARCHAR(15)=NULL, @MaGV VARCHAR(15)=NULL
+AS
+BEGIN
+ SET XACT_ABORT ON;
+ SET NOCOUNT ON;
+ IF USER_NAME()<>''dbo'' THROW 50130,N''Chỉ chủ CSDL được cấp danh tính thử.'',1;
+ IF @TenDangNhap IS NULL OR LEFT(@TenDangNhap,4)<>''q66_''
+  OR @TenDangNhap COLLATE Latin1_General_100_BIN2 LIKE ''%[^a-z0-9_]%''
+  OR @VaiTro IS NULL OR @VaiTro NOT IN (''ADMIN'',''GIAOVU'',''GV'',''SV'')
+  THROW 50131,N''Tên hoặc vai trò không hợp lệ.'',1;
+ DECLARE @cmd NVARCHAR(500)=N''CREATE USER ''+QUOTENAME(@TenDangNhap)
+  +N'' WITHOUT LOGIN; ALTER ROLE ''+QUOTENAME(''q66_r_''+LOWER(@VaiTro))
+  +N'' ADD MEMBER ''+QUOTENAME(@TenDangNhap)+N'';'';
+ BEGIN TRY
+  BEGIN TRANSACTION;
+  INSERT dbo.TaiKhoan(TenDangNhap,MatKhauHash,VaiTro,MaSV,MaGV)
+  VALUES(@TenDangNhap,@MatKhauHash,@VaiTro,@MaSV,@MaGV);
+  EXEC sys.sp_executesql @cmd;
+  COMMIT;
+ END TRY
+ BEGIN CATCH
+  IF XACT_STATE()<>0 ROLLBACK;
+  THROW;
+ END CATCH
+END';
+ -- 04_demo
+ EXEC sys.sp_executesql N'BEGIN TRANSACTION;
+INSERT dbo.ChuyenNganh VALUES (''HTTT'',N''Hệ thống thông tin''),(''ATTT'',N''An toàn thông tin''),(''KTPM'',N''Kỹ thuật phần mềm''),(''TTNT'',N''Trí tuệ nhân tạo'');
+INSERT dbo.LopHanhChinh VALUES (''66HTTT1'',N''66HTTT1'',''HTTT'',N''66''),(''66HTTT2'',N''66HTTT2'',''HTTT'',N''66'');
+INSERT dbo.MonHoc VALUES (''CSDL'',N''Hệ quản trị cơ sở dữ liệu'',3),(''PTW'',N''Nền tảng phát triển web'',3);
+
+INSERT INTO dbo.GiangVien (MaGV, HoTen, Email)
+VALUES
+(N''GV01'', N''Nguyễn Minh Anh'', N''gv01@example.org''),
+(N''GV02'', N''Trần Hải Nam'', N''gv02@example.org'');
+INSERT INTO dbo.SinhVien (MaSV, HoTen, MaLopHC, Email)
+VALUES
+(N''SV01'', N''Dương Thế Sơn'', N''66HTTT1'', N''sv01@example.org''),
+(N''SV02'', N''Lê Phương Linh'', N''66HTTT1'', N''sv02@example.org''),
+(N''SV03'', N''Phạm Đức Huy'', N''66HTTT2'', N''sv03@example.org'');
+INSERT INTO dbo.TaiKhoan (TenDangNhap, MatKhauHash, VaiTro, MaSV, MaGV)
+VALUES
+(N''q66_admin'', ''DEMO_ONLY'', N''ADMIN'', NULL, NULL),
+(N''q66_giaovu'', ''DEMO_ONLY'', N''GIAOVU'', NULL, NULL),
+(N''q66_gv01'', ''DEMO_ONLY'', N''GV'', NULL, N''GV01''),
+(N''q66_gv02'', ''DEMO_ONLY'', N''GV'', NULL, N''GV02''),
+(N''q66_sv01'', ''DEMO_ONLY'', N''SV'', N''SV01'', NULL),
+(N''q66_sv02'', ''DEMO_ONLY'', N''SV'', N''SV02'', NULL),
+(N''q66_sv03'', ''DEMO_ONLY'', N''SV'', N''SV03'', NULL);
+INSERT INTO dbo.LopHocPhan (MaLHP, MaMon, MaGV, HocKy, NamHoc, SiSoToiDa)
+VALUES
+(N''HP01'', N''CSDL'', N''GV01'', 1, 2026, 40),
+(N''HP02'', N''CSDL'', N''GV02'', 1, 2026, 1),
+(N''HP03'', N''CSDL'', N''GV02'', 1, 2026, 30),
+(N''HP04'', N''PTW'', N''GV01'', 2, 2025, 30);
+INSERT INTO dbo.KetQuaHocTap (MaLHP, MaSV, DiemQT, DiemThi)
+VALUES
+(N''HP01'', N''SV01'', 8, 7.5),
+(N''HP01'', N''SV02'', NULL, NULL),
+(N''HP02'', N''SV03'', NULL, NULL),
+(N''HP04'', N''SV01'', 9, 8),
+(N''HP04'', N''SV02'', 6, 7);
+COMMIT;';
+ -- 05_roles
+ EXEC sys.sp_executesql N'CREATE ROLE q66_r_admin AUTHORIZATION dbo;
+GRANT SELECT ON dbo.v_Toi TO q66_r_admin;
+GRANT SELECT ON dbo.v_TaiKhoanChiTiet TO q66_r_admin;
+GRANT EXECUTE ON dbo.sp_User66 TO q66_r_admin;
+GRANT SELECT ON dbo.v_SinhVienChiTiet TO q66_r_admin;
+GRANT SELECT ON dbo.v_GiangVienChiTiet TO q66_r_admin;
+GRANT SELECT ON dbo.v_LopHocPhanChiTiet TO q66_r_admin;
+GRANT SELECT ON dbo.ChuyenNganh TO q66_r_admin;
+GRANT SELECT ON dbo.LopHanhChinh TO q66_r_admin;
+GRANT SELECT ON dbo.MonHoc TO q66_r_admin;
+GRANT EXECUTE ON dbo.sp_LuuSinhVien TO q66_r_admin;
+GRANT EXECUTE ON dbo.sp_LuuGiangVien TO q66_r_admin;
+GRANT EXECUTE ON dbo.sp_LuuMonHoc TO q66_r_admin;
+GRANT EXECUTE ON dbo.sp_LuuLopHocPhan TO q66_r_admin;
+CREATE ROLE q66_r_giaovu AUTHORIZATION dbo;
+GRANT SELECT ON dbo.v_Toi TO q66_r_giaovu;
+GRANT SELECT ON dbo.v_LopHocPhan TO q66_r_giaovu;
+GRANT EXECUTE ON dbo.sp_XepSinhVien TO q66_r_giaovu;
+GRANT EXECUTE ON dbo.sp_ThongKe TO q66_r_giaovu;
+GRANT SELECT ON dbo.v_SinhVienChiTiet TO q66_r_giaovu;
+GRANT SELECT ON dbo.v_GiangVienChiTiet TO q66_r_giaovu;
+GRANT SELECT ON dbo.v_LopHocPhanChiTiet TO q66_r_giaovu;
+GRANT SELECT ON dbo.ChuyenNganh TO q66_r_giaovu;
+GRANT SELECT ON dbo.LopHanhChinh TO q66_r_giaovu;
+GRANT SELECT ON dbo.MonHoc TO q66_r_giaovu;
+GRANT EXECUTE ON dbo.sp_LuuSinhVien TO q66_r_giaovu;
+GRANT EXECUTE ON dbo.sp_LuuGiangVien TO q66_r_giaovu;
+GRANT EXECUTE ON dbo.sp_LuuMonHoc TO q66_r_giaovu;
+GRANT EXECUTE ON dbo.sp_LuuLopHocPhan TO q66_r_giaovu;
+CREATE ROLE q66_r_gv AUTHORIZATION dbo;
+GRANT SELECT ON dbo.v_Toi TO q66_r_gv;
+GRANT SELECT ON dbo.v_LopHocPhan TO q66_r_gv;
+GRANT SELECT ON dbo.v_BangDiem TO q66_r_gv;
+GRANT EXECUTE ON dbo.sp_CapNhatDiem TO q66_r_gv;
+GRANT EXECUTE ON dbo.sp_ThongKe TO q66_r_gv;
+CREATE ROLE q66_r_sv AUTHORIZATION dbo;
+GRANT SELECT ON dbo.v_Toi TO q66_r_sv;
+GRANT SELECT ON dbo.v_LopHocPhan TO q66_r_sv;
+GRANT SELECT ON dbo.v_DiemCaNhan TO q66_r_sv;';
+ EXEC sys.sp_executesql N'GRANT SELECT ON dbo.v_HoSoCaNhan TO q66_r_sv,q66_r_gv;
+GRANT EXECUTE ON dbo.sp_ChuyenLop TO q66_r_giaovu;
+GRANT EXECUTE ON dbo.sp_LienHe66 TO q66_r_gv,q66_r_sv;';
+ -- 06_users
+ EXEC sys.sp_executesql N'CREATE USER q66_admin WITHOUT LOGIN;
+ALTER ROLE q66_r_admin ADD MEMBER q66_admin;
+CREATE USER q66_giaovu WITHOUT LOGIN;
+ALTER ROLE q66_r_giaovu ADD MEMBER q66_giaovu;
+CREATE USER q66_gv01 WITHOUT LOGIN;
+ALTER ROLE q66_r_gv ADD MEMBER q66_gv01;
+CREATE USER q66_gv02 WITHOUT LOGIN;
+ALTER ROLE q66_r_gv ADD MEMBER q66_gv02;
+CREATE USER q66_sv01 WITHOUT LOGIN;
+ALTER ROLE q66_r_sv ADD MEMBER q66_sv01;
+CREATE USER q66_sv02 WITHOUT LOGIN;
+ALTER ROLE q66_r_sv ADD MEMBER q66_sv02;
+CREATE USER q66_sv03 WITHOUT LOGIN;
+ALTER ROLE q66_r_sv ADD MEMBER q66_sv03;';
+ COMMIT;
+ PRINT N'Đã cài đặt. Chạy kiểm tra cấu trúc và nghiệp vụ.';
+END TRY
+BEGIN CATCH
+ IF XACT_STATE()<>0 ROLLBACK;
+ THROW;
+END CATCH;
+GO
+-- A1. Kiểm kê cấu trúc
+SELECT t.name AS Bang,c.column_id AS STT,c.name AS Cot,TYPE_NAME(c.user_type_id) AS Kieu,
+ c.max_length AS SoByte,c.precision,c.scale,c.is_nullable
+FROM sys.tables t JOIN sys.columns c ON c.object_id=t.object_id
+WHERE t.is_ms_shipped=0 AND t.name<>'sysdiagrams' ORDER BY t.name,c.column_id;
+SELECT name,OBJECT_NAME(parent_object_id) AS BangCon,OBJECT_NAME(referenced_object_id) AS BangCha FROM sys.foreign_keys;
+SELECT type_desc,name FROM sys.objects WHERE type IN ('V','P','FN','TR') AND is_ms_shipped=0 ORDER BY type_desc,name;
+-- A2. Số dòng sau khi nạp
+SELECT 'ChuyenNganh' AS Bang, COUNT(*) AS SoDong FROM dbo.ChuyenNganh UNION ALL
+SELECT 'LopHanhChinh' AS Bang, COUNT(*) AS SoDong FROM dbo.LopHanhChinh UNION ALL
+SELECT 'MonHoc' AS Bang, COUNT(*) AS SoDong FROM dbo.MonHoc UNION ALL
+SELECT 'GiangVien' AS Bang, COUNT(*) AS SoDong FROM dbo.GiangVien UNION ALL
+SELECT 'SinhVien' AS Bang, COUNT(*) AS SoDong FROM dbo.SinhVien UNION ALL
+SELECT 'TaiKhoan' AS Bang, COUNT(*) AS SoDong FROM dbo.TaiKhoan UNION ALL
+SELECT 'LopHocPhan' AS Bang, COUNT(*) AS SoDong FROM dbo.LopHocPhan UNION ALL
+SELECT 'KetQuaHocTap' AS Bang, COUNT(*) AS SoDong FROM dbo.KetQuaHocTap;
+-- A3. Vai trò và quyền
+SELECT r.name AS VaiTro,u.name AS TaiKhoan FROM sys.database_role_members m
+ JOIN sys.database_principals r ON r.principal_id=m.role_principal_id
+ JOIN sys.database_principals u ON u.principal_id=m.member_principal_id WHERE r.name LIKE 'q66%';
+SELECT USER_NAME(grantee_principal_id) AS VaiTro,permission_name,OBJECT_NAME(major_id) AS DoiTuong
+ FROM sys.database_permissions WHERE USER_NAME(grantee_principal_id) LIKE 'q66%' ORDER BY 1,2,3;
+GO
+-- B1. Chạy trên dữ liệu vừa cài, bằng dbo. Mỗi ca độc lập với giao dịch của ứng dụng.
+IF @@TRANCOUNT<>0 THROW 51000,N'Hãy mở cửa sổ mới.',1;
+DECLARE @kq TABLE (Ma VARCHAR(5), TinhHuong NVARCHAR(120), KetQua VARCHAR(8), ChiTiet NVARCHAR(350));
+DECLARE @err INT,@msg NVARCHAR(350),@ok BIT;
+
+-- T01. Tính điểm và xét đạt
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ SELECT dbo.fn_DiemTongKet(8,7.5) AS DiemTK;
+ IF dbo.fn_DiemTongKet(8,7.5)=7.7 AND dbo.fn_KetQua(5)=N'Đạt' AND dbo.fn_KetQua(4.9)=N'Chưa đạt' AND dbo.fn_KetQua(dbo.fn_DiemTongKet(NULL,7))=N'Chưa đủ điểm' SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T01',N'Tính điểm và xét đạt',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T02. Thêm, sửa và xóa SinhVien
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_LuuSinhVien 'THEM','SV99',@HoTen=N'Sinh viên thử',@Email='sv99@example.org',@MaLopHC='66HTTT1';
+ EXEC dbo.sp_LuuSinhVien 'SUA','SV99',@HoTen=N'Sinh viên thử',@Email='sv99@example.org',@MaLopHC='66HTTT1';
+ EXEC dbo.sp_LuuSinhVien 'XOA','SV99';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T02',N'Thêm, sửa và xóa SinhVien',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.SinhVien WHERE MaSV='SV99')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T03. Thêm, sửa và xóa GiangVien
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_LuuGiangVien 'THEM','GV99',@HoTen=N'Giảng viên thử',@Email='gv99@example.org';
+ EXEC dbo.sp_LuuGiangVien 'SUA','GV99',@HoTen=N'Giảng viên thử',@Email='gv99@example.org';
+ EXEC dbo.sp_LuuGiangVien 'XOA','GV99';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T03',N'Thêm, sửa và xóa GiangVien',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.GiangVien WHERE MaGV='GV99')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T04. Thêm, sửa và xóa MonHoc
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_LuuMonHoc 'THEM','MH99',@TenMon=N'Môn thử',@SoTinChi=2;
+ EXEC dbo.sp_LuuMonHoc 'SUA','MH99',@TenMon=N'Môn thử',@SoTinChi=2;
+ EXEC dbo.sp_LuuMonHoc 'XOA','MH99';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T04',N'Thêm, sửa và xóa MonHoc',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.MonHoc WHERE MaMon='MH99')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T05. Thêm, sửa và xóa LopHocPhan
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_LuuLopHocPhan 'THEM','HP99',@MaMon='CSDL',@MaGV='GV01',@HocKy=1,@NamHoc=2026,@SiSoToiDa=35;
+ EXEC dbo.sp_LuuLopHocPhan 'SUA','HP99',@MaMon='CSDL',@MaGV='GV01',@HocKy=1,@NamHoc=2026,@SiSoToiDa=35;
+ EXEC dbo.sp_LuuLopHocPhan 'XOA','HP99';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T05',N'Thêm, sửa và xóa LopHocPhan',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.LopHocPhan WHERE MaLHP='HP99')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T06. Giảng viên sửa điểm lớp của mình
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_gv01';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_CapNhatDiem 'SV01','HP01',9,8;
+ IF EXISTS(SELECT 1 FROM dbo.v_BangDiem WHERE MaSV='SV01' AND MaLHP='HP01' AND DiemQT=9) SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T06',N'Giảng viên sửa điểm lớp của mình',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T07. Từ chối sửa điểm lớp khác
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_gv01';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_CapNhatDiem 'SV03','HP02',8,7;
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T07',N'Từ chối sửa điểm lớp khác',CASE WHEN @err=50101 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T08. Chặn điểm 11
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_gv01';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_CapNhatDiem 'SV01','HP01',11,7;
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T08',N'Chặn điểm 11',CASE WHEN @err=50003 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T09. Sinh viên chỉ xem điểm của mình
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_sv01';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ SELECT * FROM dbo.v_DiemCaNhan;
+ IF (SELECT COUNT(*) FROM dbo.v_DiemCaNhan)=2 AND NOT EXISTS(SELECT 1 FROM dbo.v_DiemCaNhan WHERE MaSV<>'SV01') SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T09',N'Sinh viên chỉ xem điểm của mình',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T10. Sinh viên không được sửa bảng gốc
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_sv01';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC(N'UPDATE dbo.KetQuaHocTap SET DiemQT=10 WHERE MaSV=''SV01''');
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T10',N'Sinh viên không được sửa bảng gốc',CASE WHEN @err=229 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T11. Từ chối xếp trùng
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRY
+ EXEC dbo.sp_XepSinhVien 'SV01','HP01';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T11',N'Từ chối xếp trùng',CASE WHEN @err=50010 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T12. Từ chối xếp lớp đầy
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRY
+ EXEC dbo.sp_XepSinhVien 'SV01','HP02';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T12',N'Từ chối xếp lớp đầy',CASE WHEN @err=50011 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T13. Không giảm sức chứa dưới sĩ số
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ UPDATE dbo.LopHocPhan SET SiSoToiDa=1 WHERE MaLHP='HP01';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T13',N'Không giảm sức chứa dưới sĩ số',CASE WHEN @err=50007 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T14. Không thêm trực tiếp khi lớp đầy
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ INSERT dbo.KetQuaHocTap(MaSV,MaLHP) VALUES('SV01','HP02');
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T14',N'Không thêm trực tiếp khi lớp đầy',CASE WHEN @err=50006 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T15. Chuyển vào lớp đầy phải khôi phục lớp cũ
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRY
+ EXEC dbo.sp_ChuyenLop 'SV02','HP01','HP02';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T15',N'Chuyển vào lớp đầy phải khôi phục lớp cũ',CASE WHEN @err=50006 AND (@ok=1 OR @err<>0) AND (EXISTS(SELECT 1 FROM dbo.KetQuaHocTap WHERE MaSV='SV02' AND MaLHP='HP01')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T16. Khóa tài khoản thử trong giao dịch
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_admin';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_User66 'q66_sv01',0;
+ IF EXISTS(SELECT 1 FROM dbo.v_TaiKhoanChiTiet WHERE TenDangNhap='q66_sv01' AND HoatDong=0) SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T16',N'Khóa tài khoản thử trong giao dịch',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T17. Chặn liên kết tài khoản sai vai trò
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ INSERT dbo.TaiKhoan(TenDangNhap,MatKhauHash,VaiTro) VALUES('x','DEMO_ONLY','SV');
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T17',N'Chặn liên kết tài khoản sai vai trò',CASE WHEN @err=547 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T18. Ràng buộc điểm âm
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ UPDATE dbo.KetQuaHocTap SET DiemQT=-1 WHERE MaSV='SV01';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T18',N'Ràng buộc điểm âm',CASE WHEN @err=547 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T19. Khóa ngoại ngăn xóa sinh viên đang học
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ DELETE dbo.SinhVien WHERE MaSV='SV01';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T19',N'Khóa ngoại ngăn xóa sinh viên đang học',CASE WHEN @err=547 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T20. Xếp lớp hợp lệ trong giao dịch thử
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_XepSinhVien 'SV01','HP03';
+ IF EXISTS (SELECT 1 FROM dbo.KetQuaHocTap WHERE MaSV='SV01' AND MaLHP='HP03' AND DiemQT IS NULL) SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T20',N'Xếp lớp hợp lệ trong giao dịch thử',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.KetQuaHocTap WHERE MaSV='SV01' AND MaLHP='HP03')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T21. Cập nhật liên hệ cá nhân
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_sv01';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_LienHe66 'sv01_new@example.org','0900000000';
+ IF (SELECT Email FROM dbo.v_HoSoCaNhan)='sv01_new@example.org' SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T21',N'Cập nhật liên hệ cá nhân',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T22. Khóa ghép chặn trùng đăng ký
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ INSERT dbo.KetQuaHocTap(MaSV,MaLHP) VALUES('SV01','HP01');
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T22',N'Khóa ghép chặn trùng đăng ký',CASE WHEN @err=2627 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T23. Chặn ghi nhiều dòng vượt sức chứa
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ UPDATE dbo.LopHocPhan SET SiSoToiDa=1 WHERE MaLHP='HP03'; INSERT dbo.KetQuaHocTap(MaSV,MaLHP) VALUES('SV01','HP03'),('SV02','HP03');
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T23',N'Chặn ghi nhiều dòng vượt sức chứa',CASE WHEN @err=50006 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T24. Giảng viên chỉ xem các lớp được giao
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_gv02';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ SELECT * FROM dbo.v_LopHocPhan;
+ IF (SELECT COUNT(*) FROM dbo.v_LopHocPhan)=2 AND NOT EXISTS(SELECT 1 FROM dbo.v_LopHocPhan WHERE MaGV<>'GV02') SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T24',N'Giảng viên chỉ xem các lớp được giao',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+SELECT * FROM @kq ORDER BY Ma;
+SELECT COUNT(*) AS TongSo,SUM(CASE WHEN KetQua='PASS' THEN 1 ELSE 0 END) AS Dat FROM @kq;
+IF EXISTS(SELECT 1 FROM @kq WHERE KetQua='FAIL') THROW 51001,N'Có kiểm thử không đạt. Xem bảng chi tiết.',1;
+GO
+-- B2. Báo cáo sĩ số và kết quả
+EXEC dbo.sp_ThongKe;
+GO
diff --git a/qldiem66/database/01_schema.sql b/qldiem66/database/01_schema.sql
index 248568b..b8020a7 100644
--- a/qldiem66/database/01_schema.sql
+++ b/qldiem66/database/01_schema.sql
@@ -1,48 +1,111 @@
--- Chỉ dùng cho CSDL mới. Không xóa hay thay thế dữ liệu có sẵn.
-CREATE DATABASE qldiem66_demo CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-USE qldiem66_demo;
+﻿USE master;
+GO
+IF DB_ID(N'HocVu66_Nhom4') IS NOT NULL
+BEGIN
+ RAISERROR(N'CSDL đã tồn tại. Dừng để giữ dữ liệu. Đóng cửa sổ này, mở cửa sổ mới để chạy 07 hoặc 08.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+CREATE DATABASE [HocVu66_Nhom4] COLLATE Vietnamese_CI_AS;
+GO
+IF DB_ID(N'HocVu66_Nhom4') IS NULL SET NOEXEC ON;
+GO
+USE [HocVu66_Nhom4];
+GO
+IF DB_NAME()<>N'HocVu66_Nhom4'
+BEGIN
+ RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+SET ANSI_NULLS ON;
+SET ANSI_PADDING ON;
+SET ANSI_WARNINGS ON;
+SET ARITHABORT ON;
+SET CONCAT_NULL_YIELDS_NULL ON;
+SET QUOTED_IDENTIFIER ON;
+SET NUMERIC_ROUNDABORT OFF;
+SET NOCOUNT ON;
+SET XACT_ABORT ON;
+GO
+CREATE TABLE dbo.ChuyenNganh (
+    MaCN VARCHAR(10) NOT NULL,
+    TenCN NVARCHAR(100) NOT NULL UNIQUE,
+    CONSTRAINT PK_ChuyenNganh PRIMARY KEY (MaCN)
+);
+CREATE TABLE dbo.LopHanhChinh (
+    MaLopHC VARCHAR(15) NOT NULL,
+    TenLopHC NVARCHAR(50) NOT NULL,
+    MaCN VARCHAR(10) NOT NULL,
+    KhoaHoc NVARCHAR(20) NOT NULL,
+    CONSTRAINT PK_LopHanhChinh PRIMARY KEY (MaLopHC),
+    FOREIGN KEY (MaCN) REFERENCES dbo.ChuyenNganh(MaCN)
+);
+CREATE TABLE dbo.MonHoc (
+    MaMon VARCHAR(15) NOT NULL,
+    TenMon NVARCHAR(100) NOT NULL,
+    SoTinChi INT NOT NULL,
+    CONSTRAINT PK_MonHoc PRIMARY KEY (MaMon),
+    CONSTRAINT CK_MonHoc CHECK (SoTinChi>0)
+);
+CREATE TABLE dbo.GiangVien (
+    MaGV VARCHAR(15) NOT NULL,
+    HoTen NVARCHAR(100) NOT NULL,
+    Email VARCHAR(150) NOT NULL UNIQUE,
+    DienThoai VARCHAR(20) NULL,
+    BoMon NVARCHAR(100) NULL,
+    CONSTRAINT PK_GiangVien PRIMARY KEY (MaGV)
+);
+CREATE TABLE dbo.SinhVien (
+    MaSV VARCHAR(15) NOT NULL,
+    HoTen NVARCHAR(100) NOT NULL,
+    NgaySinh DATE NULL,
+    GioiTinh NVARCHAR(10) NULL,
+    Email VARCHAR(100) NOT NULL UNIQUE,
+    DienThoai VARCHAR(15) NULL,
+    DiaChi NVARCHAR(255) NULL,
+    MaLopHC VARCHAR(15) NOT NULL,
+    CONSTRAINT PK_SinhVien PRIMARY KEY (MaSV),
+    FOREIGN KEY (MaLopHC) REFERENCES dbo.LopHanhChinh(MaLopHC)
+);
+CREATE TABLE dbo.TaiKhoan (
+    TenDangNhap VARCHAR(40) NOT NULL,
+    MatKhauHash VARCHAR(255) NOT NULL,
+    VaiTro VARCHAR(15) NOT NULL,
+    MaSV VARCHAR(15) NULL,
+    MaGV VARCHAR(15) NULL,
+    HoatDong BIT NOT NULL DEFAULT (1),
+    CONSTRAINT PK_TaiKhoan PRIMARY KEY (TenDangNhap),
+    FOREIGN KEY (MaSV) REFERENCES dbo.SinhVien(MaSV),
+    FOREIGN KEY (MaGV) REFERENCES dbo.GiangVien(MaGV),
+    CONSTRAINT CK_TaiKhoan CHECK ((VaiTro='SV' AND MaSV IS NOT NULL AND MaGV IS NULL)
+      OR (VaiTro='GV' AND MaGV IS NOT NULL AND MaSV IS NULL)
+      OR (VaiTro IN ('ADMIN','GIAOVU') AND MaSV IS NULL AND MaGV IS NULL))
+);
+CREATE TABLE dbo.LopHocPhan (
+    MaLHP VARCHAR(15) NOT NULL,
+    MaMon VARCHAR(15) NOT NULL,
+    MaGV VARCHAR(15) NOT NULL,
+    HocKy INT NOT NULL,
+    NamHoc INT NOT NULL,
+    SiSoToiDa INT NOT NULL,
+    CONSTRAINT PK_LopHocPhan PRIMARY KEY (MaLHP),
+    FOREIGN KEY (MaMon) REFERENCES dbo.MonHoc(MaMon),
+    FOREIGN KEY (MaGV) REFERENCES dbo.GiangVien(MaGV),
+    CONSTRAINT CK_LopHocPhan CHECK (HocKy>0 AND SiSoToiDa>0)
+);
+CREATE TABLE dbo.KetQuaHocTap (
+    MaSV VARCHAR(15) NOT NULL,
+    MaLHP VARCHAR(15) NOT NULL,
+    DiemQT DECIMAL(4,2) NULL,
+    DiemThi DECIMAL(4,2) NULL,
+    CONSTRAINT PK_KetQuaHocTap PRIMARY KEY (MaSV, MaLHP),
+    FOREIGN KEY (MaSV) REFERENCES dbo.SinhVien(MaSV),
+    FOREIGN KEY (MaLHP) REFERENCES dbo.LopHocPhan(MaLHP),
+    CONSTRAINT CK_KetQuaHocTap CHECK ((DiemQT IS NULL OR DiemQT BETWEEN 0 AND 10) AND (DiemThi IS NULL OR DiemThi BETWEEN 0 AND 10))
+);
 
-CREATE TABLE GiangVien (
- MaGV VARCHAR(15) PRIMARY KEY, HoTen VARCHAR(100) NOT NULL,
- Email VARCHAR(150) NOT NULL UNIQUE,
- CHECK (CHAR_LENGTH(TRIM(HoTen))>0)
-) ENGINE=InnoDB;
-
-CREATE TABLE SinhVien (
- MaSV VARCHAR(15) PRIMARY KEY, HoTen VARCHAR(100) NOT NULL,
- LopHanhChinh VARCHAR(20) NOT NULL, Email VARCHAR(150) NOT NULL UNIQUE,
- CHECK (CHAR_LENGTH(TRIM(HoTen))>0 AND CHAR_LENGTH(TRIM(LopHanhChinh))>0)
-) ENGINE=InnoDB;
-
-CREATE TABLE TaiKhoan (
- TenDangNhap VARCHAR(40) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
- VaiTro ENUM('ADMIN','GIAOVU','GV','TK','SV') NOT NULL,
- MaSV VARCHAR(15) UNIQUE, MaGV VARCHAR(15) UNIQUE,
- HoatDong TINYINT NOT NULL DEFAULT 1 CHECK (HoatDong IN (0,1)),
- FOREIGN KEY (MaSV) REFERENCES SinhVien(MaSV),
- FOREIGN KEY (MaGV) REFERENCES GiangVien(MaGV),
- CHECK ((VaiTro='SV' AND MaSV IS NOT NULL AND MaGV IS NULL) OR
-        (VaiTro='GV' AND MaGV IS NOT NULL AND MaSV IS NULL) OR
-        (VaiTro IN ('ADMIN','GIAOVU','TK') AND MaGV IS NULL AND MaSV IS NULL))
-) ENGINE=InnoDB;
-
-CREATE TABLE LopHocPhan (
- MaLHP VARCHAR(15) PRIMARY KEY, MaMon VARCHAR(15) NOT NULL,
- TenMon VARCHAR(100) NOT NULL, MaGV VARCHAR(15) NOT NULL,
- HocKy TINYINT NOT NULL CHECK (HocKy BETWEEN 1 AND 3),
- NamBatDau SMALLINT NOT NULL CHECK (NamBatDau BETWEEN 2000 AND 2100),
- SiSoToiDa SMALLINT NOT NULL CHECK (SiSoToiDa BETWEEN 1 AND 500),
- TrangThai ENUM('MO','CHO_DUYET','DA_CONG_BO') NOT NULL DEFAULT 'MO',
- FOREIGN KEY (MaGV) REFERENCES GiangVien(MaGV),
- CHECK (CHAR_LENGTH(TRIM(TenMon))>0 AND TrangThai IN ('MO','CHO_DUYET','DA_CONG_BO'))
-) ENGINE=InnoDB;
-
-CREATE TABLE KetQuaHocTap (
- MaLHP VARCHAR(15) NOT NULL, MaSV VARCHAR(15) NOT NULL,
- DiemQT DECIMAL(4,2) NULL, DiemThi DECIMAL(4,2) NULL,
- PRIMARY KEY (MaLHP,MaSV),
- FOREIGN KEY (MaLHP) REFERENCES LopHocPhan(MaLHP),
- FOREIGN KEY (MaSV) REFERENCES SinhVien(MaSV),
- CHECK (DiemQT IS NULL OR DiemQT BETWEEN 0 AND 10),
- CHECK (DiemThi IS NULL OR DiemThi BETWEEN 0 AND 10)
-) ENGINE=InnoDB;
+CREATE UNIQUE INDEX UX_TK_SV ON dbo.TaiKhoan(MaSV) WHERE MaSV IS NOT NULL;
+CREATE UNIQUE INDEX UX_TK_GV ON dbo.TaiKhoan(MaGV) WHERE MaGV IS NOT NULL;
+CREATE INDEX IX_KQ_Lop ON dbo.KetQuaHocTap(MaLHP,MaSV);
+GO
diff --git a/qldiem66/database/02_logic.sql b/qldiem66/database/02_logic.sql
index b454789..5c488a4 100644
--- a/qldiem66/database/02_logic.sql
+++ b/qldiem66/database/02_logic.sql
@@ -1,115 +1,157 @@
-USE qldiem66_demo;
-SET sql_mode='STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';
-DELIMITER $$
-
--- USER() là danh tính thực của kết nối, khác CURRENT_USER() trong routine DEFINER.
-CREATE FUNCTION fn_Ten() RETURNS VARCHAR(40) CHARACTER SET ascii
-NOT DETERMINISTIC NO SQL SQL SECURITY DEFINER
-RETURN SUBSTRING_INDEX(USER(),'@',1)$$
-
-CREATE FUNCTION fn_VaiTro() RETURNS VARCHAR(12)
-NOT DETERMINISTIC READS SQL DATA SQL SECURITY DEFINER
-RETURN COALESCE((SELECT VaiTro FROM TaiKhoan WHERE TenDangNhap=fn_Ten() AND HoatDong=1),'')$$
-
-CREATE FUNCTION fn_DiemTongKet(q DECIMAL(4,2), t DECIMAL(4,2)) RETURNS DECIMAL(3,1)
-DETERMINISTIC NO SQL
-RETURN ROUND(q*0.4+t*0.6,1)$$
-
-CREATE FUNCTION fn_KetQua(d DECIMAL(3,1)) RETURNS VARCHAR(20) CHARACTER SET utf8mb4
-DETERMINISTIC NO SQL
-RETURN CASE WHEN d IS NULL THEN 'Chưa đủ điểm' WHEN d>=5 THEN 'Đạt' ELSE 'Chưa đạt' END$$
-
-CREATE FUNCTION fn_ChoTrong(p_lop VARCHAR(15)) RETURNS INT
-READS SQL DATA SQL SECURITY DEFINER
-RETURN (SELECT l.SiSoToiDa-(SELECT COUNT(*) FROM KetQuaHocTap k WHERE k.MaLHP=p_lop)
-        FROM LopHocPhan l WHERE l.MaLHP=p_lop)$$
-
-CREATE SQL SECURITY DEFINER VIEW v_Toi AS
- SELECT a.TenDangNhap,a.VaiTro,a.MaGV,a.MaSV,
- COALESCE(g.HoTen,s.HoTen,CASE a.VaiTro WHEN 'ADMIN' THEN 'Quản trị viên'
- WHEN 'GIAOVU' THEN 'Giáo vụ khoa' ELSE 'Trưởng khoa' END) AS HoTen
- FROM TaiKhoan a LEFT JOIN GiangVien g ON a.MaGV=g.MaGV
- LEFT JOIN SinhVien s ON a.MaSV=s.MaSV
- WHERE a.TenDangNhap=fn_Ten() AND a.HoatDong=1$$
-
-CREATE SQL SECURITY DEFINER VIEW v_TaiKhoan AS
- SELECT a.TenDangNhap,a.VaiTro,a.MaGV,a.MaSV,a.HoatDong,COALESCE(g.HoTen,s.HoTen,'') AS HoTen
- FROM TaiKhoan a LEFT JOIN GiangVien g ON a.MaGV=g.MaGV
- LEFT JOIN SinhVien s ON a.MaSV=s.MaSV WHERE fn_VaiTro()='ADMIN'$$
-
-CREATE SQL SECURITY DEFINER VIEW v_LopHocPhan AS
- SELECT l.*,g.HoTen AS GiangVien,l.SiSoToiDa-fn_ChoTrong(l.MaLHP) AS SiSo
- FROM LopHocPhan l JOIN GiangVien g ON l.MaGV=g.MaGV JOIN v_Toi a ON 1=1
- WHERE a.VaiTro='GIAOVU' OR (a.VaiTro='GV' AND a.MaGV=l.MaGV)
- OR (a.VaiTro='TK' AND l.TrangThai IN ('CHO_DUYET','DA_CONG_BO'))$$
-
-CREATE SQL SECURITY DEFINER VIEW v_BangDiem AS
- SELECT k.MaLHP,k.MaSV,s.HoTen,s.LopHanhChinh,
- IF(fn_VaiTro()='GIAOVU',NULL,k.DiemQT) AS DiemQT,
- IF(fn_VaiTro()='GIAOVU',NULL,k.DiemThi) AS DiemThi,
- IF(fn_VaiTro()='GIAOVU',NULL,fn_DiemTongKet(k.DiemQT,k.DiemThi)) AS DiemTK
- FROM KetQuaHocTap k JOIN SinhVien s ON k.MaSV=s.MaSV
- JOIN v_LopHocPhan l ON k.MaLHP=l.MaLHP$$
-
-CREATE SQL SECURITY DEFINER VIEW v_DiemCaNhan AS
- SELECT k.MaSV,k.MaLHP,l.MaMon,l.TenMon,l.HocKy,l.NamBatDau,g.HoTen AS GiangVien,
- k.DiemQT,k.DiemThi,fn_DiemTongKet(k.DiemQT,k.DiemThi) AS DiemTK,
- fn_KetQua(fn_DiemTongKet(k.DiemQT,k.DiemThi)) AS KetQua
- FROM KetQuaHocTap k JOIN LopHocPhan l ON k.MaLHP=l.MaLHP
- JOIN GiangVien g ON g.MaGV=l.MaGV JOIN v_Toi a ON a.MaSV=k.MaSV
- WHERE a.VaiTro='SV' AND l.TrangThai='DA_CONG_BO'$$
-
-CREATE TRIGGER tr_TaiKhoan BEFORE UPDATE ON TaiKhoan FOR EACH ROW
+﻿USE [HocVu66_Nhom4];
+GO
+IF DB_NAME()<>N'HocVu66_Nhom4'
 BEGIN
- IF OLD.TenDangNhap=fn_Ten() AND (NEW.HoatDong=0 OR NEW.VaiTro<>OLD.VaiTro) THEN
-   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không tự khóa hoặc đổi quyền của mình.';
- END IF;
-END$$
-
-CREATE TRIGGER tr_TrangThai BEFORE UPDATE ON LopHocPhan FOR EACH ROW
+ RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+SET ANSI_NULLS ON;
+SET ANSI_PADDING ON;
+SET ANSI_WARNINGS ON;
+SET ARITHABORT ON;
+SET CONCAT_NULL_YIELDS_NULL ON;
+SET QUOTED_IDENTIFIER ON;
+SET NUMERIC_ROUNDABORT OFF;
+SET NOCOUNT ON;
+SET XACT_ABORT ON;
+GO
+CREATE OR ALTER FUNCTION dbo.fn_DiemTongKet
+    (@DiemQT DECIMAL(4,2), @DiemThi DECIMAL(4,2))
+RETURNS DECIMAL(4,1)
+AS
 BEGIN
- IF OLD.TrangThai='DA_CONG_BO' OR (OLD.TrangThai='MO' AND NEW.TrangThai='DA_CONG_BO')
- OR (OLD.TrangThai='CHO_DUYET' AND NEW.TrangThai NOT IN ('MO','DA_CONG_BO')) THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không được chuyển trạng thái này.';
- END IF;
- IF NEW.TrangThai IN ('CHO_DUYET','DA_CONG_BO') AND
- (NOT EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaLHP=OLD.MaLHP)
- OR EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaLHP=OLD.MaLHP AND (DiemQT IS NULL OR DiemThi IS NULL))) THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lớp rỗng hoặc còn sinh viên chưa đủ điểm.';
- END IF;
- IF NEW.MaGV<>OLD.MaGV AND EXISTS(SELECT 1 FROM KetQuaHocTap
- WHERE MaLHP=OLD.MaLHP AND (DiemQT IS NOT NULL OR DiemThi IS NOT NULL)) THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lớp đã có điểm, không thể đổi giảng viên.';
- END IF;
- IF NEW.SiSoToiDa<(SELECT COUNT(*) FROM KetQuaHocTap WHERE MaLHP=OLD.MaLHP) THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sức chứa nhỏ hơn sĩ số thực tế.';
- END IF;
-END$$
-
-CREATE TRIGGER tr_XepLop BEFORE INSERT ON KetQuaHocTap FOR EACH ROW
+    IF @DiemQT IS NULL OR @DiemThi IS NULL RETURN NULL;
+    RETURN CAST(ROUND(@DiemQT * 0.4 + @DiemThi * 0.6, 1)
+                AS DECIMAL(4,1));
+END
+GO
+CREATE OR ALTER FUNCTION dbo.fn_KetQua
+    (@DiemTongKet DECIMAL(4,1))
+RETURNS NVARCHAR(15)
+AS
 BEGIN
- IF NOT EXISTS(SELECT 1 FROM LopHocPhan WHERE MaLHP=NEW.MaLHP AND TrangThai='MO') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lớp chưa mở hoặc đã khóa.';
- END IF;
- IF fn_ChoTrong(NEW.MaLHP)<=0 THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lớp đã đủ sĩ số.';
- END IF;
-END$$
-
-CREATE TRIGGER tr_KhoaDiem BEFORE UPDATE ON KetQuaHocTap FOR EACH ROW
+    RETURN CASE
+        WHEN @DiemTongKet IS NULL THEN N'Chưa đủ điểm'
+        WHEN @DiemTongKet >= 5.0 THEN N'Đạt'
+        ELSE N'Chưa đạt'
+    END;
+END
+GO
+CREATE OR ALTER VIEW dbo.v_SinhVienChiTiet
+AS
+SELECT s.MaSV, s.HoTen, s.NgaySinh, s.GioiTinh,
+       s.Email, s.DienThoai, s.DiaChi,
+       l.MaLopHC, l.TenLopHC, c.MaCN, c.TenCN
+FROM dbo.SinhVien AS s
+JOIN dbo.LopHanhChinh AS l ON l.MaLopHC = s.MaLopHC
+JOIN dbo.ChuyenNganh AS c ON c.MaCN = l.MaCN;
+GO
+CREATE OR ALTER VIEW dbo.v_LopHocPhanChiTiet
+AS
+SELECT l.MaLHP, l.MaMon, m.TenMon, m.SoTinChi,
+       l.MaGV, g.HoTen AS TenGiangVien,
+       l.HocKy, l.NamHoc, l.SiSoToiDa
+FROM dbo.LopHocPhan AS l
+JOIN dbo.MonHoc AS m ON m.MaMon = l.MaMon
+JOIN dbo.GiangVien AS g ON g.MaGV = l.MaGV;
+GO
+CREATE OR ALTER VIEW dbo.v_KetQuaHocTap
+AS
+SELECT k.MaSV, s.HoTen, k.MaLHP,
+       l.MaMon, m.TenMon, l.MaGV, l.HocKy, l.NamHoc,
+       k.DiemQT, k.DiemThi
+FROM dbo.KetQuaHocTap AS k
+JOIN dbo.SinhVien AS s ON s.MaSV = k.MaSV
+JOIN dbo.LopHocPhan AS l ON l.MaLHP = k.MaLHP
+JOIN dbo.MonHoc AS m ON m.MaMon = l.MaMon;
+GO
+CREATE OR ALTER TRIGGER dbo.tr_KetQuaHocTap_KiemTra
+ON dbo.KetQuaHocTap
+AFTER INSERT, UPDATE
+AS
 BEGIN
- IF OLD.MaLHP<>NEW.MaLHP OR OLD.MaSV<>NEW.MaSV OR
- NOT EXISTS(SELECT 1 FROM LopHocPhan WHERE MaLHP=OLD.MaLHP AND TrangThai='MO') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bảng điểm đã khóa hoặc mã bị đổi.';
- END IF;
-END$$
-
-CREATE TRIGGER tr_RutLop BEFORE DELETE ON KetQuaHocTap FOR EACH ROW
+    SET NOCOUNT ON;
+    IF EXISTS (
+        SELECT 1 FROM inserted
+        WHERE DiemQT NOT BETWEEN 0 AND 10
+           OR DiemThi NOT BETWEEN 0 AND 10
+    )
+        THROW 50005, N'Điểm phải nằm trong khoảng 0 đến 10.', 1;
+ 
+    DECLARE @SoLop BIGINT;
+    SELECT @SoLop = COUNT_BIG(*)
+    FROM dbo.LopHocPhan AS l WITH (UPDLOCK, HOLDLOCK)
+    JOIN (SELECT DISTINCT MaLHP FROM inserted) AS i
+      ON i.MaLHP = l.MaLHP;
+ 
+    IF EXISTS (
+        SELECT 1 FROM dbo.LopHocPhan AS l
+        JOIN (SELECT DISTINCT MaLHP FROM inserted) AS i
+          ON i.MaLHP = l.MaLHP
+        WHERE (SELECT COUNT_BIG(*) FROM dbo.KetQuaHocTap AS k
+               WHERE k.MaLHP = l.MaLHP) > l.SiSoToiDa
+    )
+        THROW 50006, N'Lớp đã vượt sĩ số tối đa.', 1;
+END
+GO
+CREATE OR ALTER TRIGGER dbo.tr_LopHocPhan_KiemTraSiSo
+ON dbo.LopHocPhan
+AFTER UPDATE
+AS
 BEGIN
- IF OLD.DiemQT IS NOT NULL OR OLD.DiemThi IS NOT NULL OR
- NOT EXISTS(SELECT 1 FROM LopHocPhan WHERE MaLHP=OLD.MaLHP AND TrangThai='MO') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không thể rút khi đã có điểm hoặc lớp đã khóa.';
- END IF;
-END$$
-
-DELIMITER ;
+    SET NOCOUNT ON;
+    IF UPDATE(SiSoToiDa) AND EXISTS (
+        SELECT 1 FROM inserted AS i
+        WHERE i.SiSoToiDa < 1 OR
+              i.SiSoToiDa < (
+                  SELECT COUNT_BIG(*)
+                  FROM dbo.KetQuaHocTap AS k
+                  WHERE k.MaLHP = i.MaLHP
+              )
+    )
+        THROW 50007, N'Sĩ số tối đa không hợp lệ.', 1;
+END
+GO
+
+CREATE OR ALTER FUNCTION dbo.fn_ChoTrong(@MaLHP VARCHAR(15))
+RETURNS INT AS
+BEGIN
+    RETURN (SELECT l.SiSoToiDa-COUNT(k.MaSV)
+        FROM dbo.LopHocPhan l LEFT JOIN dbo.KetQuaHocTap k ON l.MaLHP=k.MaLHP
+        WHERE l.MaLHP=@MaLHP GROUP BY l.SiSoToiDa);
+END
+GO
+CREATE OR ALTER VIEW dbo.v_TaiKhoanChiTiet AS
+SELECT t.TenDangNhap,t.VaiTro,t.MaGV,t.MaSV,t.HoatDong,COALESCE(s.HoTen,g.HoTen) AS HoTen
+FROM dbo.TaiKhoan t LEFT JOIN dbo.SinhVien s ON s.MaSV=t.MaSV
+LEFT JOIN dbo.GiangVien g ON g.MaGV=t.MaGV;
+GO
+CREATE OR ALTER VIEW dbo.v_GiangVienChiTiet AS
+SELECT g.*, (SELECT COUNT(*) FROM dbo.LopHocPhan l WHERE l.MaGV=g.MaGV) AS SoLop
+FROM dbo.GiangVien g;
+GO
+CREATE OR ALTER VIEW dbo.v_Toi AS
+SELECT * FROM dbo.v_TaiKhoanChiTiet WHERE TenDangNhap=USER_NAME() AND HoatDong=1;
+GO
+CREATE OR ALTER VIEW dbo.v_DiemCaNhan AS
+SELECT k.*,dbo.fn_DiemTongKet(k.DiemQT,k.DiemThi) AS DiemTK,
+ dbo.fn_KetQua(dbo.fn_DiemTongKet(k.DiemQT,k.DiemThi)) AS KetQua
+FROM dbo.v_KetQuaHocTap k JOIN dbo.v_Toi t ON t.MaSV=k.MaSV AND t.VaiTro='SV';
+GO
+CREATE OR ALTER VIEW dbo.v_BangDiem AS
+SELECT k.* FROM dbo.v_KetQuaHocTap k JOIN dbo.v_Toi t ON k.MaGV=t.MaGV AND t.VaiTro='GV';
+GO
+CREATE OR ALTER VIEW dbo.v_LopHocPhan AS
+SELECT l.* FROM dbo.v_LopHocPhanChiTiet l CROSS JOIN dbo.v_Toi t
+WHERE t.VaiTro='GIAOVU' OR t.MaGV=l.MaGV OR EXISTS
+(SELECT 1 FROM dbo.KetQuaHocTap k WHERE k.MaLHP=l.MaLHP AND k.MaSV=t.MaSV);
+GO
+
+CREATE OR ALTER VIEW dbo.v_HoSoCaNhan AS
+SELECT t.TenDangNhap,t.VaiTro,t.HoTen,t.MaSV,t.MaGV,
+ COALESCE(g.Email,s.Email) AS Email, COALESCE(g.DienThoai,s.DienThoai) AS DienThoai,
+ g.BoMon,s.MaLopHC,s.NgaySinh,s.GioiTinh,s.DiaChi
+FROM dbo.v_Toi t LEFT JOIN dbo.GiangVien g ON g.MaGV=t.MaGV
+LEFT JOIN dbo.SinhVien s ON s.MaSV=t.MaSV;
+GO
diff --git a/qldiem66/database/03_procedures.sql b/qldiem66/database/03_procedures.sql
index fa58b1d..fb4649c 100644
--- a/qldiem66/database/03_procedures.sql
+++ b/qldiem66/database/03_procedures.sql
@@ -1,274 +1,343 @@
-USE qldiem66_demo;
-DELIMITER $$
-
-CREATE PROCEDURE sp_TaiKhoan(p_ten VARCHAR(40) CHARACTER SET ascii, p_bat INT)
-SQL SECURITY DEFINER
+﻿USE [HocVu66_Nhom4];
+GO
+IF DB_NAME()<>N'HocVu66_Nhom4'
 BEGIN
- DECLARE EXIT HANDLER FOR SQLEXCEPTION
- BEGIN
-  ROLLBACK;
-  RESIGNAL;
- END;
- SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
- START TRANSACTION;
- IF fn_VaiTro() NOT IN ('ADMIN') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bạn không có quyền làm việc này.';
- END IF;
- IF BINARY LOWER(p_ten)=BINARY fn_Ten() OR p_bat IS NULL OR p_bat NOT IN (0,1)
- OR NOT EXISTS(SELECT 1 FROM TaiKhoan WHERE TenDangNhap=p_ten) THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tài khoản không hợp lệ hoặc là chính bạn.';
- END IF;
- UPDATE TaiKhoan SET HoatDong=p_bat WHERE TenDangNhap=p_ten;
- COMMIT;
-END$$
-
-CREATE PROCEDURE sp_HoSo(p_loai VARCHAR(4))
-SQL SECURITY DEFINER
+ RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+SET ANSI_NULLS ON;
+SET ANSI_PADDING ON;
+SET ANSI_WARNINGS ON;
+SET ARITHABORT ON;
+SET CONCAT_NULL_YIELDS_NULL ON;
+SET QUOTED_IDENTIFIER ON;
+SET NUMERIC_ROUNDABORT OFF;
+SET NOCOUNT ON;
+SET XACT_ABORT ON;
+GO
+CREATE OR ALTER PROCEDURE dbo.sp_LuuSinhVien
+    @ThaoTac VARCHAR(4),
+    @MaSV VARCHAR(15),
+    @HoTen NVARCHAR(100) = NULL,
+    @NgaySinh DATE = NULL,
+    @GioiTinh NVARCHAR(10) = NULL,
+    @Email VARCHAR(100) = NULL,
+    @DienThoai VARCHAR(15) = NULL,
+    @DiaChi NVARCHAR(255) = NULL,
+    @MaLopHC VARCHAR(15) = NULL
+AS
 BEGIN
- IF fn_VaiTro() NOT IN ('GIAOVU') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bạn không có quyền làm việc này.';
- END IF;
- IF p_loai='GV' THEN
-  SELECT * FROM GiangVien ORDER BY MaGV;
- ELSEIF p_loai='SV' THEN
-  SELECT * FROM SinhVien ORDER BY MaSV;
- ELSE
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Loại hồ sơ không hợp lệ.';
- END IF;
-END$$
-
-CREATE PROCEDURE sp_LuuGV(p_ma VARCHAR(15), p_ten VARCHAR(100), p_mail VARCHAR(150), p_sua TINYINT)
-SQL SECURITY DEFINER
+    SET NOCOUNT ON;
+    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('GIAOVU','ADMIN'))
+        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
+    IF @ThaoTac IS NULL OR @ThaoTac NOT IN ('THEM','SUA','XOA')
+        THROW 50001, N'Thao tác không hợp lệ.', 1;
+ 
+    IF @ThaoTac = 'THEM'
+        INSERT INTO dbo.SinhVien (MaSV, HoTen, NgaySinh,
+            GioiTinh, Email, DienThoai,
+            DiaChi, MaLopHC)
+        VALUES (@MaSV, @HoTen, @NgaySinh,
+            @GioiTinh, @Email, @DienThoai,
+            @DiaChi, @MaLopHC);
+    ELSE IF @ThaoTac = 'SUA'
+    BEGIN
+        UPDATE dbo.SinhVien
+        SET HoTen = @HoTen,
+            NgaySinh = @NgaySinh,
+            GioiTinh = @GioiTinh,
+            Email = @Email,
+            DienThoai = @DienThoai,
+            DiaChi = @DiaChi,
+            MaLopHC = @MaLopHC
+        WHERE MaSV = @MaSV;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N'Không tìm thấy bản ghi.', 1;
+    END
+    ELSE
+    BEGIN
+        DELETE FROM dbo.SinhVien WHERE MaSV = @MaSV;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N'Không tìm thấy bản ghi.', 1;
+    END
+END
+GO
+CREATE OR ALTER PROCEDURE dbo.sp_LuuGiangVien
+    @ThaoTac VARCHAR(4),
+    @MaGV VARCHAR(15),
+    @HoTen NVARCHAR(100) = NULL,
+    @Email VARCHAR(150) = NULL,
+    @DienThoai VARCHAR(20) = NULL,
+    @BoMon NVARCHAR(100) = NULL
+AS
 BEGIN
- DECLARE EXIT HANDLER FOR SQLEXCEPTION
- BEGIN
-  ROLLBACK;
-  RESIGNAL;
- END;
- SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
- START TRANSACTION;
- IF fn_VaiTro() NOT IN ('GIAOVU') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bạn không có quyền làm việc này.';
- END IF;
- IF p_ma NOT REGEXP '^[A-Za-z0-9_]{1,15}$' OR p_mail NOT LIKE '%_@_%._%' THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Kiểm tra mã và địa chỉ email.';
- END IF;
- IF p_sua=1 THEN
-  IF NOT EXISTS(SELECT 1 FROM GiangVien WHERE MaGV=p_ma) THEN
-   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không tìm thấy hồ sơ.';
-  END IF;
-  UPDATE GiangVien SET HoTen=TRIM(p_ten),Email=p_mail WHERE MaGV=p_ma;
- ELSE
-  INSERT INTO GiangVien(MaGV,HoTen,Email)
-  VALUES(UPPER(p_ma),TRIM(p_ten),p_mail);
- END IF;
- COMMIT;
-END$$
-
-CREATE PROCEDURE sp_LuuSV(p_ma VARCHAR(15), p_ten VARCHAR(100), p_mail VARCHAR(150), p_hc VARCHAR(20), p_sua TINYINT)
-SQL SECURITY DEFINER
+    SET NOCOUNT ON;
+    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('GIAOVU','ADMIN'))
+        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
+    IF @ThaoTac IS NULL OR @ThaoTac NOT IN ('THEM','SUA','XOA')
+        THROW 50001, N'Thao tác không hợp lệ.', 1;
+ 
+    IF @ThaoTac = 'THEM'
+        INSERT INTO dbo.GiangVien (MaGV, HoTen, Email,
+            DienThoai, BoMon)
+        VALUES (@MaGV, @HoTen, @Email,
+            @DienThoai, @BoMon);
+    ELSE IF @ThaoTac = 'SUA'
+    BEGIN
+        UPDATE dbo.GiangVien
+        SET HoTen = @HoTen,
+            Email = @Email,
+            DienThoai = @DienThoai,
+            BoMon = @BoMon
+        WHERE MaGV = @MaGV;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N'Không tìm thấy bản ghi.', 1;
+    END
+    ELSE
+    BEGIN
+        DELETE FROM dbo.GiangVien WHERE MaGV = @MaGV;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N'Không tìm thấy bản ghi.', 1;
+    END
+END
+GO
+CREATE OR ALTER PROCEDURE dbo.sp_LuuMonHoc
+    @ThaoTac VARCHAR(4),
+    @MaMon VARCHAR(15),
+    @TenMon NVARCHAR(100) = NULL,
+    @SoTinChi INT = NULL
+AS
 BEGIN
- DECLARE EXIT HANDLER FOR SQLEXCEPTION
- BEGIN
-  ROLLBACK;
-  RESIGNAL;
- END;
- SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
- START TRANSACTION;
- IF fn_VaiTro() NOT IN ('GIAOVU') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bạn không có quyền làm việc này.';
- END IF;
- IF p_ma NOT REGEXP '^[A-Za-z0-9_]{1,15}$' OR p_mail NOT LIKE '%_@_%._%' THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Kiểm tra mã và địa chỉ email.';
- END IF;
- IF p_sua=1 THEN
-  IF NOT EXISTS(SELECT 1 FROM SinhVien WHERE MaSV=p_ma) THEN
-   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không tìm thấy hồ sơ.';
-  END IF;
-  UPDATE SinhVien SET HoTen=TRIM(p_ten),Email=p_mail,LopHanhChinh=p_hc WHERE MaSV=p_ma;
- ELSE
-  INSERT INTO SinhVien(MaSV,HoTen,Email,LopHanhChinh)
-  VALUES(UPPER(p_ma),TRIM(p_ten),p_mail,p_hc);
- END IF;
- COMMIT;
-END$$
-
-CREATE PROCEDURE sp_Lop(p_lop VARCHAR(15), p_mon VARCHAR(15), p_ten VARCHAR(100), p_gv VARCHAR(15), p_ky INT, p_nam INT, p_max INT, p_sua TINYINT)
-SQL SECURITY DEFINER
+    SET NOCOUNT ON;
+    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('GIAOVU','ADMIN'))
+        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
+    IF @ThaoTac IS NULL OR @ThaoTac NOT IN ('THEM','SUA','XOA')
+        THROW 50001, N'Thao tác không hợp lệ.', 1;
+ 
+    IF @ThaoTac = 'THEM'
+        INSERT INTO dbo.MonHoc (MaMon, TenMon, SoTinChi)
+        VALUES (@MaMon, @TenMon, @SoTinChi);
+    ELSE IF @ThaoTac = 'SUA'
+    BEGIN
+        UPDATE dbo.MonHoc
+        SET TenMon = @TenMon,
+            SoTinChi = @SoTinChi
+        WHERE MaMon = @MaMon;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N'Không tìm thấy bản ghi.', 1;
+    END
+    ELSE
+    BEGIN
+        DELETE FROM dbo.MonHoc WHERE MaMon = @MaMon;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N'Không tìm thấy bản ghi.', 1;
+    END
+END
+GO
+CREATE OR ALTER PROCEDURE dbo.sp_LuuLopHocPhan
+    @ThaoTac VARCHAR(4),
+    @MaLHP VARCHAR(15),
+    @MaMon VARCHAR(15) = NULL,
+    @MaGV VARCHAR(15) = NULL,
+    @HocKy INT = NULL,
+    @NamHoc INT = NULL,
+    @SiSoToiDa INT = NULL
+AS
 BEGIN
- DECLARE st VARCHAR(20) DEFAULT NULL;
- DECLARE EXIT HANDLER FOR SQLEXCEPTION
- BEGIN
-  ROLLBACK;
-  RESIGNAL;
- END;
- SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
- START TRANSACTION;
- IF fn_VaiTro() NOT IN ('GIAOVU') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bạn không có quyền làm việc này.';
- END IF;
- IF p_lop NOT REGEXP '^[A-Za-z0-9_]{1,15}$' OR p_mon NOT REGEXP '^[A-Za-z0-9_]{1,15}$' THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Mã lớp hoặc môn không hợp lệ.';
- END IF;
- IF p_sua=1 THEN
- SELECT TrangThai INTO st FROM LopHocPhan WHERE MaLHP=p_lop FOR UPDATE;
- IF st IS NULL OR st<>'MO' THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Chỉ thao tác trên lớp đang mở.';
- END IF;
-  UPDATE LopHocPhan SET MaGV=p_gv,SiSoToiDa=p_max WHERE MaLHP=p_lop;
- ELSE
-  IF EXISTS(SELECT 1 FROM LopHocPhan WHERE MaMon=p_mon AND TenMon<>TRIM(p_ten)) THEN
-   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tên môn chưa khớp mã môn hiện có.';
-  END IF;
-  INSERT INTO LopHocPhan(MaLHP,MaMon,TenMon,MaGV,HocKy,NamBatDau,SiSoToiDa)
-  VALUES(UPPER(p_lop),UPPER(p_mon),TRIM(p_ten),p_gv,p_ky,p_nam,p_max);
- END IF;
- COMMIT;
-END$$
-
-CREATE PROCEDURE sp_Xep(p_lop VARCHAR(15), p_sv VARCHAR(15), p_lenh VARCHAR(8))
-SQL SECURITY DEFINER
+    SET NOCOUNT ON;
+    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('GIAOVU','ADMIN'))
+        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
+    IF @ThaoTac IS NULL OR @ThaoTac NOT IN ('THEM','SUA','XOA')
+        THROW 50001, N'Thao tác không hợp lệ.', 1;
+ 
+    IF @ThaoTac = 'THEM'
+        INSERT INTO dbo.LopHocPhan (MaLHP, MaMon, MaGV,
+            HocKy, NamHoc, SiSoToiDa)
+        VALUES (@MaLHP, @MaMon, @MaGV,
+            @HocKy, @NamHoc, @SiSoToiDa);
+    ELSE IF @ThaoTac = 'SUA'
+    BEGIN
+        UPDATE dbo.LopHocPhan
+        SET MaMon = @MaMon,
+            MaGV = @MaGV,
+            HocKy = @HocKy,
+            NamHoc = @NamHoc,
+            SiSoToiDa = @SiSoToiDa
+        WHERE MaLHP = @MaLHP;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N'Không tìm thấy bản ghi.', 1;
+    END
+    ELSE
+    BEGIN
+        DELETE FROM dbo.LopHocPhan WHERE MaLHP = @MaLHP;
+        IF @@ROWCOUNT = 0
+            THROW 50002, N'Không tìm thấy bản ghi.', 1;
+    END
+END
+GO
+CREATE OR ALTER PROCEDURE dbo.sp_CapNhatDiem
+    @MaSV VARCHAR(15), @MaLHP VARCHAR(15),
+    @DiemQT DECIMAL(4,2), @DiemThi DECIMAL(4,2)
+AS
 BEGIN
- DECLARE st VARCHAR(20) DEFAULT NULL;
- DECLARE EXIT HANDLER FOR SQLEXCEPTION
- BEGIN
-  ROLLBACK;
-  RESIGNAL;
- END;
- SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
- START TRANSACTION;
- IF fn_VaiTro() NOT IN ('GIAOVU') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bạn không có quyền làm việc này.';
- END IF;
- SELECT TrangThai INTO st FROM LopHocPhan WHERE MaLHP=p_lop FOR UPDATE;
- IF st IS NULL OR st<>'MO' THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Chỉ thao tác trên lớp đang mở.';
- END IF;
- IF p_lenh='THEM' THEN
-  IF EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaLHP=p_lop AND MaSV=p_sv) THEN
-   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sinh viên đã có trong lớp.';
-  END IF;
-  INSERT INTO KetQuaHocTap(MaLHP,MaSV) VALUES(p_lop,p_sv);
- ELSEIF p_lenh='RUT' THEN
-  DELETE FROM KetQuaHocTap WHERE MaLHP=p_lop AND MaSV=p_sv;
-  IF ROW_COUNT()=0 THEN
-   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sinh viên không thuộc lớp.';
-  END IF;
- ELSE
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Thao tác không hợp lệ.';
- END IF;
- COMMIT;
-END$$
-
-CREATE PROCEDURE sp_ChuyenLop(p_cu VARCHAR(15), p_moi VARCHAR(15), p_sv VARCHAR(15))
-SQL SECURITY DEFINER
+    SET NOCOUNT ON;
+    IF @DiemQT NOT BETWEEN 0 AND 10
+       OR @DiemThi NOT BETWEEN 0 AND 10
+        THROW 50003, N'Điểm phải nằm trong khoảng 0 đến 10.', 1;
+ 
+    IF USER_NAME()<>N'dbo' AND NOT EXISTS
+        (SELECT 1 FROM dbo.v_BangDiem WHERE MaSV=@MaSV AND MaLHP=@MaLHP)
+        THROW 50101, N'Không thuộc lớp phụ trách.', 1;
+    UPDATE dbo.KetQuaHocTap
+    SET DiemQT = @DiemQT, DiemThi = @DiemThi
+    WHERE MaSV = @MaSV AND MaLHP = @MaLHP
+      AND (USER_NAME()=N'dbo' OR EXISTS
+        (SELECT 1 FROM dbo.v_BangDiem WHERE MaSV=@MaSV AND MaLHP=@MaLHP));
+    IF @@ROWCOUNT = 0
+        THROW 50004, N'Sinh viên chưa được xếp vào lớp.', 1;
+END
+GO
+CREATE OR ALTER PROCEDURE dbo.sp_XepSinhVien
+    @MaSV VARCHAR(15), @MaLHP VARCHAR(15)
+AS
 BEGIN
- DECLARE a VARCHAR(15) DEFAULT NULL;
- DECLARE b VARCHAR(15) DEFAULT NULL;
- DECLARE EXIT HANDLER FOR SQLEXCEPTION
- BEGIN
-  ROLLBACK;
-  RESIGNAL;
- END;
- SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
- START TRANSACTION;
- IF fn_VaiTro() NOT IN ('GIAOVU') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bạn không có quyền làm việc này.';
- END IF;
- IF p_cu=p_moi THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Hãy chọn lớp khác.';
- END IF;
- -- Cùng thứ tự khóa hàng khi hai người chuyển ngược chiều.
- SELECT MaLHP INTO a FROM LopHocPhan WHERE MaLHP=LEAST(p_cu,p_moi) FOR UPDATE;
- SELECT MaLHP INTO b FROM LopHocPhan WHERE MaLHP=GREATEST(p_cu,p_moi) FOR UPDATE;
- IF a IS NULL OR b IS NULL OR NOT EXISTS(
-  SELECT 1 FROM LopHocPhan x JOIN LopHocPhan y
-   ON x.MaMon=y.MaMon AND x.HocKy=y.HocKy AND x.NamBatDau=y.NamBatDau
-  WHERE x.MaLHP=p_cu AND y.MaLHP=p_moi AND x.TrangThai='MO' AND y.TrangThai='MO') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Hai lớp phải cùng môn, kỳ, năm học và đều mở.';
- END IF;
- IF fn_ChoTrong(p_moi)<=0 THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lớp đích đã đầy. Sinh viên vẫn ở lớp cũ.';
- END IF;
- IF EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaLHP=p_moi AND MaSV=p_sv) THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sinh viên đã có ở lớp đích.';
- END IF;
- DELETE FROM KetQuaHocTap WHERE MaLHP=p_cu AND MaSV=p_sv;
- IF ROW_COUNT()<>1 THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không có sinh viên này ở lớp cũ.';
- END IF;
- INSERT INTO KetQuaHocTap(MaLHP,MaSV) VALUES(p_moi,p_sv);
- COMMIT;
-END$$
-
-CREATE PROCEDURE sp_NhapDiem(p_lop VARCHAR(15), p_sv VARCHAR(15), p_qt DECIMAL(10,4), p_thi DECIMAL(10,4))
-SQL SECURITY DEFINER
+    SET NOCOUNT ON;
+    SET XACT_ABORT ON;
+    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('GIAOVU'))
+        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
+    BEGIN TRY
+        BEGIN TRANSACTION;
+        DECLARE @SiSoToiDa INT, @DaXep BIGINT;
+        SELECT @SiSoToiDa = SiSoToiDa
+        FROM dbo.LopHocPhan WITH (UPDLOCK, HOLDLOCK)
+        WHERE MaLHP = @MaLHP;
+ 
+        IF @SiSoToiDa IS NULL
+            THROW 50008, N'Không tìm thấy lớp học phần.', 1;
+        IF NOT EXISTS (SELECT 1 FROM dbo.SinhVien
+                       WHERE MaSV = @MaSV)
+            THROW 50009, N'Không tìm thấy sinh viên.', 1;
+        IF EXISTS (SELECT 1 FROM dbo.KetQuaHocTap
+                   WHERE MaSV = @MaSV AND MaLHP = @MaLHP)
+            THROW 50010, N'Sinh viên đã có trong lớp.', 1;
+ 
+        SELECT @DaXep = COUNT_BIG(*)
+        FROM dbo.KetQuaHocTap WHERE MaLHP = @MaLHP;
+        IF @DaXep >= @SiSoToiDa
+            THROW 50011, N'Lớp đã đủ sĩ số.', 1;
+ 
+        INSERT INTO dbo.KetQuaHocTap
+            (MaSV, MaLHP, DiemQT, DiemThi)
+        VALUES (@MaSV, @MaLHP, NULL, NULL);
+        COMMIT TRANSACTION;
+    END TRY
+    BEGIN CATCH
+        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
+        THROW;
+    END CATCH
+END
+GO
+CREATE OR ALTER PROCEDURE dbo.sp_User66
+ @TenDangNhap VARCHAR(40), @HoatDong BIT
+AS
 BEGIN
- DECLARE st VARCHAR(20) DEFAULT NULL;
- DECLARE v_gv VARCHAR(15);
- DECLARE EXIT HANDLER FOR SQLEXCEPTION
- BEGIN
-  ROLLBACK;
-  RESIGNAL;
- END;
- SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
- START TRANSACTION;
- IF fn_VaiTro() NOT IN ('GV') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bạn không có quyền làm việc này.';
- END IF;
- SELECT TrangThai,MaGV INTO st,v_gv FROM LopHocPhan WHERE MaLHP=p_lop FOR UPDATE;
- IF st IS NULL OR st<>'MO' OR NOT EXISTS(
-  SELECT 1 FROM TaiKhoan WHERE TenDangNhap=fn_Ten() AND MaGV=v_gv AND HoatDong=1) THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sai giảng viên phụ trách hoặc bảng điểm đã khóa.';
- END IF;
- IF p_qt NOT BETWEEN 0 AND 10 OR p_thi NOT BETWEEN 0 AND 10 OR
- p_qt<>ROUND(p_qt,2) OR p_thi<>ROUND(p_thi,2) THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Điểm từ 0 đến 10, tối đa hai chữ số thập phân.';
- END IF;
- IF NOT EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaLHP=p_lop AND MaSV=p_sv) THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sinh viên không có trong lớp.';
- END IF;
- UPDATE KetQuaHocTap SET DiemQT=p_qt,DiemThi=p_thi WHERE MaLHP=p_lop AND MaSV=p_sv;
- COMMIT;
-END$$
+ SET NOCOUNT ON;
+    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('ADMIN'))
+        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
+ IF @TenDangNhap=USER_NAME() THROW 50102,N'Không tự khóa tài khoản.',1;
+ UPDATE dbo.TaiKhoan SET HoatDong=@HoatDong WHERE TenDangNhap=@TenDangNhap;
+ IF @@ROWCOUNT=0 THROW 50103,N'Không tìm thấy tài khoản.',1;
+END
+GO
+CREATE OR ALTER PROCEDURE dbo.sp_ThongKe @MaLHP VARCHAR(15)=NULL
+AS
+BEGIN
+ SET NOCOUNT ON;
+    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('GIAOVU','GV'))
+        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
+ SELECT l.MaLHP,l.TenMon, COUNT(k.MaSV) AS SiSo, l.SiSoToiDa,
+ dbo.fn_ChoTrong(l.MaLHP) AS ChoTrong, COUNT(v.Diem) AS DuDiem,
+ SUM(CASE WHEN v.Diem>=5 THEN 1 ELSE 0 END) AS SoDat,
+ SUM(CASE WHEN v.Diem<5 THEN 1 ELSE 0 END) AS ChuaDat,
+ CAST(100.0*SUM(CASE WHEN v.Diem>=5 THEN 1 ELSE 0 END)
+ /NULLIF(COUNT(v.Diem),0) AS DECIMAL(5,2)) AS TyLeDat,
+ CAST(AVG(v.Diem) AS DECIMAL(4,2)) AS TrungBinh
+ FROM dbo.v_LopHocPhanChiTiet l LEFT JOIN dbo.KetQuaHocTap k ON l.MaLHP=k.MaLHP
+ CROSS APPLY (VALUES(dbo.fn_DiemTongKet(k.DiemQT,k.DiemThi))) v(Diem)
+ WHERE (@MaLHP IS NULL OR l.MaLHP=@MaLHP)
+ AND (USER_NAME()='dbo' OR EXISTS(SELECT 1 FROM dbo.v_LopHocPhan a WHERE a.MaLHP=l.MaLHP))
+ GROUP BY l.MaLHP,l.TenMon,l.SiSoToiDa ORDER BY l.MaLHP;
+END
+GO
 
-CREATE PROCEDURE sp_Duyet(p_lop VARCHAR(15), p_lenh VARCHAR(16))
-SQL SECURITY DEFINER
+CREATE OR ALTER PROCEDURE dbo.sp_ChuyenLop
+ @MaSV VARCHAR(15),@Tu VARCHAR(15),@Den VARCHAR(15)=NULL
+AS
 BEGIN
- DECLARE st VARCHAR(20) DEFAULT NULL;
- DECLARE v_gv VARCHAR(15);
- DECLARE EXIT HANDLER FOR SQLEXCEPTION
+ SET NOCOUNT ON;
+ SET XACT_ABORT ON;
+    IF USER_NAME()<>N'dbo' AND NOT EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro IN ('GIAOVU'))
+        THROW 50100, N'Tài khoản bị khóa hoặc thiếu quyền.', 1;
+ BEGIN TRY
+  BEGIN TRANSACTION;
+  IF @Tu=@Den THROW 50120,N'Lớp đích phải khác lớp nguồn.',1;
+  IF @Den IS NOT NULL AND NOT EXISTS
+   (SELECT 1 FROM dbo.LopHocPhan a JOIN dbo.LopHocPhan b ON a.MaMon=b.MaMon
+    AND a.NamHoc=b.NamHoc AND a.HocKy=b.HocKy WHERE a.MaLHP=@Tu AND b.MaLHP=@Den)
+   THROW 50121,N'Phải cùng môn và học kỳ.',1;
+  DELETE dbo.KetQuaHocTap WHERE MaSV=@MaSV AND MaLHP=@Tu AND DiemQT IS NULL AND DiemThi IS NULL;
+  IF @@ROWCOUNT<>1 THROW 50122,N'Không có đăng ký hoặc đã có điểm.',1;
+  IF @Den IS NOT NULL
+   INSERT dbo.KetQuaHocTap(MaSV,MaLHP) VALUES(@MaSV,@Den);
+  COMMIT;
+ END TRY
+ BEGIN CATCH
+  IF XACT_STATE()<>0 ROLLBACK;
+  THROW;
+ END CATCH
+END
+GO
+CREATE OR ALTER PROCEDURE dbo.sp_LienHe66 @Email VARCHAR(150), @DienThoai VARCHAR(20)
+AS
+BEGIN
+ SET NOCOUNT ON;
+ IF EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro='SV')
  BEGIN
-  ROLLBACK;
-  RESIGNAL;
- END;
- SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
- START TRANSACTION;
- IF fn_VaiTro() NOT IN ('GV','TK') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bạn không có quyền làm việc này.';
- END IF;
- SELECT TrangThai,MaGV INTO st,v_gv FROM LopHocPhan WHERE MaLHP=p_lop FOR UPDATE;
- IF p_lenh='GUI' AND st='MO' AND fn_VaiTro()='GV' AND EXISTS(
-  SELECT 1 FROM TaiKhoan WHERE TenDangNhap=fn_Ten() AND MaGV=v_gv AND HoatDong=1) THEN
-  UPDATE LopHocPhan SET TrangThai='CHO_DUYET' WHERE MaLHP=p_lop;
- ELSEIF p_lenh IN ('TRA','CONG_BO') AND st='CHO_DUYET' AND fn_VaiTro()='TK' THEN
-  UPDATE LopHocPhan SET TrangThai=IF(p_lenh='TRA','MO','DA_CONG_BO') WHERE MaLHP=p_lop;
- ELSE
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sai vai trò, lớp phụ trách hoặc trạng thái.';
- END IF;
- COMMIT;
-END$$
+  IF DATALENGTH(@Email)>100 OR DATALENGTH(@DienThoai)>15 THROW 50123,N'Liên hệ quá dài.',1;
+  UPDATE dbo.SinhVien SET Email=@Email,DienThoai=@DienThoai WHERE MaSV=(SELECT MaSV FROM dbo.v_Toi);
+ END
+ ELSE IF EXISTS (SELECT 1 FROM dbo.v_Toi WHERE VaiTro='GV')
+  UPDATE dbo.GiangVien SET Email=@Email,DienThoai=@DienThoai WHERE MaGV=(SELECT MaGV FROM dbo.v_Toi);
+ ELSE THROW 50124,N'Không có hồ sơ cá nhân.',1;
+END
+GO
 
-CREATE PROCEDURE sp_ThongKe(p_lop VARCHAR(15))
-SQL SECURITY DEFINER
+CREATE OR ALTER PROCEDURE dbo.sp_TaoTaiKhoan
+ @TenDangNhap VARCHAR(40), @MatKhauHash VARCHAR(255), @VaiTro VARCHAR(15),
+ @MaSV VARCHAR(15)=NULL, @MaGV VARCHAR(15)=NULL
+AS
 BEGIN
- IF fn_VaiTro() NOT IN ('TK') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bạn không có quyền làm việc này.';
- END IF;
- SELECT COUNT(*) AS SiSo,SUM(fn_DiemTongKet(k.DiemQT,k.DiemThi)>=5) AS Dat,
- ROUND(100*AVG(fn_DiemTongKet(k.DiemQT,k.DiemThi)>=5),1) AS TyLe
- FROM KetQuaHocTap k JOIN LopHocPhan l ON k.MaLHP=l.MaLHP
- WHERE k.MaLHP=p_lop AND l.TrangThai='DA_CONG_BO' GROUP BY k.MaLHP;
-END$$
-
-DELIMITER ;
+ SET XACT_ABORT ON;
+ SET NOCOUNT ON;
+ IF USER_NAME()<>'dbo' THROW 50130,N'Chỉ chủ CSDL được cấp danh tính thử.',1;
+ IF @TenDangNhap IS NULL OR LEFT(@TenDangNhap,4)<>'q66_'
+  OR @TenDangNhap COLLATE Latin1_General_100_BIN2 LIKE '%[^a-z0-9_]%'
+  OR @VaiTro IS NULL OR @VaiTro NOT IN ('ADMIN','GIAOVU','GV','SV')
+  THROW 50131,N'Tên hoặc vai trò không hợp lệ.',1;
+ DECLARE @cmd NVARCHAR(500)=N'CREATE USER '+QUOTENAME(@TenDangNhap)
+  +N' WITHOUT LOGIN; ALTER ROLE '+QUOTENAME('q66_r_'+LOWER(@VaiTro))
+  +N' ADD MEMBER '+QUOTENAME(@TenDangNhap)+N';';
+ BEGIN TRY
+  BEGIN TRANSACTION;
+  INSERT dbo.TaiKhoan(TenDangNhap,MatKhauHash,VaiTro,MaSV,MaGV)
+  VALUES(@TenDangNhap,@MatKhauHash,@VaiTro,@MaSV,@MaGV);
+  EXEC sys.sp_executesql @cmd;
+  COMMIT;
+ END TRY
+ BEGIN CATCH
+  IF XACT_STATE()<>0 ROLLBACK;
+  THROW;
+ END CATCH
+END
+GO
diff --git a/qldiem66/database/04_demo.sql b/qldiem66/database/04_demo.sql
index 6deb1c5..b768356 100644
--- a/qldiem66/database/04_demo.sql
+++ b/qldiem66/database/04_demo.sql
@@ -1,27 +1,56 @@
-USE qldiem66_demo;
-START TRANSACTION;
-INSERT INTO GiangVien(MaGV,HoTen,Email) VALUES
- ('GV01','Nguyễn Minh Anh','gv01@example.org'),('GV02','Trần Hải Nam','gv02@example.org');
-INSERT INTO SinhVien(MaSV,HoTen,LopHanhChinh,Email) VALUES
- ('SV01','Dương Thế Sơn','66HTTT1','sv01@example.org'),
- ('SV02','Lê Phương Linh','66HTTT1','sv02@example.org'),
- ('SV03','Phạm Đức Huy','66HTTT2','sv03@example.org');
-INSERT INTO TaiKhoan(TenDangNhap,VaiTro,MaSV,MaGV) VALUES
- ('q66_admin','ADMIN',NULL,NULL),
- ('q66_giaovu','GIAOVU',NULL,NULL),
- ('q66_tk','TK',NULL,NULL),
- ('q66_gv01','GV',NULL,'GV01'),
- ('q66_gv02','GV',NULL,'GV02'),
- ('q66_sv01','SV','SV01',NULL),
- ('q66_sv02','SV','SV02',NULL),
- ('q66_sv03','SV','SV03',NULL);
-INSERT INTO LopHocPhan(MaLHP,MaMon,TenMon,MaGV,HocKy,NamBatDau,SiSoToiDa) VALUES
- ('HP01','CSDL','Hệ quản trị cơ sở dữ liệu','GV01',1,2026,40),
- ('HP02','CSDL','Hệ quản trị cơ sở dữ liệu','GV02',1,2026,1),
- ('HP03','CSDL','Hệ quản trị cơ sở dữ liệu','GV02',1,2026,30),
- ('HP04','PTW','Nền tảng phát triển web','GV01',2,2025,30);
-INSERT INTO KetQuaHocTap VALUES ('HP01','SV01',NULL,NULL),('HP01','SV02',NULL,NULL),
- ('HP02','SV03',NULL,NULL),('HP04','SV01',9,8),('HP04','SV02',6,7);
-UPDATE LopHocPhan SET TrangThai='CHO_DUYET' WHERE MaLHP='HP04';
-UPDATE LopHocPhan SET TrangThai='DA_CONG_BO' WHERE MaLHP='HP04';
+﻿USE [HocVu66_Nhom4];
+GO
+IF DB_NAME()<>N'HocVu66_Nhom4'
+BEGIN
+ RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+SET ANSI_NULLS ON;
+SET ANSI_PADDING ON;
+SET ANSI_WARNINGS ON;
+SET ARITHABORT ON;
+SET CONCAT_NULL_YIELDS_NULL ON;
+SET QUOTED_IDENTIFIER ON;
+SET NUMERIC_ROUNDABORT OFF;
+SET NOCOUNT ON;
+SET XACT_ABORT ON;
+GO
+BEGIN TRANSACTION;
+INSERT dbo.ChuyenNganh VALUES ('HTTT',N'Hệ thống thông tin'),('ATTT',N'An toàn thông tin'),('KTPM',N'Kỹ thuật phần mềm'),('TTNT',N'Trí tuệ nhân tạo');
+INSERT dbo.LopHanhChinh VALUES ('66HTTT1',N'66HTTT1','HTTT',N'66'),('66HTTT2',N'66HTTT2','HTTT',N'66');
+INSERT dbo.MonHoc VALUES ('CSDL',N'Hệ quản trị cơ sở dữ liệu',3),('PTW',N'Nền tảng phát triển web',3);
+
+INSERT INTO dbo.GiangVien (MaGV, HoTen, Email)
+VALUES
+(N'GV01', N'Nguyễn Minh Anh', N'gv01@example.org'),
+(N'GV02', N'Trần Hải Nam', N'gv02@example.org');
+INSERT INTO dbo.SinhVien (MaSV, HoTen, MaLopHC, Email)
+VALUES
+(N'SV01', N'Dương Thế Sơn', N'66HTTT1', N'sv01@example.org'),
+(N'SV02', N'Lê Phương Linh', N'66HTTT1', N'sv02@example.org'),
+(N'SV03', N'Phạm Đức Huy', N'66HTTT2', N'sv03@example.org');
+INSERT INTO dbo.TaiKhoan (TenDangNhap, MatKhauHash, VaiTro, MaSV, MaGV)
+VALUES
+(N'q66_admin', 'DEMO_ONLY', N'ADMIN', NULL, NULL),
+(N'q66_giaovu', 'DEMO_ONLY', N'GIAOVU', NULL, NULL),
+(N'q66_gv01', 'DEMO_ONLY', N'GV', NULL, N'GV01'),
+(N'q66_gv02', 'DEMO_ONLY', N'GV', NULL, N'GV02'),
+(N'q66_sv01', 'DEMO_ONLY', N'SV', N'SV01', NULL),
+(N'q66_sv02', 'DEMO_ONLY', N'SV', N'SV02', NULL),
+(N'q66_sv03', 'DEMO_ONLY', N'SV', N'SV03', NULL);
+INSERT INTO dbo.LopHocPhan (MaLHP, MaMon, MaGV, HocKy, NamHoc, SiSoToiDa)
+VALUES
+(N'HP01', N'CSDL', N'GV01', 1, 2026, 40),
+(N'HP02', N'CSDL', N'GV02', 1, 2026, 1),
+(N'HP03', N'CSDL', N'GV02', 1, 2026, 30),
+(N'HP04', N'PTW', N'GV01', 2, 2025, 30);
+INSERT INTO dbo.KetQuaHocTap (MaLHP, MaSV, DiemQT, DiemThi)
+VALUES
+(N'HP01', N'SV01', 8, 7.5),
+(N'HP01', N'SV02', NULL, NULL),
+(N'HP02', N'SV03', NULL, NULL),
+(N'HP04', N'SV01', 9, 8),
+(N'HP04', N'SV02', 6, 7);
 COMMIT;
+GO
diff --git a/qldiem66/database/05_roles.sql b/qldiem66/database/05_roles.sql
index 31f9e1a..153c46d 100644
--- a/qldiem66/database/05_roles.sql
+++ b/qldiem66/database/05_roles.sql
@@ -1,35 +1,63 @@
-USE qldiem66_demo;
--- Không cấp SELECT, INSERT, UPDATE, DELETE trên bảng gốc cho các vai trò này.
-CREATE ROLE q66_r_admin;
-GRANT SELECT ON qldiem66_demo.v_Toi TO q66_r_admin;
-GRANT SELECT ON qldiem66_demo.v_TaiKhoan TO q66_r_admin;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_TaiKhoan TO q66_r_admin;
+﻿USE [HocVu66_Nhom4];
+GO
+IF DB_NAME()<>N'HocVu66_Nhom4'
+BEGIN
+ RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+SET ANSI_NULLS ON;
+SET ANSI_PADDING ON;
+SET ANSI_WARNINGS ON;
+SET ARITHABORT ON;
+SET CONCAT_NULL_YIELDS_NULL ON;
+SET QUOTED_IDENTIFIER ON;
+SET NUMERIC_ROUNDABORT OFF;
+SET NOCOUNT ON;
+SET XACT_ABORT ON;
+GO
+CREATE ROLE q66_r_admin AUTHORIZATION dbo;
+GRANT SELECT ON dbo.v_Toi TO q66_r_admin;
+GRANT SELECT ON dbo.v_TaiKhoanChiTiet TO q66_r_admin;
+GRANT EXECUTE ON dbo.sp_User66 TO q66_r_admin;
+GRANT SELECT ON dbo.v_SinhVienChiTiet TO q66_r_admin;
+GRANT SELECT ON dbo.v_GiangVienChiTiet TO q66_r_admin;
+GRANT SELECT ON dbo.v_LopHocPhanChiTiet TO q66_r_admin;
+GRANT SELECT ON dbo.ChuyenNganh TO q66_r_admin;
+GRANT SELECT ON dbo.LopHanhChinh TO q66_r_admin;
+GRANT SELECT ON dbo.MonHoc TO q66_r_admin;
+GRANT EXECUTE ON dbo.sp_LuuSinhVien TO q66_r_admin;
+GRANT EXECUTE ON dbo.sp_LuuGiangVien TO q66_r_admin;
+GRANT EXECUTE ON dbo.sp_LuuMonHoc TO q66_r_admin;
+GRANT EXECUTE ON dbo.sp_LuuLopHocPhan TO q66_r_admin;
+CREATE ROLE q66_r_giaovu AUTHORIZATION dbo;
+GRANT SELECT ON dbo.v_Toi TO q66_r_giaovu;
+GRANT SELECT ON dbo.v_LopHocPhan TO q66_r_giaovu;
+GRANT EXECUTE ON dbo.sp_XepSinhVien TO q66_r_giaovu;
+GRANT EXECUTE ON dbo.sp_ThongKe TO q66_r_giaovu;
+GRANT SELECT ON dbo.v_SinhVienChiTiet TO q66_r_giaovu;
+GRANT SELECT ON dbo.v_GiangVienChiTiet TO q66_r_giaovu;
+GRANT SELECT ON dbo.v_LopHocPhanChiTiet TO q66_r_giaovu;
+GRANT SELECT ON dbo.ChuyenNganh TO q66_r_giaovu;
+GRANT SELECT ON dbo.LopHanhChinh TO q66_r_giaovu;
+GRANT SELECT ON dbo.MonHoc TO q66_r_giaovu;
+GRANT EXECUTE ON dbo.sp_LuuSinhVien TO q66_r_giaovu;
+GRANT EXECUTE ON dbo.sp_LuuGiangVien TO q66_r_giaovu;
+GRANT EXECUTE ON dbo.sp_LuuMonHoc TO q66_r_giaovu;
+GRANT EXECUTE ON dbo.sp_LuuLopHocPhan TO q66_r_giaovu;
+CREATE ROLE q66_r_gv AUTHORIZATION dbo;
+GRANT SELECT ON dbo.v_Toi TO q66_r_gv;
+GRANT SELECT ON dbo.v_LopHocPhan TO q66_r_gv;
+GRANT SELECT ON dbo.v_BangDiem TO q66_r_gv;
+GRANT EXECUTE ON dbo.sp_CapNhatDiem TO q66_r_gv;
+GRANT EXECUTE ON dbo.sp_ThongKe TO q66_r_gv;
+CREATE ROLE q66_r_sv AUTHORIZATION dbo;
+GRANT SELECT ON dbo.v_Toi TO q66_r_sv;
+GRANT SELECT ON dbo.v_LopHocPhan TO q66_r_sv;
+GRANT SELECT ON dbo.v_DiemCaNhan TO q66_r_sv;
+GO
 
-CREATE ROLE q66_r_giaovu;
-GRANT SELECT ON qldiem66_demo.v_Toi TO q66_r_giaovu;
-GRANT SELECT ON qldiem66_demo.v_LopHocPhan TO q66_r_giaovu;
-GRANT SELECT ON qldiem66_demo.v_BangDiem TO q66_r_giaovu;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_HoSo TO q66_r_giaovu;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_LuuSV TO q66_r_giaovu;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_LuuGV TO q66_r_giaovu;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Lop TO q66_r_giaovu;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Xep TO q66_r_giaovu;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_ChuyenLop TO q66_r_giaovu;
-
-CREATE ROLE q66_r_gv;
-GRANT SELECT ON qldiem66_demo.v_Toi TO q66_r_gv;
-GRANT SELECT ON qldiem66_demo.v_LopHocPhan TO q66_r_gv;
-GRANT SELECT ON qldiem66_demo.v_BangDiem TO q66_r_gv;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_NhapDiem TO q66_r_gv;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Duyet TO q66_r_gv;
-
-CREATE ROLE q66_r_tk;
-GRANT SELECT ON qldiem66_demo.v_Toi TO q66_r_tk;
-GRANT SELECT ON qldiem66_demo.v_LopHocPhan TO q66_r_tk;
-GRANT SELECT ON qldiem66_demo.v_BangDiem TO q66_r_tk;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Duyet TO q66_r_tk;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_ThongKe TO q66_r_tk;
-
-CREATE ROLE q66_r_sv;
-GRANT SELECT ON qldiem66_demo.v_Toi TO q66_r_sv;
-GRANT SELECT ON qldiem66_demo.v_DiemCaNhan TO q66_r_sv;
+GRANT SELECT ON dbo.v_HoSoCaNhan TO q66_r_sv,q66_r_gv;
+GRANT EXECUTE ON dbo.sp_ChuyenLop TO q66_r_giaovu;
+GRANT EXECUTE ON dbo.sp_LienHe66 TO q66_r_gv,q66_r_sv;
+GO
diff --git a/qldiem66/database/06_users.sql b/qldiem66/database/06_users.sql
index 4996e16..5506a82 100644
--- a/qldiem66/database/06_users.sql
+++ b/qldiem66/database/06_users.sql
@@ -1,58 +1,33 @@
--- Mẫu do install.php nạp. Mỗi dấu ? được thay bằng mật khẩu ngẫu nhiên đã quote.
--- Không nhập trực tiếp tệp này trong phpMyAdmin.
-USE qldiem66_demo;
-CREATE USER 'q66_admin'@'localhost' IDENTIFIED BY ?;
-GRANT q66_r_admin TO 'q66_admin'@'localhost';
-SET DEFAULT ROLE q66_r_admin FOR 'q66_admin'@'localhost';
-CREATE USER 'q66_admin'@'127.0.0.1' IDENTIFIED BY ?;
-GRANT q66_r_admin TO 'q66_admin'@'127.0.0.1';
-SET DEFAULT ROLE q66_r_admin FOR 'q66_admin'@'127.0.0.1';
-
-CREATE USER 'q66_giaovu'@'localhost' IDENTIFIED BY ?;
-GRANT q66_r_giaovu TO 'q66_giaovu'@'localhost';
-SET DEFAULT ROLE q66_r_giaovu FOR 'q66_giaovu'@'localhost';
-CREATE USER 'q66_giaovu'@'127.0.0.1' IDENTIFIED BY ?;
-GRANT q66_r_giaovu TO 'q66_giaovu'@'127.0.0.1';
-SET DEFAULT ROLE q66_r_giaovu FOR 'q66_giaovu'@'127.0.0.1';
-
-CREATE USER 'q66_tk'@'localhost' IDENTIFIED BY ?;
-GRANT q66_r_tk TO 'q66_tk'@'localhost';
-SET DEFAULT ROLE q66_r_tk FOR 'q66_tk'@'localhost';
-CREATE USER 'q66_tk'@'127.0.0.1' IDENTIFIED BY ?;
-GRANT q66_r_tk TO 'q66_tk'@'127.0.0.1';
-SET DEFAULT ROLE q66_r_tk FOR 'q66_tk'@'127.0.0.1';
-
-CREATE USER 'q66_gv01'@'localhost' IDENTIFIED BY ?;
-GRANT q66_r_gv TO 'q66_gv01'@'localhost';
-SET DEFAULT ROLE q66_r_gv FOR 'q66_gv01'@'localhost';
-CREATE USER 'q66_gv01'@'127.0.0.1' IDENTIFIED BY ?;
-GRANT q66_r_gv TO 'q66_gv01'@'127.0.0.1';
-SET DEFAULT ROLE q66_r_gv FOR 'q66_gv01'@'127.0.0.1';
-
-CREATE USER 'q66_gv02'@'localhost' IDENTIFIED BY ?;
-GRANT q66_r_gv TO 'q66_gv02'@'localhost';
-SET DEFAULT ROLE q66_r_gv FOR 'q66_gv02'@'localhost';
-CREATE USER 'q66_gv02'@'127.0.0.1' IDENTIFIED BY ?;
-GRANT q66_r_gv TO 'q66_gv02'@'127.0.0.1';
-SET DEFAULT ROLE q66_r_gv FOR 'q66_gv02'@'127.0.0.1';
-
-CREATE USER 'q66_sv01'@'localhost' IDENTIFIED BY ?;
-GRANT q66_r_sv TO 'q66_sv01'@'localhost';
-SET DEFAULT ROLE q66_r_sv FOR 'q66_sv01'@'localhost';
-CREATE USER 'q66_sv01'@'127.0.0.1' IDENTIFIED BY ?;
-GRANT q66_r_sv TO 'q66_sv01'@'127.0.0.1';
-SET DEFAULT ROLE q66_r_sv FOR 'q66_sv01'@'127.0.0.1';
-
-CREATE USER 'q66_sv02'@'localhost' IDENTIFIED BY ?;
-GRANT q66_r_sv TO 'q66_sv02'@'localhost';
-SET DEFAULT ROLE q66_r_sv FOR 'q66_sv02'@'localhost';
-CREATE USER 'q66_sv02'@'127.0.0.1' IDENTIFIED BY ?;
-GRANT q66_r_sv TO 'q66_sv02'@'127.0.0.1';
-SET DEFAULT ROLE q66_r_sv FOR 'q66_sv02'@'127.0.0.1';
-
-CREATE USER 'q66_sv03'@'localhost' IDENTIFIED BY ?;
-GRANT q66_r_sv TO 'q66_sv03'@'localhost';
-SET DEFAULT ROLE q66_r_sv FOR 'q66_sv03'@'localhost';
-CREATE USER 'q66_sv03'@'127.0.0.1' IDENTIFIED BY ?;
-GRANT q66_r_sv TO 'q66_sv03'@'127.0.0.1';
-SET DEFAULT ROLE q66_r_sv FOR 'q66_sv03'@'127.0.0.1';
+﻿USE [HocVu66_Nhom4];
+GO
+IF DB_NAME()<>N'HocVu66_Nhom4'
+BEGIN
+ RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+SET ANSI_NULLS ON;
+SET ANSI_PADDING ON;
+SET ANSI_WARNINGS ON;
+SET ARITHABORT ON;
+SET CONCAT_NULL_YIELDS_NULL ON;
+SET QUOTED_IDENTIFIER ON;
+SET NUMERIC_ROUNDABORT OFF;
+SET NOCOUNT ON;
+SET XACT_ABORT ON;
+GO
+CREATE USER q66_admin WITHOUT LOGIN;
+ALTER ROLE q66_r_admin ADD MEMBER q66_admin;
+CREATE USER q66_giaovu WITHOUT LOGIN;
+ALTER ROLE q66_r_giaovu ADD MEMBER q66_giaovu;
+CREATE USER q66_gv01 WITHOUT LOGIN;
+ALTER ROLE q66_r_gv ADD MEMBER q66_gv01;
+CREATE USER q66_gv02 WITHOUT LOGIN;
+ALTER ROLE q66_r_gv ADD MEMBER q66_gv02;
+CREATE USER q66_sv01 WITHOUT LOGIN;
+ALTER ROLE q66_r_sv ADD MEMBER q66_sv01;
+CREATE USER q66_sv02 WITHOUT LOGIN;
+ALTER ROLE q66_r_sv ADD MEMBER q66_sv02;
+CREATE USER q66_sv03 WITHOUT LOGIN;
+ALTER ROLE q66_r_sv ADD MEMBER q66_sv03;
+GO
diff --git a/qldiem66/database/07_verify.sql b/qldiem66/database/07_verify.sql
index 77c0e70..eb63e75 100644
--- a/qldiem66/database/07_verify.sql
+++ b/qldiem66/database/07_verify.sql
@@ -1,14 +1,41 @@
--- Các truy vấn chỉ đọc, dùng sau khi cài với tài khoản quản trị MariaDB.
-USE qldiem66_demo;
-SELECT TABLE_TYPE, COUNT(*) AS SoLuong FROM information_schema.TABLES
- WHERE TABLE_SCHEMA=DATABASE() GROUP BY TABLE_TYPE;
-SELECT ROUTINE_TYPE, COUNT(*) AS SoLuong FROM information_schema.ROUTINES
- WHERE ROUTINE_SCHEMA=DATABASE() GROUP BY ROUTINE_TYPE;
-SELECT COUNT(*) AS SoTrigger FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE();
-SELECT fn_DiemTongKet(8,7) AS MongDoi74,fn_DiemTongKet(6,3) AS MongDoi42,fn_DiemTongKet(6,NULL) AS ChuaCham;
-SELECT MaLHP,TrangThai,fn_ChoTrong(MaLHP) AS ChoTrong FROM LopHocPhan;
-SHOW GRANTS FOR q66_r_sv;
-SHOW GRANTS FOR q66_r_gv;
--- Đăng nhập riêng bằng q66_sv01 để thử hai câu sau, câu thứ hai phải bị chặn.
--- SELECT * FROM qldiem66_demo.v_DiemCaNhan;
--- SELECT * FROM qldiem66_demo.KetQuaHocTap;
+﻿USE [HocVu66_Nhom4];
+GO
+IF DB_NAME()<>N'HocVu66_Nhom4'
+BEGIN
+ RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+SET ANSI_NULLS ON;
+SET ANSI_PADDING ON;
+SET ANSI_WARNINGS ON;
+SET ARITHABORT ON;
+SET CONCAT_NULL_YIELDS_NULL ON;
+SET QUOTED_IDENTIFIER ON;
+SET NUMERIC_ROUNDABORT OFF;
+SET NOCOUNT ON;
+SET XACT_ABORT ON;
+GO
+-- A1. Kiểm kê cấu trúc
+SELECT t.name AS Bang,c.column_id AS STT,c.name AS Cot,TYPE_NAME(c.user_type_id) AS Kieu,
+ c.max_length AS SoByte,c.precision,c.scale,c.is_nullable
+FROM sys.tables t JOIN sys.columns c ON c.object_id=t.object_id
+WHERE t.is_ms_shipped=0 AND t.name<>'sysdiagrams' ORDER BY t.name,c.column_id;
+SELECT name,OBJECT_NAME(parent_object_id) AS BangCon,OBJECT_NAME(referenced_object_id) AS BangCha FROM sys.foreign_keys;
+SELECT type_desc,name FROM sys.objects WHERE type IN ('V','P','FN','TR') AND is_ms_shipped=0 ORDER BY type_desc,name;
+-- A2. Số dòng sau khi nạp
+SELECT 'ChuyenNganh' AS Bang, COUNT(*) AS SoDong FROM dbo.ChuyenNganh UNION ALL
+SELECT 'LopHanhChinh' AS Bang, COUNT(*) AS SoDong FROM dbo.LopHanhChinh UNION ALL
+SELECT 'MonHoc' AS Bang, COUNT(*) AS SoDong FROM dbo.MonHoc UNION ALL
+SELECT 'GiangVien' AS Bang, COUNT(*) AS SoDong FROM dbo.GiangVien UNION ALL
+SELECT 'SinhVien' AS Bang, COUNT(*) AS SoDong FROM dbo.SinhVien UNION ALL
+SELECT 'TaiKhoan' AS Bang, COUNT(*) AS SoDong FROM dbo.TaiKhoan UNION ALL
+SELECT 'LopHocPhan' AS Bang, COUNT(*) AS SoDong FROM dbo.LopHocPhan UNION ALL
+SELECT 'KetQuaHocTap' AS Bang, COUNT(*) AS SoDong FROM dbo.KetQuaHocTap;
+-- A3. Vai trò và quyền
+SELECT r.name AS VaiTro,u.name AS TaiKhoan FROM sys.database_role_members m
+ JOIN sys.database_principals r ON r.principal_id=m.role_principal_id
+ JOIN sys.database_principals u ON u.principal_id=m.member_principal_id WHERE r.name LIKE 'q66%';
+SELECT USER_NAME(grantee_principal_id) AS VaiTro,permission_name,OBJECT_NAME(major_id) AS DoiTuong
+ FROM sys.database_permissions WHERE USER_NAME(grantee_principal_id) LIKE 'q66%' ORDER BY 1,2,3;
+GO
diff --git a/qldiem66/database/08_quanly.sql b/qldiem66/database/08_quanly.sql
index a55a07f..1298131 100644
--- a/qldiem66/database/08_quanly.sql
+++ b/qldiem66/database/08_quanly.sql
@@ -1,317 +1,377 @@
-USE qldiem66_demo;
-SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
-ALTER TABLE SinhVien ADD COLUMN IF NOT EXISTS NgaySinh DATE NULL,
- ADD COLUMN IF NOT EXISTS GioiTinh VARCHAR(20) NULL, ADD COLUMN IF NOT EXISTS DienThoai VARCHAR(20) NULL,
- ADD COLUMN IF NOT EXISTS DiaChi VARCHAR(200) NULL, ADD COLUMN IF NOT EXISTS Nganh VARCHAR(100) NULL;
-ALTER TABLE GiangVien ADD COLUMN IF NOT EXISTS DienThoai VARCHAR(20) NULL,
- ADD COLUMN IF NOT EXISTS BoMon VARCHAR(100) NULL;
-DELIMITER $$
+﻿USE [HocVu66_Nhom4];
+GO
+IF DB_NAME()<>N'HocVu66_Nhom4'
+BEGIN
+ RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+SET ANSI_NULLS ON;
+SET ANSI_PADDING ON;
+SET ANSI_WARNINGS ON;
+SET ARITHABORT ON;
+SET CONCAT_NULL_YIELDS_NULL ON;
+SET QUOTED_IDENTIFIER ON;
+SET NUMERIC_ROUNDABORT OFF;
+SET NOCOUNT ON;
+SET XACT_ABORT ON;
+GO
+-- B1. Chạy trên dữ liệu vừa cài, bằng dbo. Mỗi ca độc lập với giao dịch của ứng dụng.
+IF @@TRANCOUNT<>0 THROW 51000,N'Hãy mở cửa sổ mới.',1;
+DECLARE @kq TABLE (Ma VARCHAR(5), TinhHuong NVARCHAR(120), KetQua VARCHAR(8), ChiTiet NVARCHAR(350));
+DECLARE @err INT,@msg NVARCHAR(350),@ok BIT;
 
-CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_DanhBa66 AS
- SELECT s.MaSV AS Ma,s.HoTen,s.LopHanhChinh AS Nhom,s.Email,s.NgaySinh,s.GioiTinh,s.DienThoai,s.DiaChi,s.Nganh,'SV' AS Loai
- FROM SinhVien s JOIN v_Toi a ON 1=1
- WHERE a.VaiTro IN ('ADMIN','GIAOVU','TK') OR (a.VaiTro='SV' AND s.MaSV=a.MaSV)
- UNION ALL
- SELECT g.MaGV,g.HoTen,g.BoMon,g.Email,NULL,NULL,g.DienThoai,NULL,NULL,'GV'
- FROM GiangVien g JOIN v_Toi a ON 1=1
- WHERE a.VaiTro IN ('ADMIN','GIAOVU','TK') OR (a.VaiTro='GV' AND g.MaGV=a.MaGV)$$
+-- T01. Tính điểm và xét đạt
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ SELECT dbo.fn_DiemTongKet(8,7.5) AS DiemTK;
+ IF dbo.fn_DiemTongKet(8,7.5)=7.7 AND dbo.fn_KetQua(5)=N'Đạt' AND dbo.fn_KetQua(4.9)=N'Chưa đạt' AND dbo.fn_KetQua(dbo.fn_DiemTongKet(NULL,7))=N'Chưa đủ điểm' SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T01',N'Tính điểm và xét đạt',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
 
-CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_DangKy66 AS
- SELECT k.MaSV,l.MaLHP,l.MaMon,l.TenMon,l.HocKy,l.NamBatDau,l.TrangThai,l.MaGV,g.HoTen AS GiangVien
- FROM KetQuaHocTap k JOIN LopHocPhan l ON l.MaLHP=k.MaLHP JOIN GiangVien g ON g.MaGV=l.MaGV JOIN v_Toi a ON 1=1
- WHERE a.VaiTro IN ('ADMIN','TK','GIAOVU') OR (a.VaiTro='SV' AND a.MaSV=k.MaSV)
- OR (a.VaiTro='GV' AND a.MaGV=l.MaGV)$$
+-- T02. Thêm, sửa và xóa SinhVien
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_LuuSinhVien 'THEM','SV99',@HoTen=N'Sinh viên thử',@Email='sv99@example.org',@MaLopHC='66HTTT1';
+ EXEC dbo.sp_LuuSinhVien 'SUA','SV99',@HoTen=N'Sinh viên thử',@Email='sv99@example.org',@MaLopHC='66HTTT1';
+ EXEC dbo.sp_LuuSinhVien 'XOA','SV99';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T02',N'Thêm, sửa và xóa SinhVien',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.SinhVien WHERE MaSV='SV99')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
 
-CREATE OR REPLACE PROCEDURE sp_HoSo66(p_t VARCHAR(3),p_ma VARCHAR(15),p_ten VARCHAR(100),p_nhom VARCHAR(100),
- p_mail VARCHAR(150),p_dt VARCHAR(20),p_ns DATE,p_gt VARCHAR(20),p_dc VARCHAR(200),p_nganh VARCHAR(100),p_sua INT)
-SQL SECURITY DEFINER
-BEGIN
- IF fn_VaiTro() NOT IN ('ADMIN','GIAOVU') OR p_t NOT IN ('SV','GV')
- OR p_ma NOT REGEXP '^[A-Z0-9_]{1,15}$' OR TRIM(p_ten)='' OR p_mail NOT LIKE '%_@_%._%' OR p_ns>CURDATE() THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không có quyền hoặc thông tin hồ sơ không hợp lệ.';
- END IF;
- IF p_t='SV' THEN
-  IF p_nhom IS NULL OR CHAR_LENGTH(TRIM(p_nhom)) NOT BETWEEN 1 AND 20 THEN
-   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lớp hành chính phải có từ 1 đến 20 ký tự.';
-  END IF;
-  IF p_sua=1 THEN
-   IF NOT EXISTS(SELECT 1 FROM SinhVien WHERE MaSV=p_ma) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không còn hồ sơ sinh viên.'; END IF;
-   UPDATE SinhVien SET HoTen=p_ten,LopHanhChinh=p_nhom,Email=p_mail,DienThoai=p_dt,NgaySinh=p_ns,GioiTinh=p_gt,DiaChi=p_dc,Nganh=p_nganh WHERE MaSV=p_ma;
-  ELSE
-   INSERT INTO SinhVien(MaSV,HoTen,LopHanhChinh,Email,DienThoai,NgaySinh,GioiTinh,DiaChi,Nganh) VALUES(p_ma,p_ten,p_nhom,p_mail,p_dt,p_ns,p_gt,p_dc,p_nganh);
-  END IF;
- ELSEIF p_t='GV' THEN
-  IF p_sua=1 THEN
-   IF NOT EXISTS(SELECT 1 FROM GiangVien WHERE MaGV=p_ma) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không còn hồ sơ giảng viên.'; END IF;
-   UPDATE GiangVien SET HoTen=p_ten,BoMon=p_nhom,Email=p_mail,DienThoai=p_dt WHERE MaGV=p_ma;
-  ELSE
-   INSERT INTO GiangVien(MaGV,HoTen,BoMon,Email,DienThoai) VALUES(p_ma,p_ten,p_nhom,p_mail,p_dt);
-  END IF;
- END IF;
-END$$
+-- T03. Thêm, sửa và xóa GiangVien
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_LuuGiangVien 'THEM','GV99',@HoTen=N'Giảng viên thử',@Email='gv99@example.org';
+ EXEC dbo.sp_LuuGiangVien 'SUA','GV99',@HoTen=N'Giảng viên thử',@Email='gv99@example.org';
+ EXEC dbo.sp_LuuGiangVien 'XOA','GV99';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T03',N'Thêm, sửa và xóa GiangVien',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.GiangVien WHERE MaGV='GV99')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
 
-CREATE OR REPLACE PROCEDURE sp_LienHe66(p_mail VARCHAR(150),p_dt VARCHAR(20),p_dc VARCHAR(200))
-SQL SECURITY DEFINER
-BEGIN
- IF p_mail NOT LIKE '%_@_%._%' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Email không hợp lệ.'; END IF;
- IF fn_VaiTro()='SV' THEN
-  UPDATE SinhVien s JOIN TaiKhoan a ON a.MaSV=s.MaSV SET s.Email=p_mail,s.DienThoai=p_dt,s.DiaChi=p_dc WHERE a.TenDangNhap=fn_Ten() AND a.HoatDong=1;
- ELSEIF fn_VaiTro()='GV' THEN
-  UPDATE GiangVien g JOIN TaiKhoan a ON a.MaGV=g.MaGV SET g.Email=p_mail,g.DienThoai=p_dt WHERE a.TenDangNhap=fn_Ten() AND a.HoatDong=1;
- ELSE SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không có quyền sửa liên hệ.';
- END IF;
-END$$
+-- T04. Thêm, sửa và xóa MonHoc
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_LuuMonHoc 'THEM','MH99',@TenMon=N'Môn thử',@SoTinChi=2;
+ EXEC dbo.sp_LuuMonHoc 'SUA','MH99',@TenMon=N'Môn thử',@SoTinChi=2;
+ EXEC dbo.sp_LuuMonHoc 'XOA','MH99';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T04',N'Thêm, sửa và xóa MonHoc',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.MonHoc WHERE MaMon='MH99')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
 
-CREATE OR REPLACE PROCEDURE sp_Xoa66(p_loai VARCHAR(5),p_ma VARCHAR(15))
-SQL SECURITY DEFINER
-BEGIN
- DECLARE v_deleted INT DEFAULT 0;
- IF fn_VaiTro() NOT IN ('ADMIN','GIAOVU') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không có quyền xóa.'; END IF;
- IF p_loai='SV' THEN
-  IF EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaSV=p_ma) OR EXISTS(SELECT 1 FROM TaiKhoan WHERE MaSV=p_ma) THEN
-   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sinh viên còn tài khoản hoặc lịch sử học. Không thể xóa hồ sơ.';
-  END IF;
-  DELETE FROM SinhVien WHERE MaSV=p_ma;
-  SET v_deleted=ROW_COUNT();
- ELSEIF p_loai='GV' THEN
-  IF EXISTS(SELECT 1 FROM LopHocPhan WHERE MaGV=p_ma) OR EXISTS(SELECT 1 FROM TaiKhoan WHERE MaGV=p_ma) THEN
-   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Giảng viên còn tài khoản hoặc đang phụ trách lớp.';
-  END IF;
-  DELETE FROM GiangVien WHERE MaGV=p_ma;
-  SET v_deleted=ROW_COUNT();
- ELSEIF p_loai='LHP' THEN
-  DELETE FROM LopHocPhan WHERE MaLHP=p_ma AND TrangThai='MO' AND NOT EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaLHP=p_ma);
-  SET v_deleted=ROW_COUNT();
- ELSE SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không nhận diện được loại dữ liệu.';
- END IF;
- IF v_deleted<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không tìm thấy hồ sơ hoặc lớp chưa trống, đã khóa.'; END IF;
-END$$
+-- T05. Thêm, sửa và xóa LopHocPhan
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_LuuLopHocPhan 'THEM','HP99',@MaMon='CSDL',@MaGV='GV01',@HocKy=1,@NamHoc=2026,@SiSoToiDa=35;
+ EXEC dbo.sp_LuuLopHocPhan 'SUA','HP99',@MaMon='CSDL',@MaGV='GV01',@HocKy=1,@NamHoc=2026,@SiSoToiDa=35;
+ EXEC dbo.sp_LuuLopHocPhan 'XOA','HP99';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T05',N'Thêm, sửa và xóa LopHocPhan',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.LopHocPhan WHERE MaLHP='HP99')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
 
-CREATE OR REPLACE PROCEDURE sp_Lop66(p_lop VARCHAR(15),p_mon VARCHAR(15),p_ten VARCHAR(100),p_gv VARCHAR(15),p_ky INT,p_nam INT,p_max INT,p_sua INT)
-SQL SECURITY DEFINER
-BEGIN
- DECLARE st VARCHAR(20);
- DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
- START TRANSACTION;
- IF fn_VaiTro() NOT IN ('ADMIN','GIAOVU') OR p_mon NOT REGEXP '^[A-Z0-9_]+$' OR p_lop NOT REGEXP '^[A-Z0-9_]+$' THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không được ghi lớp học phần.';
- END IF;
- IF EXISTS(SELECT 1 FROM LopHocPhan WHERE MaMon=p_mon AND MaLHP<>p_lop AND TenMon<>p_ten) THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tên môn không thống nhất với các lớp cùng mã môn.';
- END IF;
- IF p_sua=1 THEN
-  SELECT TrangThai INTO st FROM LopHocPhan WHERE MaLHP=p_lop FOR UPDATE;
-  IF st IS NULL OR st<>'MO' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Chỉ sửa lớp đang mở.'; END IF;
-  IF EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaLHP=p_lop) AND EXISTS(SELECT 1 FROM LopHocPhan WHERE MaLHP=p_lop AND
-    (MaMon<>p_mon OR TenMon<>p_ten OR HocKy<>p_ky OR NamBatDau<>p_nam)) THEN
-   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lớp đã có sinh viên. Giữ nguyên môn và học kỳ.';
-  END IF;
-  UPDATE LopHocPhan SET MaMon=p_mon,TenMon=p_ten,HocKy=p_ky,NamBatDau=p_nam,SiSoToiDa=p_max,MaGV=p_gv WHERE MaLHP=p_lop;
- ELSE
-  INSERT INTO LopHocPhan(MaLHP,MaMon,TenMon,MaGV,HocKy,NamBatDau,SiSoToiDa) VALUES(p_lop,p_mon,p_ten,p_gv,p_ky,p_nam,p_max);
- END IF;
- COMMIT;
-END$$
+-- T06. Giảng viên sửa điểm lớp của mình
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_gv01';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_CapNhatDiem 'SV01','HP01',9,8;
+ IF EXISTS(SELECT 1 FROM dbo.v_BangDiem WHERE MaSV='SV01' AND MaLHP='HP01' AND DiemQT=9) SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T06',N'Giảng viên sửa điểm lớp của mình',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
 
-CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_Lop66 AS
- SELECT l.*,g.HoTen AS GiangVien,l.SiSoToiDa-fn_ChoTrong(l.MaLHP) AS SiSo
- FROM LopHocPhan l JOIN GiangVien g ON l.MaGV=g.MaGV JOIN v_Toi a ON 1=1
- WHERE a.VaiTro IN ('GIAOVU','ADMIN') OR (a.VaiTro='GV' AND a.MaGV=l.MaGV)
- OR (a.VaiTro='TK' AND l.TrangThai IN ('CHO_DUYET','DA_CONG_BO'))$$
+-- T07. Từ chối sửa điểm lớp khác
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_gv01';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_CapNhatDiem 'SV03','HP02',8,7;
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T07',N'Từ chối sửa điểm lớp khác',CASE WHEN @err=50101 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
 
-CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_Bang66 AS
- SELECT k.MaLHP,k.MaSV,s.HoTen,s.LopHanhChinh,
- IF(fn_VaiTro() IN ('GIAOVU','ADMIN'),NULL,k.DiemQT) AS DiemQT,
- IF(fn_VaiTro() IN ('GIAOVU','ADMIN'),NULL,k.DiemThi) AS DiemThi,
- IF(fn_VaiTro() IN ('GIAOVU','ADMIN'),NULL,fn_DiemTongKet(k.DiemQT,k.DiemThi)) AS DiemTK
- FROM KetQuaHocTap k JOIN SinhVien s ON k.MaSV=s.MaSV
- JOIN v_Lop66 l ON k.MaLHP=l.MaLHP$$
+-- T08. Chặn điểm 11
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_gv01';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_CapNhatDiem 'SV01','HP01',11,7;
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T08',N'Chặn điểm 11',CASE WHEN @err=50003 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
 
-CREATE OR REPLACE PROCEDURE sp_Xep66(p_lop VARCHAR(15), p_sv VARCHAR(15), p_lenh VARCHAR(8))
-SQL SECURITY DEFINER
-BEGIN
- DECLARE st VARCHAR(20) DEFAULT NULL;
- DECLARE EXIT HANDLER FOR SQLEXCEPTION
- BEGIN
-  ROLLBACK;
-  RESIGNAL;
- END;
- SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
- START TRANSACTION;
- IF fn_VaiTro() NOT IN ('GIAOVU','ADMIN') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bạn không có quyền làm việc này.';
- END IF;
- SELECT TrangThai INTO st FROM LopHocPhan WHERE MaLHP=p_lop FOR UPDATE;
- IF st IS NULL OR st<>'MO' THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Chỉ thao tác trên lớp đang mở.';
- END IF;
- IF p_lenh='THEM' THEN
-  IF EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaLHP=p_lop AND MaSV=p_sv) THEN
-   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sinh viên đã có trong lớp.';
-  END IF;
-  INSERT INTO KetQuaHocTap(MaLHP,MaSV) VALUES(p_lop,p_sv);
- ELSEIF p_lenh='RUT' THEN
-  DELETE FROM KetQuaHocTap WHERE MaLHP=p_lop AND MaSV=p_sv;
-  IF ROW_COUNT()=0 THEN
-   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sinh viên không thuộc lớp.';
-  END IF;
- ELSE
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Thao tác không hợp lệ.';
- END IF;
- COMMIT;
-END$$
+-- T09. Sinh viên chỉ xem điểm của mình
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_sv01';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ SELECT * FROM dbo.v_DiemCaNhan;
+ IF (SELECT COUNT(*) FROM dbo.v_DiemCaNhan)=2 AND NOT EXISTS(SELECT 1 FROM dbo.v_DiemCaNhan WHERE MaSV<>'SV01') SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T09',N'Sinh viên chỉ xem điểm của mình',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
 
-CREATE OR REPLACE PROCEDURE sp_Chuyen66(p_cu VARCHAR(15), p_moi VARCHAR(15), p_sv VARCHAR(15))
-SQL SECURITY DEFINER
-BEGIN
- DECLARE a VARCHAR(15) DEFAULT NULL;
- DECLARE b VARCHAR(15) DEFAULT NULL;
- DECLARE EXIT HANDLER FOR SQLEXCEPTION
- BEGIN
-  ROLLBACK;
-  RESIGNAL;
- END;
- SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
- START TRANSACTION;
- IF fn_VaiTro() NOT IN ('GIAOVU','ADMIN') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bạn không có quyền làm việc này.';
- END IF;
- IF p_cu=p_moi THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Hãy chọn lớp khác.';
- END IF;
- -- Cùng thứ tự khóa hàng khi hai người chuyển ngược chiều.
- SELECT MaLHP INTO a FROM LopHocPhan WHERE MaLHP=LEAST(p_cu,p_moi) FOR UPDATE;
- SELECT MaLHP INTO b FROM LopHocPhan WHERE MaLHP=GREATEST(p_cu,p_moi) FOR UPDATE;
- IF a IS NULL OR b IS NULL OR NOT EXISTS(
-  SELECT 1 FROM LopHocPhan x JOIN LopHocPhan y
-   ON x.MaMon=y.MaMon AND x.HocKy=y.HocKy AND x.NamBatDau=y.NamBatDau
-  WHERE x.MaLHP=p_cu AND y.MaLHP=p_moi AND x.TrangThai='MO' AND y.TrangThai='MO') THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Hai lớp phải cùng môn, kỳ, năm học và đều mở.';
- END IF;
- IF fn_ChoTrong(p_moi)<=0 THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lớp đích đã đầy. Sinh viên vẫn ở lớp cũ.';
- END IF;
- IF EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaLHP=p_moi AND MaSV=p_sv) THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sinh viên đã có ở lớp đích.';
- END IF;
- DELETE FROM KetQuaHocTap WHERE MaLHP=p_cu AND MaSV=p_sv;
- IF ROW_COUNT()<>1 THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không có sinh viên này ở lớp cũ.';
- END IF;
- INSERT INTO KetQuaHocTap(MaLHP,MaSV) VALUES(p_moi,p_sv);
- COMMIT;
-END$$
+-- T10. Sinh viên không được sửa bảng gốc
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_sv01';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC(N'UPDATE dbo.KetQuaHocTap SET DiemQT=10 WHERE MaSV=''SV01''');
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T10',N'Sinh viên không được sửa bảng gốc',CASE WHEN @err=229 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
 
-CREATE OR REPLACE PROCEDURE sp_User66(p_action VARCHAR(10),p_login VARCHAR(30) CHARACTER SET ascii COLLATE ascii_bin,p_role VARCHAR(12),p_ref VARCHAR(15),p_pass VARCHAR(128))
-SQL SECURITY DEFINER
-BEGIN
- DECLARE v_role VARCHAR(30);
- DECLARE v_prev VARCHAR(30);
- DECLARE v_host VARCHAR(20);
- DECLARE v_account VARCHAR(100);
- DECLARE v_hash VARCHAR(100);
- DECLARE v_i INT DEFAULT 0;
- DECLARE v_locked INT DEFAULT 0;
- DECLARE v_active INT DEFAULT 1;
- DECLARE EXIT HANDLER FOR SQLEXCEPTION
- BEGIN
-  IF v_locked=1 THEN DO RELEASE_LOCK('qldiem66_demo.user'); END IF;
-  RESIGNAL;
- END;
- IF fn_VaiTro()<>'ADMIN' OR p_login IS NULL OR BINARY p_login NOT REGEXP '^q66_[a-z0-9_]{2,20}$'
- OR p_login REGEXP '[^a-z0-9_]' OR BINARY p_login=BINARY fn_Ten() THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tên tài khoản không hợp lệ hoặc đang đăng nhập.';
- END IF;
- SET v_locked=GET_LOCK('qldiem66_demo.user',5);
- IF COALESCE(v_locked,0)<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Đang cập nhật tài khoản. Vui lòng thử lại.'; END IF;
- SET v_prev=(SELECT VaiTro FROM TaiKhoan WHERE TenDangNhap=p_login);
- IF p_action='ADD' THEN
-  IF v_prev IS NOT NULL OR EXISTS(SELECT 1 FROM mysql.user WHERE BINARY User=BINARY p_login) THEN
-   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tên đăng nhập đã tồn tại.';
-  END IF;
- ELSEIF p_action IS NULL OR p_action NOT IN ('EDIT','DELETE') OR v_prev IS NULL THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không tìm thấy tài khoản.';
- END IF;
- IF p_action<>'DELETE' THEN
-  SET v_role=CASE p_role WHEN 'GV' THEN 'q66_r_gv' WHEN 'SV' THEN 'q66_r_sv' WHEN 'ADMIN' THEN 'q66_r_admin'
-   WHEN 'GIAOVU' THEN 'q66_r_giaovu' WHEN 'TK' THEN 'q66_r_tk' ELSE NULL END;
-  IF v_role IS NULL OR (p_role='SV' AND (NOT EXISTS(SELECT 1 FROM SinhVien WHERE MaSV=p_ref)
-   OR EXISTS(SELECT 1 FROM TaiKhoan WHERE MaSV=p_ref AND TenDangNhap<>p_login)))
-   OR (p_role='GV' AND (NOT EXISTS(SELECT 1 FROM GiangVien WHERE MaGV=p_ref)
-   OR EXISTS(SELECT 1 FROM TaiKhoan WHERE MaGV=p_ref AND TenDangNhap<>p_login))) THEN
-   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Chọn đúng hồ sơ chưa gắn tài khoản.';
-  END IF;
-  IF p_action='ADD' OR COALESCE(CHAR_LENGTH(p_pass),0)>0 THEN
-   IF COALESCE(CHAR_LENGTH(p_pass),0)<10 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Mật khẩu cần ít nhất 10 ký tự.'; END IF;
-   SET v_hash=PASSWORD(p_pass);
-  END IF;
- END IF;
- IF v_prev IS NOT NULL AND (SELECT COUNT(*) FROM mysql.user WHERE BINARY User=BINARY p_login AND Host IN ('localhost','127.0.0.1'))<>2 THEN
-  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tài khoản MariaDB chưa đồng bộ. Kiểm tra trước khi sửa.';
- END IF;
- IF v_prev IS NOT NULL THEN
-  SET v_active=(SELECT HoatDong FROM TaiKhoan WHERE TenDangNhap=p_login);
-  UPDATE TaiKhoan SET HoatDong=0 WHERE TenDangNhap=p_login;
- END IF;
- WHILE v_i<2 DO
-  SET v_host=IF(v_i=0,'localhost','127.0.0.1');
-  SET v_account=CONCAT(QUOTE(p_login),'@',QUOTE(v_host));
-  IF p_action='DELETE' THEN
-   EXECUTE IMMEDIATE CONCAT('DROP USER IF EXISTS ',v_account);
-  ELSE
-   IF p_action='ADD' THEN
-    EXECUTE IMMEDIATE CONCAT('CREATE USER ',v_account,' IDENTIFIED BY PASSWORD ',QUOTE(v_hash));
-   ELSEIF v_hash IS NOT NULL THEN
-    EXECUTE IMMEDIATE CONCAT('ALTER USER ',v_account,' IDENTIFIED BY PASSWORD ',QUOTE(v_hash));
-   END IF;
-   IF p_action='ADD' OR p_role<>v_prev THEN
-    EXECUTE IMMEDIATE CONCAT('GRANT ',v_role,' TO ',v_account);
-    EXECUTE IMMEDIATE CONCAT('SET DEFAULT ROLE ',v_role,' FOR ',v_account);
-    IF p_action='EDIT' THEN
-     EXECUTE IMMEDIATE CONCAT('REVOKE q66_r_',LOWER(v_prev),' FROM ',v_account);
-    END IF;
-   END IF;
-  END IF;
-  SET v_i=v_i+1;
- END WHILE;
- IF p_action='DELETE' THEN
-  DELETE FROM TaiKhoan WHERE TenDangNhap=p_login;
- ELSEIF p_action='ADD' THEN
-  INSERT INTO TaiKhoan(TenDangNhap,VaiTro,MaSV,MaGV) VALUES(p_login,p_role,IF(p_role='SV',p_ref,NULL),IF(p_role='GV',p_ref,NULL));
- ELSE
-  UPDATE TaiKhoan SET VaiTro=p_role,MaSV=IF(p_role='SV',p_ref,NULL),MaGV=IF(p_role='GV',p_ref,NULL),HoatDong=v_active WHERE TenDangNhap=p_login;
- END IF;
- DO RELEASE_LOCK('qldiem66_demo.user');
-END$$
-DELIMITER ;
-GRANT SELECT ON qldiem66_demo.v_DanhBa66 TO q66_r_admin;
-GRANT SELECT ON qldiem66_demo.v_DangKy66 TO q66_r_admin;
-GRANT SELECT ON qldiem66_demo.v_Lop66 TO q66_r_admin;
-GRANT SELECT ON qldiem66_demo.v_Bang66 TO q66_r_admin;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_HoSo66 TO q66_r_admin;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Xoa66 TO q66_r_admin;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Lop66 TO q66_r_admin;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Xep66 TO q66_r_admin;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Chuyen66 TO q66_r_admin;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_User66 TO q66_r_admin;
-GRANT SELECT ON qldiem66_demo.v_DanhBa66 TO q66_r_giaovu;
-GRANT SELECT ON qldiem66_demo.v_DangKy66 TO q66_r_giaovu;
-GRANT SELECT ON qldiem66_demo.v_Lop66 TO q66_r_giaovu;
-GRANT SELECT ON qldiem66_demo.v_Bang66 TO q66_r_giaovu;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_HoSo66 TO q66_r_giaovu;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Xoa66 TO q66_r_giaovu;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Lop66 TO q66_r_giaovu;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Xep66 TO q66_r_giaovu;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Chuyen66 TO q66_r_giaovu;
-GRANT SELECT ON qldiem66_demo.v_DanhBa66 TO q66_r_gv;
-GRANT SELECT ON qldiem66_demo.v_DangKy66 TO q66_r_gv;
-GRANT SELECT ON qldiem66_demo.v_Lop66 TO q66_r_gv;
-GRANT SELECT ON qldiem66_demo.v_Bang66 TO q66_r_gv;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_LienHe66 TO q66_r_gv;
-GRANT SELECT ON qldiem66_demo.v_DanhBa66 TO q66_r_tk;
-GRANT SELECT ON qldiem66_demo.v_DangKy66 TO q66_r_tk;
-GRANT SELECT ON qldiem66_demo.v_Lop66 TO q66_r_tk;
-GRANT SELECT ON qldiem66_demo.v_Bang66 TO q66_r_tk;
-GRANT SELECT ON qldiem66_demo.v_DanhBa66 TO q66_r_sv;
-GRANT SELECT ON qldiem66_demo.v_DangKy66 TO q66_r_sv;
-GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_LienHe66 TO q66_r_sv;
+-- T11. Từ chối xếp trùng
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRY
+ EXEC dbo.sp_XepSinhVien 'SV01','HP01';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T11',N'Từ chối xếp trùng',CASE WHEN @err=50010 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T12. Từ chối xếp lớp đầy
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRY
+ EXEC dbo.sp_XepSinhVien 'SV01','HP02';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T12',N'Từ chối xếp lớp đầy',CASE WHEN @err=50011 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T13. Không giảm sức chứa dưới sĩ số
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ UPDATE dbo.LopHocPhan SET SiSoToiDa=1 WHERE MaLHP='HP01';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T13',N'Không giảm sức chứa dưới sĩ số',CASE WHEN @err=50007 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T14. Không thêm trực tiếp khi lớp đầy
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ INSERT dbo.KetQuaHocTap(MaSV,MaLHP) VALUES('SV01','HP02');
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T14',N'Không thêm trực tiếp khi lớp đầy',CASE WHEN @err=50006 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T15. Chuyển vào lớp đầy phải khôi phục lớp cũ
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRY
+ EXEC dbo.sp_ChuyenLop 'SV02','HP01','HP02';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T15',N'Chuyển vào lớp đầy phải khôi phục lớp cũ',CASE WHEN @err=50006 AND (@ok=1 OR @err<>0) AND (EXISTS(SELECT 1 FROM dbo.KetQuaHocTap WHERE MaSV='SV02' AND MaLHP='HP01')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T16. Khóa tài khoản thử trong giao dịch
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_admin';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_User66 'q66_sv01',0;
+ IF EXISTS(SELECT 1 FROM dbo.v_TaiKhoanChiTiet WHERE TenDangNhap='q66_sv01' AND HoatDong=0) SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T16',N'Khóa tài khoản thử trong giao dịch',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T17. Chặn liên kết tài khoản sai vai trò
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ INSERT dbo.TaiKhoan(TenDangNhap,MatKhauHash,VaiTro) VALUES('x','DEMO_ONLY','SV');
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T17',N'Chặn liên kết tài khoản sai vai trò',CASE WHEN @err=547 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T18. Ràng buộc điểm âm
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ UPDATE dbo.KetQuaHocTap SET DiemQT=-1 WHERE MaSV='SV01';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T18',N'Ràng buộc điểm âm',CASE WHEN @err=547 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T19. Khóa ngoại ngăn xóa sinh viên đang học
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ DELETE dbo.SinhVien WHERE MaSV='SV01';
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T19',N'Khóa ngoại ngăn xóa sinh viên đang học',CASE WHEN @err=547 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T20. Xếp lớp hợp lệ trong giao dịch thử
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_XepSinhVien 'SV01','HP03';
+ IF EXISTS (SELECT 1 FROM dbo.KetQuaHocTap WHERE MaSV='SV01' AND MaLHP='HP03' AND DiemQT IS NULL) SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T20',N'Xếp lớp hợp lệ trong giao dịch thử',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (NOT EXISTS(SELECT 1 FROM dbo.KetQuaHocTap WHERE MaSV='SV01' AND MaLHP='HP03')) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T21. Cập nhật liên hệ cá nhân
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_sv01';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ EXEC dbo.sp_LienHe66 'sv01_new@example.org','0900000000';
+ IF (SELECT Email FROM dbo.v_HoSoCaNhan)='sv01_new@example.org' SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T21',N'Cập nhật liên hệ cá nhân',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T22. Khóa ghép chặn trùng đăng ký
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ INSERT dbo.KetQuaHocTap(MaSV,MaLHP) VALUES('SV01','HP01');
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T22',N'Khóa ghép chặn trùng đăng ký',CASE WHEN @err=2627 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T23. Chặn ghi nhiều dòng vượt sức chứa
+SELECT @err=0,@msg=N'OK',@ok=0;
+BEGIN TRY
+ BEGIN TRANSACTION;
+ UPDATE dbo.LopHocPhan SET SiSoToiDa=1 WHERE MaLHP='HP03'; INSERT dbo.KetQuaHocTap(MaSV,MaLHP) VALUES('SV01','HP03'),('SV02','HP03');
+ IF 1=1 SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+INSERT @kq SELECT 'T23',N'Chặn ghi nhiều dòng vượt sức chứa',CASE WHEN @err=50006 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+-- T24. Giảng viên chỉ xem các lớp được giao
+SELECT @err=0,@msg=N'OK',@ok=0;
+EXECUTE AS USER='q66_gv02';
+BEGIN TRY
+ BEGIN TRANSACTION;
+ SELECT * FROM dbo.v_LopHocPhan;
+ IF (SELECT COUNT(*) FROM dbo.v_LopHocPhan)=2 AND NOT EXISTS(SELECT 1 FROM dbo.v_LopHocPhan WHERE MaGV<>'GV02') SET @ok=1;
+END TRY
+BEGIN CATCH
+ SELECT @err=ERROR_NUMBER(),@msg=ERROR_MESSAGE();
+END CATCH;
+IF XACT_STATE()<>0 ROLLBACK;
+REVERT;
+INSERT @kq SELECT 'T24',N'Giảng viên chỉ xem các lớp được giao',CASE WHEN @err=0 AND (@ok=1 OR @err<>0) AND (1=1) THEN 'PASS' ELSE 'FAIL' END, CONCAT(@err,N' | ',@msg);
+
+SELECT * FROM @kq ORDER BY Ma;
+SELECT COUNT(*) AS TongSo,SUM(CASE WHEN KetQua='PASS' THEN 1 ELSE 0 END) AS Dat FROM @kq;
+IF EXISTS(SELECT 1 FROM @kq WHERE KetQua='FAIL') THROW 51001,N'Có kiểm thử không đạt. Xem bảng chi tiết.',1;
+GO
+-- B2. Báo cáo sĩ số và kết quả
+EXEC dbo.sp_ThongKe;
+GO
diff --git a/qldiem66/database/09_web.sql b/qldiem66/database/09_web.sql
new file mode 100644
index 0000000..875054c
--- /dev/null
+++ b/qldiem66/database/09_web.sql
@@ -0,0 +1,82 @@
+-- Chạy sau 00 hoặc 01–06. Không thay đổi 8 bảng nghiệp vụ.
+IF DB_NAME()<>N'HocVu66_Nhom4' THROW 50140,N'Sai cơ sở dữ liệu.',1;
+IF USER_ID(N'hv_web') IS NULL CREATE USER hv_web WITHOUT LOGIN;
+GO
+CREATE OR ALTER PROCEDURE dbo.sp_WebLogin @Ten VARCHAR(40)
+AS
+BEGIN
+ SET NOCOUNT ON;
+ SELECT MatKhauHash FROM dbo.TaiKhoan WHERE TenDangNhap=@Ten AND HoatDong=1 AND MatKhauHash<>'DEMO_ONLY';
+END
+GO
+GRANT EXECUTE ON dbo.sp_WebLogin TO hv_web;
+DECLARE @sql NVARCHAR(MAX)=N'';
+SELECT @sql+=N'GRANT IMPERSONATE ON USER::'+QUOTENAME(t.TenDangNhap)+N' TO hv_web;'
+FROM dbo.TaiKhoan t JOIN sys.database_principals p ON p.name=t.TenDangNhap
+WHERE p.authentication_type=0 AND p.type='S' AND t.TenDangNhap LIKE 'q66[_]%';
+EXEC sys.sp_executesql @sql;
+GO
+-- Thủ tục nội bộ chỉ được gọi qua thủ tục kiểm tra quyền bên dưới.
+CREATE OR ALTER PROCEDURE dbo.sp_WebAccountOwner
+ @Op VARCHAR(10), @Ten VARCHAR(40), @Hash VARCHAR(255), @Role VARCHAR(15),
+ @Ma VARCHAR(15), @Email VARCHAR(100), @HoTen NVARCHAR(100)
+WITH EXECUTE AS OWNER
+AS
+BEGIN
+ SET XACT_ABORT ON;
+ SET NOCOUNT ON;
+ IF @Ten IS NULL OR @Ten NOT LIKE 'q66[_]_%' OR @Ten COLLATE Latin1_General_100_BIN2 LIKE '%[^a-z0-9_]%'
+    THROW 50141,N'Tên tài khoản không hợp lệ.',1;
+ DECLARE @sql NVARCHAR(500), @SV VARCHAR(15), @GV VARCHAR(15);
+ BEGIN TRY
+  BEGIN TRANSACTION;
+  IF @Op IN ('add','approve')
+  BEGIN
+   IF @Role IS NULL OR @Role NOT IN ('SV','GV','GIAOVU') OR LEN(ISNULL(@Hash,''))<60
+      THROW 50142,N'Kiểm tra vai trò và mật khẩu.',1;
+   IF @Role='SV' SET @SV=@Ma;
+   IF @Role='GV' SET @GV=@Ma;
+   IF @Op='approve' AND (@Role<>'SV' OR NOT EXISTS
+     (SELECT 1 FROM dbo.SinhVien WITH(UPDLOCK,HOLDLOCK) WHERE MaSV=@SV AND Email=@Email AND HoTen=@HoTen))
+      THROW 50143,N'Mã, họ tên hoặc email không khớp hồ sơ sinh viên.',1;
+   EXEC dbo.sp_TaoTaiKhoan @Ten,@Hash,@Role,@SV,@GV;
+   SET @sql=N'GRANT IMPERSONATE ON USER::'+QUOTENAME(@Ten)+N' TO hv_web;';
+   EXEC sys.sp_executesql @sql;
+  END
+  ELSE
+  BEGIN
+   IF NOT EXISTS(SELECT 1 FROM dbo.TaiKhoan WITH(UPDLOCK,HOLDLOCK) WHERE TenDangNhap=@Ten AND VaiTro<>'ADMIN')
+      THROW 50144,N'Không tìm thấy tài khoản hoặc tài khoản được bảo vệ.',1;
+   IF @Op='edit' AND LEN(ISNULL(@Hash,''))>=60
+      UPDATE dbo.TaiKhoan SET MatKhauHash=@Hash WHERE TenDangNhap=@Ten;
+   ELSE IF @Op='delete'
+   BEGIN
+    IF NOT EXISTS(SELECT 1 FROM sys.database_principals WHERE name=@Ten AND authentication_type=0 AND type='S')
+       THROW 50145,N'Không phải người dùng nội bộ.',1;
+    DELETE dbo.TaiKhoan WHERE TenDangNhap=@Ten;
+    SET @sql=N'DROP USER '+QUOTENAME(@Ten);
+    EXEC sys.sp_executesql @sql;
+   END
+   ELSE THROW 50146,N'Thao tác không hợp lệ.',1;
+  END
+  COMMIT;
+ END TRY
+ BEGIN CATCH
+  IF XACT_STATE()<>0 ROLLBACK;
+  THROW;
+ END CATCH
+END
+GO
+CREATE OR ALTER PROCEDURE dbo.sp_WebAccount
+ @Op VARCHAR(10), @Ten VARCHAR(40), @Hash VARCHAR(255)=NULL, @Role VARCHAR(15)=NULL,
+ @Ma VARCHAR(15)=NULL, @Email VARCHAR(100)=NULL, @HoTen NVARCHAR(100)=NULL
+AS
+BEGIN
+ SET NOCOUNT ON;
+ IF NOT EXISTS(SELECT 1 FROM dbo.v_Toi WHERE VaiTro='ADMIN') OR USER_NAME()=@Ten
+    THROW 50147,N'Không được thực hiện thao tác này.',1;
+ EXEC dbo.sp_WebAccountOwner @Op,@Ten,@Hash,@Role,@Ma,@Email,@HoTen;
+END
+GO
+GRANT EXECUTE ON dbo.sp_WebAccount TO q66_r_admin;
+GO
diff --git a/qldiem66/database/HUONG_DAN.md b/qldiem66/database/HUONG_DAN.md
new file mode 100644
index 0000000..7a47254
--- /dev/null
+++ b/qldiem66/database/HUONG_DAN.md
@@ -0,0 +1,20 @@
+﻿HỌC VỤ 66  |  NHÓM 4 – 66HTTT1
+SQL Server 2017 trở lên • SQL Server Management Studio • Windows Authentication
+
+1. Giải nén. Kết nối đúng máy chủ thử, ví dụ .\SQLEXPRESS. Dùng tài khoản có quyền tạo cơ sở dữ liệu mới.
+2. Mở tệp 00_CaiDat.sql trong cửa sổ SSMS mới, nhấn F5. Không cần bật SQLCMD Mode.
+3. Nếu đã có HocVu66_Nhom4, mã chủ động dừng, không xóa CSDL. Đóng cửa sổ đó để kết thúc NOEXEC. Không chạy lại mã cài trên CSDL đang sử dụng.
+4. Sau khi cài, kiểm tra Messages và Results. Chỉ kết luận đạt khi bảng T01–T24 không có FAIL và TongSo = Dat = 24. Cột ChiTiet ghi mã lỗi mong đợi cho ca âm. Chưa có kết quả thực thi được xác nhận trong gói này.
+5. 07_verify.sql và 08_quanly.sql có thể chạy lại trên bản mẫu nguyên trạng. 08 dùng tài khoản dbo và EXECUTE AS USER. Không chạy trong giao tác mở hoặc trên dữ liệu thật. Nếu có lỗi bất ngờ, đóng cửa sổ thử và ghi lại Messages.
+6. 01–08 là phương án cài từng phần thay cho 00, theo số thứ tự. Dừng ngay khi có lỗi. Không chạy cả hai cách.
+7. TV1–TV5 là phần thực hành độc lập sau khi cài. Mỗi người mở tệp tương ứng trong cửa sổ mới bằng dbo. Từng tệp in cấu trúc, dữ liệu, nội dung module và ví dụ thử có hoàn tác.
+8. Trong Word, tìm CẦN CHỤP ẢNH, làm theo từng khung rồi cập nhật mục lục bằng Ctrl+A, F9. Ảnh giao diện cũ chỉ minh họa thiết kế. Không dùng tài khoản WITHOUT LOGIN hoặc DEMO_ONLY để đăng nhập web.
+
+LỰA CHỌN THIẾT KẾ
+Dùng bảng thuộc tính tại 1.2.1.4 và chữ ký T-SQL chương 3 của Google Docs làm chuẩn. ZIP đầu vào chỉ gồm SQL. Đây là bản cài mới, không chuyển dữ liệu cũ tự động.
+• 5 bảng thành 8. Bổ sung ChuyenNganh, LopHanhChinh, MonHoc. Dùng MaLopHC thay chuỗi lớp tự do, NamHoc thay NamBatDau. Không lưu lặp TenMon ở LopHocPhan.
+• Theo 4 vai trò, bỏ nhánh TK và trạng thái phê duyệt lớp không có trong bảng thiết kế. HoatDong dùng BIT. Mã dùng VARCHAR, văn bản tiếng Việt dùng NVARCHAR.
+• Giữ các mã GV, SV, HP trong nguồn. Bổ sung thông tin danh mục và tín chỉ minh họa, dùng cặp 8 và 7,5 cho SV01 tại HP01 để kiểm thử công thức. MatKhauHash chỉ có giá trị đánh dấu DEMO_ONLY.
+• sp_LuuSV/GV → sp_LuuSinhVien/sp_LuuGiangVien. sp_Lop66 → sp_LuuLopHocPhan. sp_Xep66 → sp_XepSinhVien và sp_ChuyenLop. sp_NhapDiem → sp_CapNhatDiem. sp_User66 chỉ khóa, mở. sp_TaoTaiKhoan chỉ dành cho dbo. 08_quanly.sql chuyển sang kiểm thử, mã nghiệp vụ được gom trong 02 và 03.
+• Các chức năng web phải được chuyển sang trình điều khiển SQL Server và ánh xạ lại tên đối tượng, tham số, quyền theo phiên. Không có mã PHP trong ZIP nguồn.
+• Phân công tham khảo theo nhóm: TV1 Sơn, TV2 Dũng, TV3 Thư, TV4 Vũ, TV5 An.
diff --git a/qldiem66/database/TV1_OnTap.sql b/qldiem66/database/TV1_OnTap.sql
new file mode 100644
index 0000000..e637272
--- /dev/null
+++ b/qldiem66/database/TV1_OnTap.sql
@@ -0,0 +1,34 @@
+﻿USE [HocVu66_Nhom4];
+GO
+IF DB_NAME()<>N'HocVu66_Nhom4'
+BEGIN
+ RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+SET ANSI_NULLS ON;
+SET ANSI_PADDING ON;
+SET ANSI_WARNINGS ON;
+SET ARITHABORT ON;
+SET CONCAT_NULL_YIELDS_NULL ON;
+SET QUOTED_IDENTIFIER ON;
+SET NUMERIC_ROUNDABORT OFF;
+SET NOCOUNT ON;
+SET XACT_ABORT ON;
+GO
+EXEC sys.sp_help N'dbo.TaiKhoan';
+SELECT * FROM dbo.v_TaiKhoanChiTiet;
+SELECT * FROM sys.database_role_members;
+GO
+SELECT OBJECT_NAME(object_id) AS Ten, definition AS NoiDung FROM sys.sql_modules WHERE definition LIKE N'%TaiKhoan%';
+
+GO
+-- Thực hành theo phân hệ. Mở cửa sổ mới với quyền dbo.
+EXECUTE AS USER='q66_admin';
+SELECT * FROM dbo.v_Toi;
+BEGIN TRANSACTION;
+EXEC dbo.sp_User66 'q66_sv01',0;
+SELECT * FROM dbo.v_TaiKhoanChiTiet WHERE TenDangNhap='q66_sv01';
+ROLLBACK;
+REVERT;
+GO
diff --git a/qldiem66/database/TV2_OnTap.sql b/qldiem66/database/TV2_OnTap.sql
new file mode 100644
index 0000000..da49a9d
--- /dev/null
+++ b/qldiem66/database/TV2_OnTap.sql
@@ -0,0 +1,33 @@
+﻿USE [HocVu66_Nhom4];
+GO
+IF DB_NAME()<>N'HocVu66_Nhom4'
+BEGIN
+ RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+SET ANSI_NULLS ON;
+SET ANSI_PADDING ON;
+SET ANSI_WARNINGS ON;
+SET ARITHABORT ON;
+SET CONCAT_NULL_YIELDS_NULL ON;
+SET QUOTED_IDENTIFIER ON;
+SET NUMERIC_ROUNDABORT OFF;
+SET NOCOUNT ON;
+SET XACT_ABORT ON;
+GO
+EXEC sys.sp_help N'dbo.SinhVien';
+SELECT * FROM dbo.v_SinhVienChiTiet;
+SELECT * FROM dbo.v_SinhVienChiTiet WHERE MaCN='HTTT';
+GO
+SELECT OBJECT_NAME(object_id) AS Ten, definition AS NoiDung FROM sys.sql_modules WHERE definition LIKE N'%SinhVien%';
+
+GO
+-- Thực hành theo phân hệ. Mở cửa sổ mới với quyền dbo.
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRANSACTION;
+EXEC dbo.sp_LuuSinhVien 'THEM','SV99',@HoTen=N'Sinh viên thử',@Email='sv99@example.org',@MaLopHC='66HTTT1';
+SELECT * FROM dbo.v_SinhVienChiTiet WHERE MaSV='SV99';
+ROLLBACK;
+REVERT;
+GO
diff --git a/qldiem66/database/TV3_OnTap.sql b/qldiem66/database/TV3_OnTap.sql
new file mode 100644
index 0000000..07a1a1e
--- /dev/null
+++ b/qldiem66/database/TV3_OnTap.sql
@@ -0,0 +1,34 @@
+﻿USE [HocVu66_Nhom4];
+GO
+IF DB_NAME()<>N'HocVu66_Nhom4'
+BEGIN
+ RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+SET ANSI_NULLS ON;
+SET ANSI_PADDING ON;
+SET ANSI_WARNINGS ON;
+SET ARITHABORT ON;
+SET CONCAT_NULL_YIELDS_NULL ON;
+SET QUOTED_IDENTIFIER ON;
+SET NUMERIC_ROUNDABORT OFF;
+SET NOCOUNT ON;
+SET XACT_ABORT ON;
+GO
+EXEC sys.sp_help N'dbo.GiangVien';
+SELECT * FROM dbo.v_GiangVienChiTiet;
+SELECT * FROM dbo.v_GiangVienChiTiet WHERE MaGV='GV01';
+GO
+SELECT OBJECT_NAME(object_id) AS Ten, definition AS NoiDung FROM sys.sql_modules WHERE definition LIKE N'%GiangVien%';
+
+GO
+-- Thực hành theo phân hệ. Mở cửa sổ mới với quyền dbo.
+EXECUTE AS USER='q66_gv01';
+BEGIN TRANSACTION;
+EXEC dbo.sp_LienHe66 'gv01@example.org','0900000001';
+SELECT * FROM dbo.v_HoSoCaNhan;
+ROLLBACK;
+SELECT * FROM dbo.v_LopHocPhan;
+REVERT;
+GO
diff --git a/qldiem66/database/TV4_OnTap.sql b/qldiem66/database/TV4_OnTap.sql
new file mode 100644
index 0000000..a273c78
--- /dev/null
+++ b/qldiem66/database/TV4_OnTap.sql
@@ -0,0 +1,34 @@
+﻿USE [HocVu66_Nhom4];
+GO
+IF DB_NAME()<>N'HocVu66_Nhom4'
+BEGIN
+ RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+SET ANSI_NULLS ON;
+SET ANSI_PADDING ON;
+SET ANSI_WARNINGS ON;
+SET ARITHABORT ON;
+SET CONCAT_NULL_YIELDS_NULL ON;
+SET QUOTED_IDENTIFIER ON;
+SET NUMERIC_ROUNDABORT OFF;
+SET NOCOUNT ON;
+SET XACT_ABORT ON;
+GO
+EXEC sys.sp_help N'dbo.LopHocPhan';
+SELECT * FROM dbo.v_LopHocPhanChiTiet;
+EXEC dbo.sp_ThongKe;
+GO
+SELECT OBJECT_NAME(object_id) AS Ten, definition AS NoiDung FROM sys.sql_modules WHERE definition LIKE N'%LopHocPhan%';
+
+GO
+-- Thực hành theo phân hệ. Mở cửa sổ mới với quyền dbo.
+EXECUTE AS USER='q66_giaovu';
+BEGIN TRANSACTION;
+EXEC dbo.sp_XepSinhVien 'SV01','HP03';
+EXEC dbo.sp_ThongKe 'HP03';
+ROLLBACK;
+EXEC dbo.sp_ThongKe 'HP03';
+REVERT;
+GO
diff --git a/qldiem66/database/TV5_OnTap.sql b/qldiem66/database/TV5_OnTap.sql
new file mode 100644
index 0000000..01a0f22
--- /dev/null
+++ b/qldiem66/database/TV5_OnTap.sql
@@ -0,0 +1,39 @@
+﻿USE [HocVu66_Nhom4];
+GO
+IF DB_NAME()<>N'HocVu66_Nhom4'
+BEGIN
+ RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
+ SET NOEXEC ON;
+END;
+GO
+SET ANSI_NULLS ON;
+SET ANSI_PADDING ON;
+SET ANSI_WARNINGS ON;
+SET ARITHABORT ON;
+SET CONCAT_NULL_YIELDS_NULL ON;
+SET QUOTED_IDENTIFIER ON;
+SET NUMERIC_ROUNDABORT OFF;
+SET NOCOUNT ON;
+SET XACT_ABORT ON;
+GO
+EXEC sys.sp_help N'dbo.KetQuaHocTap';
+SELECT * FROM dbo.v_KetQuaHocTap;
+SELECT *,dbo.fn_DiemTongKet(DiemQT,DiemThi) AS DiemTK FROM dbo.v_KetQuaHocTap;
+GO
+SELECT OBJECT_NAME(object_id) AS Ten, definition AS NoiDung FROM sys.sql_modules WHERE definition LIKE N'%KetQuaHocTap%';
+
+GO
+-- Thực hành theo phân hệ. Mở cửa sổ mới với quyền dbo.
+EXECUTE AS USER='q66_gv01';
+BEGIN TRANSACTION;
+EXEC dbo.sp_CapNhatDiem 'SV02','HP01',8,7.5;
+SELECT * FROM dbo.v_BangDiem WHERE MaLHP='HP01';
+ROLLBACK;
+REVERT;
+EXECUTE AS USER='q66_sv01';
+SELECT * FROM dbo.v_DiemCaNhan;
+REVERT;
+SELECT a,b,dbo.fn_DiemTongKet(a,b) AS DiemTK,
+ dbo.fn_KetQua(dbo.fn_DiemTongKet(a,b)) AS KetQua
+FROM (VALUES (8.0,7.5),(5,5),(4.9,4.9),(NULL,7),(0,0)) t(a,b);
+GO
diff --git a/qldiem66/public/app.js b/qldiem66/public/app.js
index b958384..434e37b 100644
--- a/qldiem66/public/app.js
+++ b/qldiem66/public/app.js
@@ -1,101 +1,36 @@
 'use strict';
 document.querySelectorAll('[data-user]').forEach(button => {
-  button.addEventListener('click', () => {
+  button.onclick = () => {
     button.form.elements.user.value = button.dataset.user;
     button.form.elements.password.focus();
-  });
-});
-const search = document.querySelector('[data-search]');
-if (search) {
-  const applyClassSearch = (sync = false) => {
-    let count = 0;
-    const word = search.value.trim().toLocaleLowerCase('vi');
-    document.querySelectorAll('[data-course]').forEach(card => {
-      card.hidden = !card.textContent.toLocaleLowerCase('vi').includes(word);
-      if (!card.hidden) count++;
-    });
-    const empty = document.querySelector('[data-empty]');
-    if (empty) empty.hidden = count > 0;
-    if (sync) {
-      const url = new URL(location.href);
-      if (search.value.trim()) url.searchParams.set('q', search.value.trim());
-      else url.searchParams.delete('q');
-      history.replaceState(null, '', url);
-    }
   };
-  const params = new URLSearchParams(location.search);
-  if (params.get('q')) search.value = params.get('q');
-  search.addEventListener('input', () => applyClassSearch(true));
-  applyClassSearch(false);
-}
-const changed = new Set();
-document.querySelectorAll('.score').forEach(input => {
-  input.addEventListener('input', () => {
-    changed.add(input.form);
-    input.closest('tr').classList.add('changed');
-  });
 });
-document.addEventListener('submit', event => {
-  const form = event.target;
-  if ([...changed].some(other => other !== form)) {
-    if (!confirm('Có dòng điểm khác chưa lưu. Tiếp tục sẽ bỏ thay đổi ở dòng đó.')) {
-      event.preventDefault(); return;
-    }
-  }
-  const msg = event.submitter?.dataset.confirm || form.dataset.confirm;
-  if (msg && !confirm(msg)) { event.preventDefault(); return; }
-  changed.clear();
+document.querySelectorAll('[data-confirm]').forEach(form => {
+  form.onsubmit = () => confirm('Xác nhận ' + form.querySelector('button').textContent.toLowerCase() + '?');
 });
-window.addEventListener('beforeunload', event => {
-  if (changed.size) { event.preventDefault(); event.returnValue = ''; }
+document.querySelector('#search')?.addEventListener('input', event => {
+  const term = event.target.value.trim().toLocaleLowerCase('vi');
+  let count = 0;
+  for(const row of document.querySelectorAll('tbody tr')){
+    row.hidden = !row.textContent.toLocaleLowerCase('vi').includes(term);
+    if(!row.hidden) count++;
+  }
+  document.querySelector('#count').textContent = count + ' bản ghi';
 });
-
-const roleSelect = document.querySelector('[data-role]');
-if (roleSelect) {
-  const toggle = () => document.querySelectorAll('[data-ref]').forEach(label => {
-    label.hidden = label.dataset.ref !== roleSelect.value;
-    const select = label.querySelector('select');
-    select.disabled = label.hidden;
-    select.required = !label.hidden;
+const role = document.querySelector('#role-select');
+function showProfile(){
+  document.querySelectorAll('[data-link]').forEach(label => {
+    label.hidden = label.dataset.link !== 'Ma'+role.value;
+    label.style.display = label.hidden ? 'none' : '';
+    label.querySelector('select').disabled = label.hidden;
+    label.querySelector('select').required = !label.hidden;
   });
-  roleSelect.addEventListener('change', toggle);
-  toggle();
-}
-const queryBox = document.querySelector('[data-filter]');
-if (queryBox) {
-  const entries = Array.from(document.querySelectorAll('[data-entry]'));
-  const group = document.querySelector('[data-group]');
-  const prev = document.querySelector('[data-prev]');
-  const next = document.querySelector('[data-next]');
-  const norm = value => value.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'').replaceAll('đ','d');
-  const params = new URLSearchParams(location.search);
-  if (params.get('q')) queryBox.value = params.get('q');
-  if (group && params.get('group')) group.value = params.get('group');
-  let page = Math.max(0, (parseInt(params.get('page') || '1', 10) || 1) - 1);
-  function show(sync = false) {
-    const q = norm(queryBox.value.trim());
-    const subset = entries.filter(row => (!group || !group.value || group.value === row.dataset.groupName) &&
-      norm(row.textContent).includes(q));
-    const maxPage = Math.max(0, Math.ceil(subset.length / 10) - 1);
-    if (page > maxPage) page = maxPage;
-    const start = page*10;
-    entries.forEach(row => row.hidden = true);
-    subset.slice(start,start+10).forEach(row => row.hidden = false);
-    document.querySelector('[data-range]').textContent = subset.length ?
-      (start+1)+'–'+Math.min(start+10,subset.length)+' / '+subset.length+' kết quả' : 'Không tìm thấy dữ liệu';
-    prev.disabled = !page;
-    next.disabled = start+10 >= subset.length;
-    if (sync) {
-      const url = new URL(location.href);
-      if (queryBox.value.trim()) url.searchParams.set('q', queryBox.value.trim()); else url.searchParams.delete('q');
-      if (group && group.value) url.searchParams.set('group', group.value); else url.searchParams.delete('group');
-      if (page > 0) url.searchParams.set('page', String(page + 1)); else url.searchParams.delete('page');
-      history.replaceState(null, '', url);
-    }
-  }
-  prev.onclick = () => {page--; show(true);};
-  next.onclick = () => {page++; show(true);};
-  queryBox.oninput = () => {page=0; show(true);};
-  if (group) group.onchange = () => {page=0; show(true);};
-  show(false);
 }
+if(role){role.addEventListener('change',showProfile);showProfile();}
+document.querySelectorAll('[data-clear]').forEach(button => {
+  button.onclick = event => {
+    if(!confirm('Xóa hai đầu điểm và giữ đăng ký lớp?')) return event.preventDefault();
+    button.form.elements.DiemQT.value = '';
+    button.form.elements.DiemThi.value = '';
+  };
+});
diff --git a/qldiem66/public/index.php b/qldiem66/public/index.php
index abb1345..629b430 100644
--- a/qldiem66/public/index.php
+++ b/qldiem66/public/index.php
@@ -1,98 +1,87 @@
 <?php
 declare(strict_types=1);
-if (!in_array($_SERVER['REMOTE_ADDR']??'', ['127.0.0.1','::1','::ffff:127.0.0.1'],true)) {
-    http_response_code(403); exit('Chỉ mở trên máy cài đặt.');
-}
-ini_set('display_errors','0');
-require_once dirname(__DIR__).'/app/paths.php';
-define('BASE_URL', projectBaseUrl());
-define('PUBLIC_URL', BASE_URL.'public/');
-if (!empty($_SERVER['PATH_INFO'])) { http_response_code(404); exit; }
-require_once dirname(__DIR__).'/app/session.php';
-startProjectSession();
-header('Content-Type: text/html; charset=utf-8');
+if(!in_array($_SERVER['REMOTE_ADDR'],['::1','127.0.0.1'],true)){http_response_code(403);exit;}
 header('Cache-Control: no-store');
-header("Content-Security-Policy: default-src 'self'; frame-ancestors 'none'; form-action 'self'; base-uri 'none'");
-header('X-Content-Type-Options: nosniff');
-define('BASE',dirname(__DIR__));
-require BASE.'/app/helpers.php';
-require BASE.'/app/Models/Registration.php';
-require BASE.'/app/Models/School.php';
-require BASE.'/app/Controllers/AuthController.php';
-require BASE.'/app/Controllers/SchoolController.php';
-require BASE.'/app/startup.php';
-$auth=new AuthController($cfg);
+header("Content-Security-Policy: default-src 'self'; frame-ancestors 'none'; form-action 'self'");
+require __DIR__.'/../app/Models/School.php';
+require __DIR__.'/../app/helpers.php';
+require __DIR__.'/../app/Models/Registration.php';
+require __DIR__.'/../app/Controllers/AuthController.php';
+require __DIR__.'/../app/Controllers/SchoolController.php';
+define('PUBLIC_URL','./');
+define('BASE_URL',rtrim(str_replace('\\','/',dirname($_SERVER['SCRIPT_NAME'])),'/').'/');
+require __DIR__.'/../app/session.php';
+startProjectSession();
+if(time()-($_SESSION['last']??time())>1800) $_SESSION=[];
+$_SESSION['last']=time();
+$_SESSION['csrf']??=bin2hex(random_bytes(24));
 $flash=$_SESSION['flash']??null;
 unset($_SESSION['flash']);
-$oldInput=$_SESSION['old']??[];
-unset($_SESSION['old']);
-$GLOBALS['oldInput']=is_array($oldInput)?$oldInput:[];
 $me=null;
-$page=['file'=>'login','title'=>'Đăng nhập'];
-if(isset($_GET['register']))$page=['file'=>'register','title'=>'Đăng ký'];
+$title='Đăng nhập';
+$page=['file'=>isset($_GET['register'])?'register':'login'];
+if(isset($_GET['register'])) $title='Đăng ký';
+$tab=is_string($_GET['tab']??null)?$_GET['tab']:'home';
 $post=$_SERVER['REQUEST_METHOD']==='POST';
-$who=null;
-try {
-    if ($post) {
-        $sent=$_POST['csrf']??null;
-        if (!is_string($sent) || !is_string($_SESSION['csrf']??null) || !hash_equals($_SESSION['csrf'],$sent)) {
-            $_SESSION['flash']=['bad','Biểu mẫu hết hạn hoặc phiên đã thay đổi. Vui lòng nhập lại và gửi biểu mẫu mới.'];
-            go(isset($_GET['register']) ? ['register'=>1] : array_intersect_key($_GET,array_flip(['tab','id','edit','view','new'])));
+try{
+    if($post){
+        if(!hash_equals($_SESSION['csrf'],old('csrf'))) throw new RuntimeException('Phiên đã hết hạn. Vui lòng thử lại.');
+        $action=old('action');
+        if($action==='logout'){
+            $_SESSION=[];
+            session_destroy();
+            header('Location: index.php',true,303);exit;
         }
-        $action=input('action',20);
-        if ($action==='logout') { $auth->logout(); go(); }
-        if ($action==='register' && !isset($_SESSION['user'])) {
-            Registration::submit();
-            $_SESSION['flash']=['ok','Đã gửi yêu cầu. Liên hệ quản trị viên để nhận mật khẩu sau khi duyệt.'];
-            go();
+        if(!isset($_SESSION['user'])){
+            if($action==='login') login();
+            if($action==='register'){
+                registerStudent();
+                $_SESSION['flash']=['success','Đã gửi yêu cầu. Đăng nhập sau khi quản trị viên duyệt.'];
+            }
+            header('Location: index.php',true,303);exit;
         }
-        if ($action==='login') $auth->login();
     }
-    $who=$auth->resume();
-    if ($who) {
-        $me=$who->me;
-        $controller=new SchoolController($who);
-        if ($post && $action==='dismiss_cred'){
-            unset($_SESSION['approved_cred']);
-            go(['tab'=>'accounts']);
+    if(isset($_SESSION['user'])){
+        $hash=query66('EXEC dbo.sp_WebLogin @p0',[$_SESSION['user']])[0]['MatKhauHash']??null;
+        if(!$hash || !hash_equals($_SESSION['stamp']??'',hash('sha256',$hash))) throw new RuntimeException('Vui lòng đăng nhập lại.',50100);
+        $me=school('SELECT * FROM dbo.v_Toi')[0]??null;
+        if(!$me) throw new RuntimeException('Tài khoản không hoạt động.');
+        $role=$me['VaiTro'];
+        $nav=menus($role);
+        if(!isset($nav[$tab])){http_response_code(403);exit('Bạn không có quyền mở trang này.');}
+        $title=$nav[$tab];
+        if($post){
+            save66($role,$tab,$action);
+            $_SESSION['flash']=['success','Đã lưu thay đổi.'];
+            header('Location: ?tab='.$tab,true,303);exit;
         }
-        if ($post && $action==='registration'){
-            $reviewed=Registration::review($who);
-            $_SESSION['flash']=['ok',$reviewed['message']];
-            if ($reviewed['credential']) $_SESSION['approved_cred']=$reviewed['credential'];
-            go(['tab'=>'accounts']);
+        $rows=$tab==='home'?[]:getRows($role,$tab);
+        $choices=[];
+        if($tab==='accounts'){
+            $requests=pending();
+            foreach(['students'=>'MaSV','teachers'=>'MaGV'] as $source=>$key){
+                $choices[$key]=array_diff_key(array_column(getRows($role,$source),'HoTen',$key),
+                    array_flip(array_filter(array_column($rows,$key),'is_string')));
+            }
         }
-        if ($post) $controller->post($action);
-        $page=$controller->page();
-    } elseif ($post) {
-        throw new DomainException('Bạn cần đăng nhập lại.');
-    }
-} catch (Throwable $e) {
-    $msg=friendly($e);
-    $keep=[];
-    if ($post && is_array($_POST)) {
-        foreach ($_POST as $k=>$v) {
-            if (!is_string($v) || in_array($k,['password','newpass','csrf'],true)) continue;
-            $keep[$k]=mb_substr($v,0,300,'UTF-8');
+        if($tab==='students') $choices['MaLopHC']=array_column(getRows($role,'groups'),'TenLopHC','MaLopHC');
+        if(editor($role,$tab) && $tab==='classes'){
+            $choices['MaMon']=array_column(getRows($role,'subjects'),'TenMon','MaMon');
+            $choices['MaGV']=array_column(getRows($role,'teachers'),'HoTen','MaGV');
         }
+        if($tab==='enroll'){
+            $choices['MaSV']=array_column(getRows($role,'students'),'HoTen','MaSV');
+            $choices['MaLHP']=$choices['MaDen']=array_column($rows,'TenMon','MaLHP');
+        }
+        $page=['file'=>'dashboard'];
     }
-    if ($who && $post) {
-        $_SESSION['flash']=['bad',$msg];
-        $_SESSION['old']=$keep;
-        $back=[];
-        foreach (['tab','id','edit','view','new'] as $key) if (isset($_GET[$key]) && is_string($_GET[$key])) $back[$key]=$_GET[$key];
-        go($back);
-    }
-    if($who && !$post && !empty($_GET)){
-        $_SESSION['flash']=['bad',$msg]; go();
+}catch(Throwable $ex){
+    $flash=['error',$ex instanceof RuntimeException?$ex->getMessage():'Dữ liệu không hợp lệ.'];
+    if(!$me || $ex->getCode()===50100){unset($_SESSION['user']);$me=null;}
+    else {
+        $page=['file'=>'error'];
+        if($post){$_SESSION['flash']=$flash;header('Location: ?tab='.$tab,true,303);exit;}
     }
-    $auth->logout();
-    $me=null;
-    $GLOBALS['oldInput']=$keep;
-    $flash=['bad',$msg];
-}
-$_SESSION['csrf']??=bin2hex(random_bytes(32));
-if (!session_write_close()) {
-    http_response_code(503); exit('Không thể lưu phiên làm việc.');
 }
-renderPage($page,$me,$flash);
+require __DIR__.'/../app/Views/layout.php';
+
diff --git a/qldiem66/tools/SqlBridge.cs b/qldiem66/tools/SqlBridge.cs
new file mode 100644
index 0000000..0b66200
--- /dev/null
+++ b/qldiem66/tools/SqlBridge.cs
@@ -0,0 +1,65 @@
+using System;
+using System.Data.SqlClient;
+using System.Collections.Generic;
+using System.Text;
+using System.Web.Script.Serialization;
+using System.Text.RegularExpressions;
+
+// One local PHP call per process. Never pass passwords or SQL in the command line.
+class SqlBridge {
+    public class Request {
+        public string server, database, user, sql;
+        public string[] args;
+        public bool script, web;
+    }
+    static void Main() {
+        Console.InputEncoding = Console.OutputEncoding = new UTF8Encoding(false);
+        var json = new JavaScriptSerializer { MaxJsonLength = 16777216 };
+        var rows = new List<Dictionary<string,object>>();
+        try {
+            var r = json.Deserialize<Request>(Console.In.ReadToEnd());
+            var options = new SqlConnectionStringBuilder {
+                DataSource=r.server, InitialCatalog=r.database, IntegratedSecurity=true,
+                ConnectTimeout=5, Pooling=false, ApplicationName="HocVu66"
+            };
+            using(var db = new SqlConnection(options.ConnectionString)) {
+                db.Open();
+                using(var init = db.CreateCommand()) {
+                    init.CommandText="SET ANSI_DEFAULTS ON; SET IMPLICIT_TRANSACTIONS OFF; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF; SET NOCOUNT ON;";
+                    if(r.web) init.CommandText+="EXECUTE AS USER = 'hv_web' WITH NO REVERT;";
+                    if(r.user!=null) {
+                        if(!Regex.IsMatch(r.user, @"\Aq66_[a-z0-9_]{1,36}\z")) throw new Exception("Invalid principal");
+                        r.sql="EXECUTE AS USER = N'"+r.user+"'; IF NOT EXISTS(SELECT 1 FROM dbo.v_Toi) THROW 50100,N'Tài khoản đã khóa.',1; "+r.sql;
+                        
+                    }
+                    init.ExecuteNonQuery();
+                }
+                var batches = r.script ? Regex.Split(r.sql, @"(?im)^[ \t]*GO[ \t]*\r?$") : new[]{r.sql};
+                foreach(string batch in batches) {
+                    if(String.IsNullOrWhiteSpace(batch)) continue;
+                    using(var cmd = new SqlCommand(batch,db)) {
+                        for(int i=0;i<r.args.Length;i++)
+                            cmd.Parameters.AddWithValue("@p"+i, (object)r.args[i] ?? DBNull.Value);
+                        using(var reader = cmd.ExecuteReader()) {
+                            do {
+                                while(reader.Read()) {
+                                    var row = new Dictionary<string,object>();
+                                    for(int i=0;i<reader.FieldCount;i++) {
+                                        object v=reader.GetValue(i);
+                                        row[reader.GetName(i)] = v is DateTime ? ((DateTime)v).ToString("yyyy-MM-dd") : v==DBNull.Value ? null : v;
+                                    }
+                                    rows.Add(row);
+                                }
+                            } while(reader.NextResult());
+                        }
+                    }
+                }
+            }
+            Console.Write(json.Serialize(new {rows}));
+        } catch(Exception ex) {
+            var sql=ex as SqlException;
+            Console.Write(json.Serialize(new {error=ex.Message,number=sql==null ? -1 : sql.Number}));
+        }
+    }
+}
+
diff --git a/qldiem66/tools/account.php b/qldiem66/tools/account.php
new file mode 100644
index 0000000..4a31c15
--- /dev/null
+++ b/qldiem66/tools/account.php
@@ -0,0 +1,22 @@
+<?php
+if(PHP_SAPI!=='cli') exit;
+require __DIR__.'/../app/Models/School.php';
+try {
+    $user=$argv[2]??'';
+    if(!preg_match('/^q66_[a-z0-9_]{1,36}$/D',$user)) throw new Exception('Tên phải bắt đầu bằng q66_ và dài tối đa 40 ký tự.');
+    $pass=bin2hex(random_bytes(8));
+    $hash=password_hash($pass,PASSWORD_DEFAULT);
+    if($argv[1]==='create'){
+        $role=$argv[3]??'';
+        $id=$argv[4]??null;
+        if(!in_array($role,['SV','GV','GIAOVU','ADMIN'],true)) throw new Exception('Vai trò không hợp lệ.');
+        if(in_array($role,['SV','GV']) && (!$id || strlen($id)>15)) throw new Exception('Thiếu hoặc sai mã hồ sơ.');
+        query66('EXEC dbo.sp_TaoTaiKhoan @p0,@p1,@p2,@p3,@p4',[$user,$hash,$role,$role==='SV'?$id:null,$role==='GV'?$id:null]);
+    }elseif($argv[1]==='reset'){
+        $rows=query66('UPDATE dbo.TaiKhoan SET MatKhauHash=@p0 OUTPUT inserted.TenDangNhap WHERE TenDangNhap=@p1',[$hash,$user]);
+        if(!$rows) throw new Exception('Không tìm thấy tài khoản.');
+    }else throw new Exception('Dùng create hoặc reset.');
+    echo "$user  $pass\n";
+}catch(Throwable $e){
+    fwrite(STDERR,$e->getMessage().PHP_EOL);exit(1);
+}
diff --git a/qldiem66/tools/checks.php b/qldiem66/tools/checks.php
deleted file mode 100644
index 8d60045..0000000
--- a/qldiem66/tools/checks.php
+++ /dev/null
@@ -1,96 +0,0 @@
-<?php
-declare(strict_types=1);
-if (PHP_SAPI!=='cli') exit;
-require_once dirname(__DIR__).'/app/Models/School.php';
-require_once dirname(__DIR__).'/app/helpers.php';
-require_once dirname(__DIR__).'/app/Controllers/SchoolController.php';
-function blocked(callable $fn,string $label,array $codes=[1644]):void {
-    try { $fn(); }
-    catch(PDOException $ex) {
-        if (!in_array((int)($ex->errorInfo[1]??0),$codes,true)) throw $ex;
-        echo "[OK] Chặn $label\n";return;
-    }
-    throw new RuntimeException("Lẽ ra phải chặn $label");
-}
-function runChecks(PDO $db,array $cfg,array $pw,bool $initial=false):void {
-    $counts=[
-        "TABLES WHERE TABLE_TYPE='BASE TABLE' AND TABLE_SCHEMA"=>5,
-        "TABLES WHERE TABLE_TYPE='VIEW' AND TABLE_SCHEMA"=>9,
-        "ROUTINES WHERE ROUTINE_TYPE='FUNCTION' AND ROUTINE_SCHEMA"=>5,
-        "ROUTINES WHERE ROUTINE_TYPE='PROCEDURE' AND ROUTINE_SCHEMA"=>17,
-        "TRIGGERS WHERE TRIGGER_SCHEMA"=>5
-    ];
-    foreach ($counts as $filter=>$n) {
-        $actual=$db->query("SELECT COUNT(*) FROM information_schema.$filter=DATABASE()")->fetchColumn();
-        ensure((int)$actual===$n,"$n / $filter");
-    }
-    ensure((bool)$db->query("SELECT fn_DiemTongKet(8,7)=7.4 AND fn_DiemTongKet(6,3)=4.2
-      AND fn_DiemTongKet(6,0)=2.4 AND fn_DiemTongKet(6,NULL) IS NULL")->fetchColumn(),'Công thức, điểm 0 và NULL');
-    $people=[];
-    foreach (['admin','giaovu','gv01','gv02','tk','sv01','sv02','sv03'] as $u) {
-        $people[$u]=new School($cfg,'q66_'.$u,$pw[$u]);
-    }
-    $sv=$people['sv01'];$gv=$people['gv01'];$other=$people['gv02'];$vu=$people['giaovu'];$tk=$people['tk'];
-    ensure(count($people['admin']->accounts())>=8 && count($vu->profiles('SV'))>=3 && count($vu->profiles('GV'))>=2,'Đăng nhập và đọc hồ sơ');
-    $dsn='mysql:host='.$cfg['host'].';port='.$cfg['port'].';dbname='.$cfg['name'].';charset=utf8mb4';
-    $direct=new PDO($dsn,'q66_sv01',$pw['sv01'],[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION]);
-    blocked(fn()=>$direct->query('SELECT * FROM KetQuaHocTap'),'đọc bảng gốc bằng SV01',[1142,1143]);
-    blocked(fn()=>$sv->save('score',['HP01','SV01',9,9]),'SV gọi thủ tục nhập điểm',[1370,1142]);
-    ensure(!array_filter($sv->mine(),fn($r)=>$r['MaSV']!=='SV01'),'SV01 không thấy bạn cùng lớp');
-    ensure(!array_filter($other->classes(),fn($r)=>$r['MaGV']!=='GV02'),'GV02 chỉ thấy lớp mình dạy');
-    ensure(!$other->grades('HP04'),'GV02 không thấy danh sách HP04 của GV01');
-    $records=array_column($sv->mine(),'DiemTK','MaLHP');
-    ensure((float)($records['HP04']??-1)===8.4,'Điểm đã công bố của SV01 trong HP04');
-    ensure((int)($tk->stats('HP04')['SiSo']??0)===2,'Thống kê lớp đã công bố');
-    blocked(fn()=>$gv->save('score',['HP04','SV01',9,8]),'ghi vào lớp đã công bố');
-    if (!$initial) return;
-    if (!defined("BASE_URL")) define("BASE_URL", projectBaseUrl());
-    if (!defined("PUBLIC_URL")) define("PUBLIC_URL", BASE_URL."public/");
-    // Chạy thật các controller và view trên CLI trước khi bàn giao.
-    $_SESSION=['csrf'=>'kiem-tra-noi-bo'];
-    ob_start();
-    renderPage(['file'=>'login','title'=>'Đăng nhập'],null,null);
-    $html=ob_get_clean();
-    ensure(str_contains($html,'name="password"'),'Trang đăng nhập');
-    foreach ([['admin',[]],['giaovu',[]],['giaovu',['tab'=>'student']],['giaovu',['tab'=>'teacher']],
-        ['giaovu',['id'=>'HP01']],['gv01',[]],['gv01',['id'=>'HP01']],['tk',['id'=>'HP04']],['sv01',[]]] as [$login,$route]) {
-        $_GET=$route;
-        $m=$people[$login];
-        $page=(new SchoolController($m))->page();
-        ob_start();
-        renderPage($page,$m->me,null);
-        $html=ob_get_clean();
-        ensure(str_contains($html,'</html>') && str_contains($html,'Đăng xuất') &&
-          (!isset($route['id']) || $page['file']==='detail'),'Giao diện '.$login.' / '.$page['file']);
-    }
-    $_GET=[];
-    ensure(!isset($records['HP01']),'HP01 chưa công bố');
-    $stage=array_column($gv->classes(),'TrangThai','MaLHP')['HP01']??'';
-    if ($stage==='CHO_DUYET') $tk->save('review',['HP01','TRA']);
-    if (in_array('SV01',array_column($vu->grades('HP03'),'MaSV'),true)) $vu->save('transfer',['HP03','HP01','SV01']);
-    foreach (['SV01','SV02'] as $id) $gv->save('score',['HP01',$id,null,null]);
-    blocked(fn()=>$other->save('score',['HP01','SV01',8,7]),'GV02 chấm sai lớp');
-    blocked(fn()=>$gv->save('score',['HP01','SV01',11,7]),'điểm 11');
-    blocked(fn()=>$vu->save('enroll',['HP01','SV01','THEM']),'xếp trùng');
-    blocked(fn()=>$vu->save('transfer',['HP01','HP02','SV01']),'chuyển vào lớp đầy');
-    $db->beginTransaction();
-    try {
-        $count=$db->exec("DELETE FROM KetQuaHocTap WHERE MaLHP='HP01' AND MaSV='SV01'");
-        ensure($count===1,'Xóa thử một dòng trong giao dịch');
-        blocked(fn()=>$db->exec("INSERT INTO KetQuaHocTap(MaLHP,MaSV) VALUES('HP02','SV01')"),'trigger chặn lớp đầy sau bước xóa');
-    } finally { if ($db->inTransaction()) $db->rollBack(); }
-    ensure(in_array('SV01',array_column($vu->grades('HP01'),'MaSV'),true),'ROLLBACK khôi phục SV01');
-    $vu->save('transfer',['HP01','HP03','SV01']);
-    ensure(count($vu->grades('HP03'))===1,'Chuyển lớp hợp lệ');
-    $vu->save('transfer',['HP03','HP01','SV01']);
-    $gv->save('score',['HP01','SV01',8,7]);
-    $gv->save('score',['HP01','SV02',6,null]);
-    blocked(fn()=>$gv->save('review',['HP01','GUI']),'gửi khi thiếu điểm');
-    $gv->save('score',['HP01','SV02',6,3]);
-    $gv->save('review',['HP01','GUI']);
-    blocked(fn()=>$gv->save('score',['HP01','SV01',10,10]),'sửa khi chờ duyệt');
-    ensure(count($tk->grades('HP01'))===2,'Trưởng khoa nhận bảng điểm');
-    $tk->save('review',['HP01','TRA']);
-    foreach (['SV01','SV02'] as $id) $gv->save('score',['HP01',$id,null,null]);
-    ensure(count($gv->grades('HP01'))===2,'Trả lớp về trạng thái ban đầu');
-}
diff --git a/qldiem66/tools/common.php b/qldiem66/tools/common.php
deleted file mode 100644
index 3f825d2..0000000
--- a/qldiem66/tools/common.php
+++ /dev/null
@@ -1,60 +0,0 @@
-<?php
-declare(strict_types=1);
-if (PHP_SAPI!=='cli') { http_response_code(403); exit; }
-if (PHP_VERSION_ID<80000) {fwrite(STDERR,"Cần PHP 8.0 trở lên.\n");exit(1);}
-foreach (['pdo_mysql','openssl','mbstring'] as $mod) {
-    if (!extension_loaded($mod)) { fwrite(STDERR,"Cần mở extension $mod trong php.ini\n"); exit(1); }
-}
-$root=dirname(__DIR__);
-$config=require $root.'/config.php';
-require_once $root.'/app/paths.php';
-$private=privateDirectory();
-$passfile=$private.'/tai-khoan.json';
-$roles=['ADMIN'=>'q66_r_admin','GIAOVU'=>'q66_r_giaovu','TK'=>'q66_r_tk','GV'=>'q66_r_gv','SV'=>'q66_r_sv'];
-function adminDB(bool $select=true): PDO {
-    global $config;
-    $dsn='mysql:host='.$config['host'].';port='.$config['port'].';charset=utf8mb4';
-    if ($select) $dsn.=';dbname='.$config['name'];
-    $admin=getenv('QL66_DB_ADMIN')?:'root';
-    $pw=getenv('QL66_DB_PASSWORD');
-    try {
-        return new PDO($dsn,$admin,$pw===false?'':$pw,[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,PDO::ATTR_EMULATE_PREPARES=>false]);
-    } catch (PDOException $e) {
-        if (($e->errorInfo[1]??0)==1045) throw new RuntimeException('Sai mật khẩu quản trị. Đặt QL66_DB_PASSWORD cho phiên terminal này.');
-        throw $e;
-    }
-}
-function statements(string $path): Generator {
-    $delim=';'; $buf='';
-    foreach (file($path,FILE_IGNORE_NEW_LINES) as $line) {
-        $s=trim($line);
-        if ($s==='' || str_starts_with($s,'--')) continue;
-        if (preg_match('/^DELIMITER\s+(\S+)$/i',$s,$m)) {
-            if ($buf!=='') throw new RuntimeException("Câu SQL chưa kết thúc tại $path");
-            $delim=$m[1];continue;
-        }
-        $buf.=rtrim($line)."\n";
-        if (str_ends_with($s,$delim)) {
-            yield substr(rtrim($buf),0,-strlen($delim));
-            $buf='';
-        }
-    }
-    if (trim($buf)!=='') throw new RuntimeException("Thiếu dấu kết thúc SQL tại $path");
-}
-function storePrivate(string $file,array $data):void {
-    $json=json_encode($data,JSON_THROW_ON_ERROR|JSON_PRETTY_PRINT|JSON_UNESCAPED_UNICODE);
-    if(file_put_contents($file,$json,LOCK_EX)!==strlen($json)) throw new RuntimeException("Không ghi được $file");
-}
-function loadPrivate(string $file): array {
-    return json_decode(file_get_contents($file),true,512,JSON_THROW_ON_ERROR);
-}
-function ensure(bool $ok,string $name):void {
-    if (!$ok) throw new RuntimeException("Chưa đạt: $name");
-    echo "[OK] $name\n";
-}
-function freshPassword():string {return bin2hex(random_bytes(6)).'Aa7!';}
-function reportError(Throwable $e):void {
-    $msg=preg_replace("/'[^']{10,}'/","'[ẩn]'",$e->getMessage());
-    fwrite(STDERR,"LỖI: ".$msg.PHP_EOL);
-    exit(1);
-}
diff --git a/qldiem66/tools/install.php b/qldiem66/tools/install.php
index 66022c5..69ba31d 100644
--- a/qldiem66/tools/install.php
+++ b/qldiem66/tools/install.php
@@ -1,77 +1,29 @@
 <?php
-declare(strict_types=1);
-require __DIR__.'/common.php';
+if(PHP_SAPI!=='cli') exit;
+require __DIR__.'/../app/Models/School.php';
 try {
-    $pdo=adminDB(false);
-    $pdo->exec("SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci");
-    $version=$pdo->query('SELECT VERSION()')->fetchColumn();
-    if (stripos($version,'MariaDB')===false || version_compare($version,'10.4','<')) {
-        throw new RuntimeException("Cần MariaDB từ 10.4. Phiên bản đang kết nối: $version");
+    $db=query66('SELECT DB_ID(@p0) AS id',[DATABASE],null,'master');
+    if($db[0]['id']===null){
+        echo "Cài CSDL mới trên ".SERVER66.PHP_EOL;
+        $script=file_get_contents(__DIR__.'/../database/00_CaiDat.sql');
+        $rows=query66(ltrim($script,"\xEF\xBB\xBF"),[],null,'master',true);
+        $summary=array_values(array_filter($rows,fn($r)=>isset($r["TongSo"],$r["Dat"])))[0]??[];
+        if(($summary['Dat']??0)!==24 || $summary['TongSo']!==24) throw new Exception('Hãy kiểm tra lại 08_quanly.sql.');
+        echo "Đạt 24/24 kiểm thử SQL.\n";
     }
-    echo "MariaDB $version\n";
-    $statefile=$private.'/install.json';
-    $names=['admin','giaovu','tk','gv01','gv02','sv01','sv02','sv03'];
-    $identity=hash('sha256',$config['session_key'].'|'.$config['port']);
-    if (file_exists($statefile)) {
-        $state=loadPrivate($statefile);
-        // Accept legacy identities only when the original path is supplied explicitly.
-        $oldRoot=getenv('QL66_PREVIOUS_ROOT') ?: $root;
-        $legacyIdentity=hash('sha256',$config['session_key'].'|'.$config['port'].'|'.$oldRoot);
-        if (!in_array($state['identity'],[$identity,$legacyIdentity],true) || !is_file($passfile))
-            throw new RuntimeException('Đã có một bản cài khác. Dừng để bảo vệ dữ liệu.');
-        $passes=loadPrivate($passfile);
-        if ($state['identity']!==$identity) { $state['identity']=$identity; storePrivate($statefile,$state); }
-        if (!empty($state['done'])) {echo "Đã cài. Tài khoản ở $passfile\n";exit(0);}
-        if (!in_array('--resume',$argv,true))
-            throw new RuntimeException('Cài chưa hoàn tất. Sau khi sửa lỗi chạy tools/install.php --resume');
-
-    } else {
-        if ($pdo->query("SELECT COUNT(*) FROM information_schema.SCHEMATA WHERE SCHEMA_NAME='qldiem66_demo'")->fetchColumn()
-          || $pdo->query("SELECT COUNT(*) FROM mysql.user WHERE LEFT(User,4)='q66_'")->fetchColumn()
-          || file_exists($passfile)) {
-            throw new RuntimeException('Tên CSDL, tài khoản q66_ hoặc tệp tài khoản đã tồn tại. Không ghi đè.');
-        }
-        if (!is_dir($private) && !mkdir($private,0700)) throw new RuntimeException('Không tạo được thư mục riêng.');
-        $passes=[];
-        foreach ($names as $name) $passes[$name]=freshPassword();
-        $state=['next'=>0,'identity'=>$identity,'done'=>false];
-        storePrivate($passfile,$passes);
-        storePrivate($statefile,$state);
-    }
-    $pdo->exec("SET sql_mode='STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION'");
-    $idx=0;
-    if (!empty($state['next'])) {
-        $pdo->exec('USE qldiem66_demo');
+    query66(file_get_contents(__DIR__.'/../database/09_web.sql'),[],null,DATABASE,true);
+    $names=['admin','giaovu','gv01','gv02','sv01','sv02','sv03'];
+    foreach($names as $name){
+        $user='q66_'.$name;
+        $password=bin2hex(random_bytes(8));
+        $result=query66("UPDATE dbo.TaiKhoan SET MatKhauHash=@p0 OUTPUT inserted.TenDangNhap WHERE TenDangNhap=@p1 AND MatKhauHash='DEMO_ONLY'",
+            [password_hash($password,PASSWORD_DEFAULT),$user]);
+        if($result) echo "$user  $password\n";
     }
-    foreach (['01_schema','02_logic','03_procedures','04_demo','05_roles','06_users','08_quanly'] as $file) {
-        $n=0;
-        foreach (statements($root.'/database/'.$file.'.sql') as $query) {
-            ++$n;
-            if ($idx++<$state['next']) continue;
-            if ($file==='06_users' && str_starts_with($query,'CREATE USER')) {
-                if (!preg_match("/'q66_([a-z0-9]+)'@/",$query,$m) || !isset($passes[$m[1]]))
-                    throw new RuntimeException('Tên tài khoản trong SQL chưa khớp.');
-                $query=str_replace('?',$pdo->quote($passes[$m[1]]),$query);
-            }
-            $pdo->exec($query);
-            if ($file==='04_demo' ? ($query==='COMMIT') : !$pdo->inTransaction()) {
-                $state['next']=$idx;
-                storePrivate($statefile,$state);
-            }
-        }
-        echo "[OK] $file.sql\n";
-    }
-    unset($file,$n);
-    echo "Kiểm tra quyền, giao diện và nghiệp vụ...\n";
-    require __DIR__.'/checks.php';
-    runChecks($pdo,$config,$passes,true);
-    $state['done']=true;
-    storePrivate($statefile,$state);
-    echo "\nĐã cài cơ sở dữ liệu và vượt qua các kiểm thử.\nTài khoản đăng nhập (chỉ cho máy demo):\n";
-    foreach ($passes as $name=>$pw) echo str_pad($name,12).$pw."\n";
-    echo "Bản riêng: $passfile\nKhông gửi tệp mật khẩu cho người khác.\n";
-} catch(Throwable $error) {
-    if (isset($pdo) && $pdo->inTransaction()) $pdo->rollBack();
-    if (isset($file,$n)) fwrite(STDERR,"Bước đang xử lý: $file.sql, câu $n\n");
-    reportError($error);
+    echo "Lưu riêng các mật khẩu vừa cấp. Lần sau không hiển thị lại.\n";
+    if(!query66('SELECT 1 AS ok FROM dbo.v_Toi',[],'q66_admin')) throw new Exception('Kiểm tra q66_admin.');
+} catch(Throwable $e) {
+    fwrite(STDERR,SERVER66.' / '.$e->getMessage().PHP_EOL);
+    exit(1);
 }
+
diff --git a/qldiem66/tools/provision.php b/qldiem66/tools/provision.php
deleted file mode 100644
index ea4a06e..0000000
--- a/qldiem66/tools/provision.php
+++ /dev/null
@@ -1,41 +0,0 @@
-<?php
-declare(strict_types=1);
-require __DIR__.'/common.php';
-try {
-    $alias=strtolower($argv[1]??'');
-    $role=strtoupper($argv[2]??'');
-    $ref=strtoupper($argv[3]??'');
-    if (!preg_match('/^[a-z][a-z0-9_]{1,19}$/D',$alias) || !isset($roles[$role]) ||
-        (in_array($role,['SV','GV'],true) && !preg_match('/^[A-Z0-9_]{1,15}$/D',$ref))) {
-        throw new RuntimeException('Ví dụ: php tools/provision.php sv04 SV SV04 hoặc php tools/provision.php gvuk GIAOVU');
-    }
-    $pdo=adminDB(); $login='q66_'.$alias;
-    $check=$pdo->prepare('SELECT COUNT(*) FROM mysql.user WHERE User=?');
-    $check->execute([$login]);
-    if ($check->fetchColumn()) throw new RuntimeException('Tên đã tồn tại.');
-    if ($role==='SV'||$role==='GV') {
-        $table=$role==='SV'?'SinhVien':'GiangVien';
-        $check=$pdo->prepare("SELECT COUNT(*) FROM $table x LEFT JOIN TaiKhoan a ON x.Ma$role=a.Ma$role
-            WHERE x.Ma$role=? AND a.TenDangNhap IS NULL");
-        $check->execute([$ref]);
-        if ((int)$check->fetchColumn()!==1) throw new RuntimeException('Hồ sơ thiếu hoặc đã được cấp tài khoản.');
-    }
-    $pass=freshPassword();
-    $created=[];
-    try {
-        foreach (['localhost','127.0.0.1'] as $host) {
-            $u=$pdo->quote($login).'@'.$pdo->quote($host);
-            $pdo->exec("CREATE USER $u IDENTIFIED BY ".$pdo->quote($pass));
-            $created[]=$u;
-            $pdo->exec("GRANT ".$roles[$role]." TO $u");
-            $pdo->exec("SET DEFAULT ROLE ".$roles[$role]." FOR $u");
-        }
-        $pdo->prepare('INSERT INTO TaiKhoan(TenDangNhap,VaiTro,MaSV,MaGV) VALUES(?,?,?,?)')
-            ->execute([$login,$role,$role==='SV'?$ref:null,$role==='GV'?$ref:null]);
-    } catch(Throwable $e) {
-        // Chỉ hoàn tác các tài khoản mới do chính lần chạy này tạo.
-        foreach ($created as $u) $pdo->exec("DROP USER $u");
-        throw $e;
-    }
-    echo "Đăng nhập web: $alias\nMật khẩu mới (lưu riêng): $pass\n";
-} catch (Throwable $e) {reportError($e);}
diff --git a/qldiem66/tools/test-crud.php b/qldiem66/tools/test-crud.php
deleted file mode 100644
index a1ded29..0000000
--- a/qldiem66/tools/test-crud.php
+++ /dev/null
@@ -1,84 +0,0 @@
-<?php
-declare(strict_types=1);
-if(PHP_SAPI!=='cli') exit;
-require_once __DIR__.'/common.php';
-require_once $root.'/app/helpers.php';
-require_once $root.'/app/Models/School.php';
-require_once $root.'/app/Controllers/SchoolController.php';
-
-function checkPortal66(array $cfg,string $passwordFile):void {
-    $pw=loadPrivate($passwordFile);
-    $cases=['admin'=>'ADMIN','giaovu'=>'GIAOVU','tk'=>'TK','gv01'=>'GV','sv01'=>'SV'];
-    $_SESSION=['csrf'=>'cli'];
-    $checked=0;$attempts=0;
-    foreach($cases as $name=>$r){
-        if(empty($pw[$name]))continue;
-        try{$model=new School($cfg,'q66_'.$name,$pw[$name]);}
-        catch(Throwable $e){
-            if($e instanceof DomainException || ($e instanceof PDOException && in_array((int)($e->errorInfo[1]??0),[1044,1045],true))){
-                echo "Bỏ qua tài khoản mẫu đã khóa/đổi thông tin: $name\n"; continue;
-            }
-            throw $e;
-        }
-        if($model->me['VaiTro']!==$r)continue;
-        $checked++;
-        $controller=new SchoolController($model);
-        $routes=[];
-        foreach(menus66($r) as $tab=>$label) $routes[]=['tab'=>$tab];
-        if(in_array($r,['GIAOVU','ADMIN'],true)){
-            $routes[]=['tab'=>'student','new'=>'1']; $routes[]=['tab'=>'teacher','new'=>'1'];
-            foreach(['student'=>'SV','teacher'=>'GV'] as $tab=>$kind){
-                $first=$model->directory($kind)[0]['Ma']??null;
-                if($first){$routes[]=['tab'=>$tab,'view'=>$first];$routes[]=['tab'=>$tab,'edit'=>$first];}
-            }
-        }
-        if($r==='ADMIN')$routes[]=['tab'=>'accounts','new'=>'1'];
-        if($r!=='SV'){
-            $first=$model->classes()[0]['MaLHP']??null;
-            if($first)$routes[]=['tab'=>'classes','id'=>$first];
-        }
-        foreach($routes as $args){
-            $_GET=$args;
-            $view=$controller->page();
-            ob_start();
-            try {renderPage($view,$model->me,null);$html=ob_get_contents();}
-            finally {ob_end_clean();}
-            if(!str_contains($html,'</html>')||!str_contains($html,'Đăng xuất')||$view['tab']!==$args['tab'])
-                throw new RuntimeException("Lỗi màn hình $name / ".$args['tab']);
-            $attempts++;
-        }
-        echo "[OK] Giao diện $r\n";
-    }
-    echo "Đã kiểm tra $attempts lượt mở trang cho $checked vai trò.\n";
-    if(empty($pw['giaovu'])){echo "Chưa chạy thử CRUD do thiếu đăng nhập mẫu.\n";return;}
-    $dsn='mysql:host='.$cfg['host'].';port='.$cfg['port'].';dbname='.$cfg['name'].';charset=utf8mb4';
-    try{$test=new PDO($dsn,'q66_giaovu',$pw['giaovu'],[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION]);}
-    catch(PDOException $e){if(($e->errorInfo[1]??0)==1045){echo "Mật khẩu mẫu thay đổi. Bỏ qua kiểm thử ghi.\n";return;}throw $e;}
-    $test->exec('SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci');
-    $test->setAttribute(PDO::ATTR_EMULATE_PREPARES,false);
-    echo "[OK] Đối chiếu CRUD: ".$test->query("SELECT @@collation_connection")->fetchColumn()."\n";
-    if($test->query('SELECT VaiTro FROM v_Toi')->fetchColumn()!=='GIAOVU'){echo "Bỏ qua thử ghi vì tài khoản giáo vụ đã thay đổi.\n";return;}
-    $id='TEST'.strtoupper(bin2hex(random_bytes(5)));
-    $test->beginTransaction();
-    try{
-        $save=$test->prepare('CALL sp_HoSo66(?,?,?,?,?,?,?,?,?,?,?)');
-        $read=$test->prepare('SELECT HoTen FROM v_DanhBa66 WHERE Loai COLLATE utf8mb4_unicode_ci=? AND Ma=?');
-        $del=$test->prepare('CALL sp_Xoa66(?,?)');
-        foreach(['SV','GV'] as $kind){
-            foreach([0,1] as $edit){
-                $label=$edit?'Sau khi sửa':'Mới tạo';
-                echo "Thử $kind ".($edit?'sửa':'thêm')." và đọc lại\n";
-                $save->execute([$kind,$id,$label,'DEMO',$id.'@example.org',null,null,null,null,null,$edit]);
-                $save->closeCursor();$read->execute([$kind,$id]);
-                if($read->fetchColumn()!==$label)throw new RuntimeException("Kiểm tra lưu $kind thất bại.");
-                $read->closeCursor();
-            }
-            $del->execute([$kind,$id]);$del->closeCursor();
-            $read->execute([$kind,$id]);
-            if($read->fetchColumn()!==false)throw new RuntimeException("Kiểm tra xóa $kind thất bại.");
-            $read->closeCursor();
-            echo "[OK] Thêm, xem, sửa, xóa $kind\n";
-        }
-    }finally{if($test->inTransaction())$test->rollBack();}
-}
-if(realpath($_SERVER['SCRIPT_FILENAME']??'')===__FILE__)checkPortal66($config,$passfile);
diff --git a/qldiem66/tools/test.php b/qldiem66/tools/test.php
index 0662b48..a1afaa9 100644
--- a/qldiem66/tools/test.php
+++ b/qldiem66/tools/test.php
@@ -1,6 +1,78 @@
 <?php
-declare(strict_types=1);
-require __DIR__.'/common.php';
-require __DIR__.'/checks.php';
-try { runChecks(adminDB(),$config,loadPrivate($passfile)); }
-catch (Throwable $e) { reportError($e); }
+if(PHP_SAPI!=='cli') exit;
+require __DIR__.'/../app/helpers.php';
+require __DIR__.'/../app/Controllers/SchoolController.php';
+define('PUBLIC_URL','./');
+set_error_handler(function($n,$s){throw new Exception($s);});
+function check66($ok,$msg){if(!$ok) throw new Exception($msg);}
+function school($sql,$args=[]){
+    global $lastCall;
+    $lastCall=[$sql,$args];
+    return [];
+}
+$_SESSION=['csrf'=>'test'];
+$flash=null;
+$page=['file'=>'dashboard'];
+$choices=[];
+$count=0;
+$permissions=file_get_contents(__DIR__.'/../database/05_roles.sql');
+foreach(['ADMIN','GIAOVU','GV','SV'] as $role){
+    $nav=menus($role);
+    $me=['TenDangNhap'=>'q66_test','VaiTro'=>$role];
+    foreach($nav as $tab=>$title){
+        $rows=[];
+        if($tab!=='home'){
+            getRows($role,$tab);
+            preg_match('/dbo\.(\w+)/',$lastCall[0],$m);
+            check66(preg_match('/GRANT (SELECT|EXECUTE) ON dbo\.'.$m[1].' TO [^;]*q66_r_'.strtolower($role).'\b/',$permissions),"Quyền $role $tab");
+            $rows=[['MaSV'=>'SV01','MaGV'=>'GV01','MaMon'=>'CSDL','MaLHP'=>'HP01','HoTen'=>'Sơn <test>','HoatDong'=>true,'TenDangNhap'=>'q66_sv01','DiemQT'=>8,'DiemThi'=>7.5]];
+        }
+        ob_start();
+        require __DIR__.'/../app/Views/layout.php';
+        $html=ob_get_clean();
+        check66(str_contains($html,$title)&& !str_contains($html,'<test>'),"HTML $role $tab");
+        $count++;
+    }
+}
+echo "$count trang mô phỏng cho 4 vai trò.\n";
+$_POST=['MaSV'=>'SV01','MaLHP'=>'HP01','MaDen'=>'HP03','DiemQT'=>'8','DiemThi'=>'7,5','MaMon'=>'CSDL','TenMon'=>'Cơ sở dữ liệu','SoTinChi'=>'3','TenDangNhap'=>'q66_sv02','HoatDong'=>'0','Email'=>'test@example.org','MaGV'=>'GV01','HoTen'=>'Thế Sơn','MaLopHC'=>'66HTTT1','HocKy'=>'1','NamHoc'=>'2026','SiSoToiDa'=>'40'];
+foreach(EDITORS as $tab=>[$proc,$cols]){
+    foreach(['THEM','SUA','XOA'] as $op){
+        save66('ADMIN',$tab,$op);
+        check66(str_contains($lastCall[0],$proc)&&count($lastCall[1])===($op==='XOA'?2:count(explode(' ',$cols))+1),$tab);
+    }
+}
+foreach([['GV','grades','grade'],['GIAOVU','enroll','move'],['GIAOVU','enroll','add'],['GIAOVU','enroll','remove'],['ADMIN','accounts','toggle'],['SV','profile','contact']] as $case){
+    save66(...$case);
+    if($case[1]==='grades') check66($lastCall[1]===['SV01','HP01','8','7.5'],'Điểm');
+}
+$_POST['DiemThi']='10.01';
+foreach([['GV','grades','grade'],['SV','grades','grade'],['GV','classes','XOA'],['ADMIN','enroll','add'],['GIAOVU','accounts','toggle']] as $case){
+    try{save66(...$case);}catch(RuntimeException $e){continue;}
+    throw new Exception('Phải từ chối '.implode(' ',$case));
+}
+echo "Đạt 18 ca ánh xạ thao tác và 5 ca từ chối.\n";
+require __DIR__.'/../app/Models/Registration.php';
+$dir=sys_get_temp_dir().'/test66_'.bin2hex(random_bytes(6));
+putenv('HOCVU_QUEUE='.$dir);
+$_SESSION['user']='q66_admin';
+$_POST+=['newPassword'=>'test-password','repeatPassword'=>'test-password','VaiTro'=>'SV'];
+registerStudent();
+$request=pending();
+check66(count($request)===1 && password_verify('test-password',current($request)['hash']),'Đăng ký');
+try{registerStudent();throw new Exception('Trùng hồ sơ');}catch(RuntimeException $e){}
+$_POST['requestId']=array_key_first($request);
+try{save66('SV','accounts','approve');throw new Exception('Sai quyền');}catch(RuntimeException $e){}
+save66('ADMIN','accounts','approve');
+check66(!pending() && $lastCall[1][3]==='SV' && $lastCall[1][4]==='SV01','Duyệt');
+registerStudent();
+$_POST['requestId']=array_key_first(pending());
+save66('ADMIN','accounts','reject');
+check66(!pending(),'Từ chối');
+foreach(['add','edit','delete'] as $op){
+ save66('ADMIN','accounts',$op);
+ check66($lastCall[1][0]===$op && $lastCall[1][1]==='q66_sv02',$op);
+}
+unlink($dir.'/queue.lock');
+rmdir($dir);
+echo "Đạt kiểm thử đăng ký, chống trùng, phân quyền, duyệt, từ chối, thêm, sửa và xóa tài khoản (SQL mô phỏng).\n";
