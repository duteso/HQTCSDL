-- Mẫu do install.php nạp. Mỗi dấu ? được thay bằng mật khẩu ngẫu nhiên đã quote.
-- Không nhập trực tiếp tệp này trong phpMyAdmin.
USE qldiem66_demo;
CREATE USER 'q66_admin'@'localhost' IDENTIFIED BY ?;
GRANT q66_r_admin TO 'q66_admin'@'localhost';
SET DEFAULT ROLE q66_r_admin FOR 'q66_admin'@'localhost';
CREATE USER 'q66_admin'@'127.0.0.1' IDENTIFIED BY ?;
GRANT q66_r_admin TO 'q66_admin'@'127.0.0.1';
SET DEFAULT ROLE q66_r_admin FOR 'q66_admin'@'127.0.0.1';

CREATE USER 'q66_giaovu'@'localhost' IDENTIFIED BY ?;
GRANT q66_r_giaovu TO 'q66_giaovu'@'localhost';
SET DEFAULT ROLE q66_r_giaovu FOR 'q66_giaovu'@'localhost';
CREATE USER 'q66_giaovu'@'127.0.0.1' IDENTIFIED BY ?;
GRANT q66_r_giaovu TO 'q66_giaovu'@'127.0.0.1';
SET DEFAULT ROLE q66_r_giaovu FOR 'q66_giaovu'@'127.0.0.1';

CREATE USER 'q66_tk'@'localhost' IDENTIFIED BY ?;
GRANT q66_r_tk TO 'q66_tk'@'localhost';
SET DEFAULT ROLE q66_r_tk FOR 'q66_tk'@'localhost';
CREATE USER 'q66_tk'@'127.0.0.1' IDENTIFIED BY ?;
GRANT q66_r_tk TO 'q66_tk'@'127.0.0.1';
SET DEFAULT ROLE q66_r_tk FOR 'q66_tk'@'127.0.0.1';

CREATE USER 'q66_gv01'@'localhost' IDENTIFIED BY ?;
GRANT q66_r_gv TO 'q66_gv01'@'localhost';
SET DEFAULT ROLE q66_r_gv FOR 'q66_gv01'@'localhost';
CREATE USER 'q66_gv01'@'127.0.0.1' IDENTIFIED BY ?;
GRANT q66_r_gv TO 'q66_gv01'@'127.0.0.1';
SET DEFAULT ROLE q66_r_gv FOR 'q66_gv01'@'127.0.0.1';

CREATE USER 'q66_gv02'@'localhost' IDENTIFIED BY ?;
GRANT q66_r_gv TO 'q66_gv02'@'localhost';
SET DEFAULT ROLE q66_r_gv FOR 'q66_gv02'@'localhost';
CREATE USER 'q66_gv02'@'127.0.0.1' IDENTIFIED BY ?;
GRANT q66_r_gv TO 'q66_gv02'@'127.0.0.1';
SET DEFAULT ROLE q66_r_gv FOR 'q66_gv02'@'127.0.0.1';

CREATE USER 'q66_sv01'@'localhost' IDENTIFIED BY ?;
GRANT q66_r_sv TO 'q66_sv01'@'localhost';
SET DEFAULT ROLE q66_r_sv FOR 'q66_sv01'@'localhost';
CREATE USER 'q66_sv01'@'127.0.0.1' IDENTIFIED BY ?;
GRANT q66_r_sv TO 'q66_sv01'@'127.0.0.1';
SET DEFAULT ROLE q66_r_sv FOR 'q66_sv01'@'127.0.0.1';

CREATE USER 'q66_sv02'@'localhost' IDENTIFIED BY ?;
GRANT q66_r_sv TO 'q66_sv02'@'localhost';
SET DEFAULT ROLE q66_r_sv FOR 'q66_sv02'@'localhost';
CREATE USER 'q66_sv02'@'127.0.0.1' IDENTIFIED BY ?;
GRANT q66_r_sv TO 'q66_sv02'@'127.0.0.1';
SET DEFAULT ROLE q66_r_sv FOR 'q66_sv02'@'127.0.0.1';

CREATE USER 'q66_sv03'@'localhost' IDENTIFIED BY ?;
GRANT q66_r_sv TO 'q66_sv03'@'localhost';
SET DEFAULT ROLE q66_r_sv FOR 'q66_sv03'@'localhost';
CREATE USER 'q66_sv03'@'127.0.0.1' IDENTIFIED BY ?;
GRANT q66_r_sv TO 'q66_sv03'@'127.0.0.1';
SET DEFAULT ROLE q66_r_sv FOR 'q66_sv03'@'127.0.0.1';
