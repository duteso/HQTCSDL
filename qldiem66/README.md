# QUẢN LÝ SINH VIÊN

Ứng dụng PHP MVC thuần, dùng XAMPP trên Windows. Cần PHP 8.0 trở lên, pdo_mysql, openssl, mbstring và MariaDB 10.4 trở lên. Không cần Composer, Node, kết nối mạng hay mod_rewrite. Dùng cục bộ cho bài tập.

## Chạy với XAMPP trên Windows

1. Clone repo vào C:\xampp\htdocs\HQTCSDL và bật Apache, MySQL.
2. Mở http://localhost/HQTCSDL/ (đổi tên thư mục hoặc cổng Apache nếu cần).
3. Đăng nhập bằng tài khoản trong C:\xampp\qldiem66-private\tai-khoan.json. Giữ kín tệp này.

Lần đầu trên máy mới, ứng dụng tự chạy bộ cài PHP CLI của XAMPP, gồm SQL 01–06 và 08. Cần bật proc_open và có quyền ghi thư mục dự án, thư mục riêng cạnh htdocs. Mặc định MariaDB dùng 127.0.0.1 cổng 3306, root mật khẩu trống. Nếu khác, đặt biến môi trường QL66_DB_PORT, QL66_DB_ADMIN, QL66_DB_PASSWORD cho Apache trước khi khởi động. Không commit mật khẩu.

Nếu đã có CSDL, ứng dụng giữ nguyên dữ liệu và tài khoản. Giữ local.php và thư mục riêng khi chuyển máy. Bản clone thiếu local.php sẽ tạo khóa phiên mới. Nếu thiếu tệp tài khoản cũ, liên hệ người quản trị để khôi phục. Nếu cài dở, kiểm tra trạng thái trước khi tiếp tục thủ công bằng tools/install.php --resume trong qldiem66.

## Di chuyển bản đã cài

Giữ lại local.php của bản cũ khi thay mã nguồn; không đưa tệp này lên GitHub. Giữ nguyên thư mục qldiem66-private cạnh htdocs và CSDL hiện có. Không chạy lại trình cài chỉ vì đổi đường dẫn. Phiên đăng nhập cũ không dùng lại ở URL mới; tải lại trang và đăng nhập lại. Ví dụ URL mới: http://localhost/BTL/Nhom11/quanly/.

Nếu cần chạy lại trình cài với trạng thái cũ sau khi di chuyển, đặt `$env:QL66_PREVIOUS_ROOT` bằng đường dẫn tuyệt đối của dự án trước khi di chuyển (đúng như lúc cài). Trình cài xác thực khóa cấu hình trước khi cập nhật định danh. Nếu từng chạy bản lỗi ở thư mục lồng nhau, kiểm tra thư mục qldiem66-private bị tạo nhầm bên trong htdocs; sao lưu và chuyển dữ liệu cần thiết ra ngoài htdocs, không ghi đè dữ liệu hiện có.

Tên CSDL và thư mục dữ liệu riêng là định danh ứng dụng cố định, không phụ thuộc tên thư mục mã nguồn. Các bản sao dùng chung CSDL và dữ liệu đăng ký, nhưng có cookie phiên riêng.

## Trình diễn

- admin xem các tài khoản, khóa sv03, thử đăng nhập bằng sv03 rồi mở lại. Tài khoản quản trị web không có quyền root.
- giaovu thêm hoặc sửa hồ sơ, mở lớp, xếp và chuyển sinh viên. Thử chuyển SV01 từ HP01 sang HP02 đã đầy, rồi sang HP03 và chuyển lại trước khi chấm.
- gv02 không được thấy HP01. Dùng gv01 nhập 8 và 7 cho SV01 ở HP01, bấm Lưu. Nhập 6 và để trống điểm thi cho SV02, bấm Lưu. Thử gửi, bổ sung 3 rồi Lưu và gửi lại.
- tk có thể trả về để sửa. Sau khi gửi lại, thử xem bằng sv01 trước khi dùng tk công bố. Trưởng khoa xem tỷ lệ đạt 50%. Khi công bố thì không mở lại lớp, dùng lớp mới cho lượt trình diễn tiếp theo.
- sv01 xem HP01 được 7,4. sv02 chỉ thấy 4,2 của mình. HP04 đã được công bố sẵn. Dùng cửa sổ riêng tư hoặc trình duyệt khác để giữ hai phiên.
- Muốn tạo sinh viên đăng nhập được, trước hết thêm hồ sơ SV04 bằng giaovu. Người quản trị máy chạy & C:\xampp\php\php.exe tools\provision.php sv04 SV SV04. Cú pháp tương tự cho GV. Vai trò ADMIN, GIAOVU, TK chỉ cần tên và vai trò. Chức năng cấp quyền máy chủ chỉ có trên dòng lệnh.

## Tổ chức mã nguồn

- public/index.php tiếp nhận yêu cầu, kiểm tra phiên và CSRF. app/Controllers xác thực đầu vào, kiểm tra vai trò, điều hướng.
- app/Models/School.php dùng PDO với tham số. app/Views chứa giao diện. CSS và JavaScript nằm ở public.
- database/01 tới 06 tạo đúng 5 bảng, 5 hàm, 5 khung nhìn, 5 trigger, 10 thủ tục, dữ liệu và 5 role MariaDB. Tệp 06 là mẫu, trình cài thay dấu hỏi bằng mật khẩu mới, không nhập trực tiếp. Tệp 07 dùng kiểm tra trong phpMyAdmin.
- Tên tài khoản MariaDB là q66_ cộng tên đăng nhập web. Trong SQL dùng USER() để xác định kết nối. Các tài khoản chỉ có quyền đọc view và chạy thủ tục đã cấp. Khóa ứng dụng chặn đọc/ghi khi tài khoản mất hiệu lực, không xóa tài khoản khỏi máy chủ.
- Điểm là số thập phân từ 0 đến 10. Tổng kết làm tròn một chữ số sau dấu phẩy, 40% quá trình và 60% thi. Một bản ghi chưa có điểm vẫn là một lần xếp lớp.
- Không chạy mã này trên mạng công cộng. Web dùng đúng danh tính MariaDB của người đang đăng nhập. Thông tin kết nối được mã hóa trong phiên phía máy chủ. Phiên nghỉ quá 30 phút hết hạn. Cấu hình local.php do trình cài tạo riêng và không đưa vào ZIP.

## Kiểm thử và xử lý sự cố

Bộ cài tự kiểm tra cấu trúc, đăng nhập, quyền, điểm, chuyển lớp, hoàn tác, duyệt và trả điểm trên dữ liệu mới. Đợi kiểm thử thành công trước khi thao tác. Có thể chạy lại phần kiểm tra không sửa dữ liệu với & C:\xampp\php\php.exe tools\test.php. Cần mở khóa tài khoản mẫu trước khi chạy. Việc sửa dữ liệu mẫu hoặc đổi mật khẩu có thể làm kết quả khác dự kiến.


Trang lỗi 403 cần truy cập qua localhost trên chính máy cài và bật Apache của XAMPP. Kiểm tra nhật ký apache/logs/error.log khi có lỗi PHP. Trang lỗi 404 thường do sai đường dẫn htdocs hoặc cổng Apache.

### Phiên bản sửa CSRF V2
Giữ local.php và CSDL cũ. Mở lại URL dự án, tải lại trang và đăng nhập lại (cookie phiên đã đổi tên). PHP tự tạo thư mục sessions trong qldiem66-private cạnh htdocs; Apache cần quyền ghi. Không tắt CSRF. Nếu vẫn lỗi, kiểm tra cookie trình duyệt và Apache error.log.
