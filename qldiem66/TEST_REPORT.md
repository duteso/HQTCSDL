# Kết quả kiểm thử

- PASS: php -l trên toàn bộ 29 tệp PHP.
- PASS: node --check public/app.js.
- PASS: HTTP trên PHP development server với ba vị trí a, parent/deep/renamed, space name/điểm: chuyển hướng giữ query, trang đăng ký, cookie path, CSRF giữ qua GET, tải CSS/JS, từ chối CSRF sai và hiển thị thông báo.
- Chưa kiểm thử Apache/.htaccess thực tế, đăng nhập MariaDB, CRUD, phân quyền và giao dịch SQL: môi trường không có MariaDB, pdo_mysql và mbstring. Cần chạy bộ kiểm thử gốc trên XAMPP. PHP development server không áp dụng .htaccess; chỉ dùng cho kiểm thử nội bộ.
- Không có AJAX/fetch trong mã gốc; JS tìm kiếm/phân trang xử lý tại trình duyệt, giữ nguyên.
- Không đổi schema, SQL, giao diện hay quyền nghiệp vụ. Không đóng gói local.php hoặc bản sao install.php.bak. Bản đang sử dụng cần giữ local.php cũ.

## Bản sửa phiên V2
- PASS: PHP lint, JavaScript syntax; HTTP GET liên tiếp giữ CSRF, POST token đúng đi tới kiểm tra dữ liệu, POST token sai bị từ chối, trên đường dẫn lồng nhau có dấu cách.
- Chưa kiểm thử đăng nhập/CRUD thật trên XAMPP; môi trường thiếu mbstring và MariaDB. Chưa xác định được nguyên nhân chính xác trên máy người dùng.
- Đổi tên cookie phiên, lưu phiên riêng ngoài htdocs, đồng bộ thời hạn 1800 giây; cần đăng nhập lại. Apache cần quyền ghi qldiem66-private.
