# QUẢN LÝ SINH VIÊN

Ứng dụng PHP MVC thuần, dùng XAMPP trên Windows. Cần PHP 8.0 trở lên, pdo_mysql, openssl, mbstring và MariaDB 10.4 trở lên. Không cần Composer, Node, kết nối mạng hay mod_rewrite. Dùng cục bộ cho bài tập.

## Chạy bản nguồn

1. Đặt dự án ở bất kỳ thư mục con nào trong htdocs (kể cả nhiều cấp hoặc đổi tên), bật Apache và MySQL ở XAMPP Control Panel. Mở PowerShell trong thư mục dự án.
2. Nếu đang cài từ ZIP, chạy lệnh & C:\xampp\php\php.exe tools\install.php. Nếu đã chạy bộ tạo và thấy thông báo cài thành công thì bỏ qua bước này.
3. Mở http://localhost/qldiem66/ . Nếu Apache chạy cổng 8080 thì mở http://localhost:8080/qldiem66/ . Đường dẫn dự phòng http://localhost/qldiem66/public/index.php .
4. Mật khẩu ngẫu nhiên được in ở terminal và lưu trong thư mục qldiem66-private cạnh htdocs. Chỉ giữ trên máy demo. Không gửi tệp JSON cho nhóm. Mỗi người nên cài mới từ ZIP.

Nếu XAMPP nằm ổ khác, đổi đường dẫn PHP. Cổng MariaDB mặc định 3306. Có thể đặt $env:QL66_DB_PORT='3307' trước khi chạy lần đầu hoặc sửa port trong local.php khi đã tạo cấu hình. Tài khoản cài mặc định là root, mật khẩu trống. Nếu có mật khẩu riêng thì nhập trong PowerShell trước khi cài bằng lệnh sau.

$env:QL66_DB_PASSWORD = [System.Net.NetworkCredential]::new('', (Read-Host 'Mật khẩu MariaDB' -AsSecureString)).Password

Sau khi cài, xóa biến trong terminal bằng Remove-Item Env:QL66_DB_PASSWORD -ErrorAction SilentlyContinue. Tùy chọn QL66_DB_ADMIN để đổi tài khoản cài. Tài khoản đó cần quyền tạo CSDL, user, role, hàm, thủ tục, trigger và cấp quyền. Giữ tài khoản định nghĩa các đối tượng SQL sau khi cài.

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

Nếu MySQL chưa mở hoặc mật khẩu sai, sửa rồi chạy lại & C:\xampp\php\php.exe tools\install.php từ thư mục dự án. Nếu gián đoạn tạo đối tượng, xử lý lỗi ghi ở terminal rồi chạy lại lệnh đó kèm --resume. Bộ cài dừng khi phát hiện CSDL hay tài khoản cùng tên, không tự xóa dữ liệu. Không dùng --resume sau khi đã tự sửa dữ liệu mẫu. Nếu gặp lỗi quyền tạo hàm do binary logging, dùng tài khoản quản trị MariaDB hợp lệ trên máy thực hành, không tự tắt chính sách máy chủ.

Trang lỗi 403 cần truy cập qua localhost trên chính máy cài và bật Apache của XAMPP. Kiểm tra nhật ký apache/logs/error.log khi có lỗi PHP. Trang lỗi 404 thường do sai đường dẫn htdocs hoặc cổng Apache.

### Phiên bản sửa CSRF V2
Giữ local.php và CSDL cũ. Mở lại URL dự án, tải lại trang và đăng nhập lại (cookie phiên đã đổi tên). PHP tự tạo thư mục sessions trong qldiem66-private cạnh htdocs; Apache cần quyền ghi. Không tắt CSRF. Nếu vẫn lỗi, kiểm tra cookie trình duyệt và Apache error.log.
