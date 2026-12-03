-- =====================================================================
-- ĐỒ ÁN: WEBSITE BÁN CÂY CẢNH VÀ DỤNG CỤ LÀM VƯỜN (Plant & Garden Shop)
-- File: sql/plant_shop.sql
-- Hệ quản trị: MySQL / MariaDB (XAMPP) - phpMyAdmin
-- Cách dùng: phpMyAdmin -> tab Import -> chọn file này -> Go
--
-- TÀI KHOẢN MẪU:
--   admin      / admin123   (quản trị viên)
--   khach01..04 / 123456    (khách hàng)
-- Mật khẩu đã được băm bằng bcrypt ($2y$), tương thích password_verify() của PHP.
-- =====================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ---------------------------------------------------------------------
-- 1. TẠO DATABASE
-- ---------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS `plant_shop`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `plant_shop`;

-- Xóa bảng cũ (theo thứ tự con -> cha) để có thể import lại nhiều lần
DROP TABLE IF EXISTS `order_details`;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `products`;
DROP TABLE IF EXISTS `categories`;
DROP TABLE IF EXISTS `users`;

-- ---------------------------------------------------------------------
-- 2. BẢNG users: tài khoản admin và khách hàng
-- ---------------------------------------------------------------------
CREATE TABLE `users` (
  `id`         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `username`   VARCHAR(30)  NOT NULL,
  `password`   VARCHAR(255) NOT NULL COMMENT 'Mật khẩu đã băm bằng password_hash()',
  `full_name`  VARCHAR(100) NOT NULL,
  `phone`      VARCHAR(15)  DEFAULT NULL,
  `address`    VARCHAR(255) DEFAULT NULL,
  `role`       ENUM('admin','customer') NOT NULL DEFAULT 'customer',
  `created_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 3. BẢNG categories: danh mục sản phẩm
-- ---------------------------------------------------------------------
CREATE TABLE `categories` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name`        VARCHAR(100) NOT NULL,
  `description` TEXT DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_categories_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 4. BẢNG products: cây cảnh, dụng cụ, phân bón, chậu
-- ---------------------------------------------------------------------
CREATE TABLE `products` (
  `id`          INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  `category_id` INT UNSIGNED  NOT NULL,
  `name`        VARCHAR(150)  NOT NULL,
  `price`       DECIMAL(12,0) NOT NULL DEFAULT 0 COMMENT 'Đơn giá (VNĐ)',
  `stock`       INT UNSIGNED  NOT NULL DEFAULT 0 COMMENT 'Số lượng tồn kho',
  `image`       VARCHAR(255)  DEFAULT NULL COMMENT 'Đường dẫn tương đối, vd: assets/uploads/products/kim-tien.jpg',
  `description` TEXT          DEFAULT NULL,
  `is_featured` TINYINT(1)    NOT NULL DEFAULT 0 COMMENT '1 = sản phẩm nổi bật (hiện ở trang chủ)',
  `created_at`  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_products_category` (`category_id`),
  KEY `idx_products_name` (`name`),
  KEY `idx_products_created` (`created_at`),
  CONSTRAINT `fk_products_category`
    FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 5. BẢNG orders: thông tin chung của đơn hàng
-- ---------------------------------------------------------------------
CREATE TABLE `orders` (
  `id`               INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  `user_id`          INT UNSIGNED  DEFAULT NULL COMMENT 'NULL nếu cho phép đặt hàng không cần đăng nhập',
  `customer_name`    VARCHAR(100)  NOT NULL,
  `customer_phone`   VARCHAR(15)   NOT NULL,
  `shipping_address` VARCHAR(255)  NOT NULL,
  `note`             VARCHAR(255)  DEFAULT NULL COMMENT 'Ghi chú của khách',
  `total_amount`     DECIMAL(12,0) NOT NULL DEFAULT 0,
  `payment_method`   VARCHAR(20)   NOT NULL DEFAULT 'COD',
  `status`           ENUM('pending','shipping','completed','cancelled') NOT NULL DEFAULT 'pending'
                     COMMENT 'pending=Chờ xác nhận, shipping=Đang giao, completed=Hoàn thành, cancelled=Đã hủy',
  `created_at`       DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_orders_user` (`user_id`),
  KEY `idx_orders_status` (`status`),
  KEY `idx_orders_created` (`created_at`),
  CONSTRAINT `fk_orders_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 6. BẢNG order_details: từng sản phẩm trong đơn hàng
-- ---------------------------------------------------------------------
CREATE TABLE `order_details` (
  `id`         INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  `order_id`   INT UNSIGNED  NOT NULL,
  `product_id` INT UNSIGNED  NOT NULL,
  `quantity`   INT UNSIGNED  NOT NULL DEFAULT 1,
  `price`      DECIMAL(12,0) NOT NULL COMMENT 'Giá tại thời điểm mua',
  PRIMARY KEY (`id`),
  KEY `idx_details_order` (`order_id`),
  KEY `idx_details_product` (`product_id`),
  CONSTRAINT `fk_details_order`
    FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_details_product`
    FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;

-- =====================================================================
-- DỮ LIỆU MẪU
-- =====================================================================

-- ---------------------------------------------------------------------
-- users: 1 admin + 4 khách hàng
-- admin / admin123 ; khach01..04 / 123456
-- ---------------------------------------------------------------------
INSERT INTO `users` (`id`, `username`, `password`, `full_name`, `phone`, `address`, `role`, `created_at`) VALUES
(1, 'admin',   '$2y$10$iLFxGMx0u2NLNlCsD0tw3uVLlLEOljGhyctGp/GDJnI3wjVHHPdE2', 'Quản trị viên',   '0900000001', '1 Võ Văn Ngân, Thủ Đức, TP.HCM',          'admin',    '2026-11-20 08:00:00'),
(2, 'khach01', '$2y$10$uMR4GytdNzXSTd5RgFGet.U9fUSqCPN0Jk.asEbFeNlihmVrFO91K', 'Nguyễn Văn An',   '0912345678', '25 Lê Lợi, Quận 1, TP.HCM',               'customer', '2026-11-22 09:15:00'),
(3, 'khach02', '$2y$10$uMR4GytdNzXSTd5RgFGet.U9fUSqCPN0Jk.asEbFeNlihmVrFO91K', 'Trần Thị Bình',   '0923456789', '102 Nguyễn Trãi, Quận 5, TP.HCM',         'customer', '2026-11-23 14:30:00'),
(4, 'khach03', '$2y$10$uMR4GytdNzXSTd5RgFGet.U9fUSqCPN0Jk.asEbFeNlihmVrFO91K', 'Lê Hoàng Cường',  '0934567890', '58 Phan Văn Trị, Gò Vấp, TP.HCM',         'customer', '2026-11-25 10:45:00'),
(5, 'khach04', '$2y$10$uMR4GytdNzXSTd5RgFGet.U9fUSqCPN0Jk.asEbFeNlihmVrFO91K', 'Phạm Thu Dung',   '0945678901', '77 Hoàng Diệu, Quận 4, TP.HCM',           'customer', '2026-11-27 16:20:00');

-- ---------------------------------------------------------------------
-- categories: 5 danh mục
-- ---------------------------------------------------------------------
INSERT INTO `categories` (`id`, `name`, `description`) VALUES
(1, 'Cây trong nhà',      'Các loại cây cảnh ưa bóng râm, phù hợp trồng trong phòng khách, văn phòng, góp phần thanh lọc không khí.'),
(2, 'Sen đá',             'Sen đá, xương rồng và các loại cây mọng nước nhỏ gọn, dễ chăm sóc, thích hợp để bàn và làm quà tặng.'),
(3, 'Chậu cảnh',          'Chậu sứ, chậu gốm, chậu xi măng, chậu nhựa với nhiều kiểu dáng cho mọi không gian.'),
(4, 'Dụng cụ làm vườn',   'Kéo, xẻng, bình tưới và các dụng cụ hỗ trợ chăm sóc cây tại nhà.'),
(5, 'Phân bón',           'Phân bón hữu cơ, phân vô cơ và đất trồng chuyên dụng giúp cây phát triển khỏe mạnh.');

-- ---------------------------------------------------------------------
-- products: 20 sản phẩm (tồn kho là số sau khi trừ các đơn mẫu bên dưới)
-- ---------------------------------------------------------------------
INSERT INTO `products` (`id`, `category_id`, `name`, `price`, `stock`, `image`, `description`, `is_featured`, `created_at`) VALUES
-- Cây trong nhà
(1, 1, 'Cây Kim Tiền', 185000, 28, 'assets/uploads/products/kim-tien.jpg',
 'Cây Kim Tiền mang ý nghĩa phong thủy về tài lộc.\nÁnh sáng: thích ánh sáng gián tiếp, chịu được bóng râm.\nTưới nước: 1 lần/tuần, để đất khô giữa hai lần tưới.\nChiều cao khoảng 40 - 50 cm (cả chậu).', 1, '2026-11-24 09:00:00'),
(2, 1, 'Cây Lưỡi Hổ', 120000, 39, 'assets/uploads/products/luoi-ho.jpg',
 'Cây Lưỡi Hổ có khả năng lọc không khí tốt, rất dễ chăm sóc.\nÁnh sáng: chịu được cả nắng nhẹ và bóng râm.\nTưới nước: 10 - 14 ngày/lần.\nChiều cao khoảng 35 - 45 cm.', 1, '2026-11-24 09:10:00'),
(3, 1, 'Cây Trầu Bà Đế Vương', 250000, 20, 'assets/uploads/products/trau-ba-de-vuong.jpg',
 'Cây Trầu Bà Đế Vương có lá to bản màu đỏ tía sang trọng.\nÁnh sáng: ánh sáng khuếch tán, tránh nắng gắt.\nTưới nước: giữ ẩm vừa phải, 2 lần/tuần.\nChiều cao khoảng 50 - 60 cm.', 0, '2026-11-25 10:00:00'),
(4, 1, 'Cây Monstera Lá Xẻ', 320000, 14, 'assets/uploads/products/monstera.jpg',
 'Cây Monstera với lá xẻ độc đáo, là biểu tượng của phong cách nội thất hiện đại.\nÁnh sáng: ánh sáng sáng gián tiếp.\nTưới nước: 1 lần/tuần.\nChiều cao khoảng 60 - 70 cm.', 1, '2026-11-26 08:30:00'),

-- Sen đá
(5, 2, 'Sen Đá Kim Cương', 35000, 57, 'assets/uploads/products/sen-da-kim-cuong.jpg',
 'Sen đá Kim Cương có hình dáng như bông hoa, lá dày màu xanh phấn.\nÁnh sáng: cần nhiều nắng, ít nhất 4 giờ/ngày.\nTưới nước: 5 - 7 ngày/lần, tránh đọng nước.\nĐường kính khoảng 4 - 5 cm (chậu nhựa nhỏ).', 1, '2026-11-26 09:00:00'),
(6, 2, 'Sen Đá Nâu', 30000, 48, 'assets/uploads/products/sen-da-nau.jpg',
 'Sen đá Nâu có màu nâu đỏ nổi bật, dễ trồng và dễ nhân giống.\nÁnh sáng: nắng sáng và nắng chiều nhẹ.\nTưới nước: 5 - 7 ngày/lần.\nĐường kính khoảng 4 cm.', 0, '2026-11-26 09:10:00'),
(7, 2, 'Xương Rồng Mini', 25000, 80, 'assets/uploads/products/xuong-rong-mini.jpg',
 'Xương rồng mini nhỏ gọn, phù hợp trang trí bàn làm việc.\nÁnh sáng: thích nắng trực tiếp.\nTưới nước: 10 ngày/lần, chịu hạn tốt.\nChiều cao khoảng 8 - 10 cm.', 0, '2026-11-27 10:00:00'),
(8, 2, 'Sen Đá Thạch Ngọc', 40000, 45, 'assets/uploads/products/sen-da-thach-ngoc.jpg',
 'Sen đá Thạch Ngọc có lá mọng nước, màu xanh ngọc đẹp mắt.\nÁnh sáng: nắng nhẹ đến nắng vừa.\nTưới nước: 7 ngày/lần.\nĐường kính khoảng 5 cm.', 0, '2026-11-27 10:20:00'),

-- Chậu cảnh
(9, 3, 'Chậu Sứ Trắng Tròn', 90000, 34, 'assets/uploads/products/chau-su-trang.jpg',
 'Chậu sứ trắng tròn, men bóng, có lỗ thoát nước và đĩa lót.\nKích thước: đường kính 18 cm, cao 16 cm.\nPhù hợp cây trong nhà cỡ nhỏ và vừa.', 0, '2026-11-28 08:00:00'),
(10, 3, 'Chậu Xi Măng Vuông', 75000, 38, 'assets/uploads/products/chau-xi-mang.jpg',
 'Chậu xi măng vuông phong cách tối giản, bền và chắc chắn.\nKích thước: 15 x 15 x 15 cm.\nCó lỗ thoát nước ở đáy.', 0, '2026-11-28 08:30:00'),
(11, 3, 'Chậu Nhựa Treo', 45000, 60, 'assets/uploads/products/chau-nhua-treo.jpg',
 'Chậu nhựa treo nhẹ, kèm dây treo chắc chắn, phù hợp ban công và cửa sổ.\nKích thước: đường kính 15 cm.', 0, '2026-11-29 09:00:00'),
(12, 3, 'Chậu Gốm Men Xanh', 150000, 0, 'assets/uploads/products/chau-gom-men-xanh.jpg',
 'Chậu gốm men xanh thủ công, mỗi chiếc có màu men hơi khác nhau.\nKích thước: đường kính 20 cm, cao 18 cm.\n(Sản phẩm hiện đang tạm hết hàng.)', 0, '2026-11-29 09:30:00'),

-- Dụng cụ làm vườn
(13, 4, 'Kéo Cắt Tỉa Cành', 95000, 25, 'assets/uploads/products/keo-cat-tia.jpg',
 'Kéo cắt tỉa cành lưỡi thép không gỉ, tay cầm bọc cao su chống trượt.\nChiều dài: 20 cm.\nCắt được cành có đường kính tới 15 mm.', 1, '2026-11-30 08:00:00'),
(14, 4, 'Bình Tưới Cây 2 Lít', 65000, 29, 'assets/uploads/products/binh-tuoi-cay.jpg',
 'Bình tưới cây dung tích 2 lít, vòi dài giúp tưới chính xác vào gốc.\nChất liệu: nhựa PP cao cấp.', 0, '2026-11-30 08:20:00'),
(15, 4, 'Bộ Xẻng Mini 3 Món', 80000, 40, 'assets/uploads/products/bo-xeng-mini.jpg',
 'Bộ 3 dụng cụ gồm xẻng, cuốc nhỏ và cào, dùng để xới đất và thay chậu.\nChất liệu: thép carbon, cán gỗ.', 0, '2026-12-01 09:00:00'),
(16, 4, 'Bình Xịt Phun Sương 500ml', 55000, 49, 'assets/uploads/products/binh-xit-phun-suong.jpg',
 'Bình xịt phun sương dung tích 500 ml, tia nước mịn, phù hợp tưới sen đá và cây cần độ ẩm.\nChất liệu: nhựa PET.', 0, '2026-12-01 09:30:00'),
(17, 4, 'Găng Tay Làm Vườn', 35000, 70, 'assets/uploads/products/gang-tay-lam-vuon.jpg',
 'Găng tay làm vườn chống gai, thoáng khí, phủ cao su ở lòng bàn tay.\nKích thước: freesize.', 0, '2026-12-02 08:00:00'),

-- Phân bón
(18, 5, 'Phân Hữu Cơ Trùn Quế 1kg', 45000, 97, 'assets/uploads/products/phan-trun-que.jpg',
 'Phân trùn quế nguyên chất, giàu dinh dưỡng, giúp cải tạo đất tơi xốp.\nCách dùng: trộn đều với đất trồng hoặc rải quanh gốc, 2 tuần/lần.\nKhối lượng: 1 kg.', 1, '2026-12-02 09:00:00'),
(19, 5, 'Phân NPK Dạng Hạt 500g', 38000, 90, 'assets/uploads/products/phan-npk.jpg',
 'Phân NPK dạng hạt tan chậm, cung cấp đủ đạm, lân, kali cho cây.\nCách dùng: 3 - 5 g/chậu nhỏ, 1 tháng/lần.\nKhối lượng: 500 g.', 0, '2026-12-02 09:30:00'),
(20, 5, 'Đất Trồng Sen Đá 5dm3', 60000, 54, 'assets/uploads/products/dat-trong-sen-da.jpg',
 'Đất trồng chuyên dụng cho sen đá và xương rồng, thoát nước nhanh, tơi xốp.\nThành phần: đất sạch, đá trân châu, xơ dừa xử lý.\nThể tích: 5 dm3.', 0, '2026-12-03 08:00:00');

-- ---------------------------------------------------------------------
-- orders: 6 đơn mẫu ở đủ 4 trạng thái
-- ---------------------------------------------------------------------
INSERT INTO `orders` (`id`, `user_id`, `customer_name`, `customer_phone`, `shipping_address`, `note`, `total_amount`, `payment_method`, `status`, `created_at`) VALUES
(1, 2, 'Nguyễn Văn An',  '0912345678', '25 Lê Lợi, Quận 1, TP.HCM',       'Giao giờ hành chính', 460000, 'COD', 'completed', '2026-11-28 10:00:00'),
(2, 2, 'Nguyễn Văn An',  '0912345678', '25 Lê Lợi, Quận 1, TP.HCM',       NULL,                  165000, 'COD', 'pending',   '2026-12-02 15:30:00'),
(3, 3, 'Trần Thị Bình',  '0923456789', '102 Nguyễn Trãi, Quận 5, TP.HCM', 'Gọi trước khi giao',  470000, 'COD', 'shipping',  '2026-12-01 11:20:00'),
(4, 4, 'Lê Hoàng Cường', '0934567890', '58 Phan Văn Trị, Gò Vấp, TP.HCM', NULL,                  165000, 'COD', 'cancelled', '2026-11-29 09:45:00'),
(5, 3, 'Trần Thị Bình',  '0923456789', '102 Nguyễn Trãi, Quận 5, TP.HCM', NULL,                  195000, 'COD', 'completed', '2026-11-30 14:10:00'),
(6, 5, 'Phạm Thu Dung',  '0945678901', '77 Hoàng Diệu, Quận 4, TP.HCM',   'Để hàng ở bảo vệ',    240000, 'COD', 'pending',   '2026-12-03 08:50:00');

-- ---------------------------------------------------------------------
-- order_details: chi tiết các đơn (price = giá tại thời điểm mua)
-- ---------------------------------------------------------------------
INSERT INTO `order_details` (`order_id`, `product_id`, `quantity`, `price`) VALUES
-- Đơn 1: 2 x 185.000 + 1 x 90.000 = 460.000
(1, 1,  2, 185000),
(1, 9,  1,  90000),
-- Đơn 2: 3 x 35.000 + 2 x 30.000 = 165.000
(2, 5,  3,  35000),
(2, 6,  2,  30000),
-- Đơn 3: 1 x 320.000 + 2 x 75.000 = 470.000
(3, 4,  1, 320000),
(3, 10, 2,  75000),
-- Đơn 4 (đã hủy): 1 x 95.000 + 2 x 35.000 = 165.000
(4, 13, 1,  95000),
(4, 17, 2,  35000),
-- Đơn 5: 3 x 45.000 + 1 x 60.000 = 195.000
(5, 18, 3,  45000),
(5, 20, 1,  60000),
-- Đơn 6: 120.000 + 65.000 + 55.000 = 240.000
(6, 2,  1, 120000),
(6, 14, 1,  65000),
(6, 16, 1,  55000);

-- =====================================================================
-- CÂU LỆNH KIỂM TRA SAU KHI IMPORT (chạy trong tab SQL của phpMyAdmin)
-- =====================================================================
-- 1. Đếm số dòng từng bảng (kỳ vọng: 5, 5, 20, 6, 13)
-- SELECT 'users' AS bang, COUNT(*) AS so_dong FROM users
-- UNION ALL SELECT 'categories', COUNT(*) FROM categories
-- UNION ALL SELECT 'products', COUNT(*) FROM products
-- UNION ALL SELECT 'orders', COUNT(*) FROM orders
-- UNION ALL SELECT 'order_details', COUNT(*) FROM order_details;
--
-- 2. Kiểm tra total_amount khớp với tổng chi tiết (kỳ vọng: 0 dòng)
-- SELECT o.id, o.total_amount, SUM(d.quantity * d.price) AS tong_chi_tiet
-- FROM orders o JOIN order_details d ON d.order_id = o.id
-- GROUP BY o.id, o.total_amount
-- HAVING o.total_amount <> tong_chi_tiet;
-- =====================================================================
