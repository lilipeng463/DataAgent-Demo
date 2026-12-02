-- 作品集的合成业务数据，独立于 DataAgent 管理库。
CREATE DATABASE portfolio_orders CHARACTER SET utf8mb4;
USE portfolio_orders;

CREATE TABLE customers (
  id INT PRIMARY KEY,
  region VARCHAR(20) NOT NULL
);

CREATE TABLE orders (
  id INT PRIMARY KEY,
  customer_id INT NOT NULL,
  ordered_at DATE NOT NULL,
  status ENUM('paid', 'refunded', 'cancelled') NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(id),
  INDEX idx_orders_status_date (status, ordered_at)
);

CREATE TABLE order_items (
  order_id INT NOT NULL,
  line_number INT NOT NULL,
  category VARCHAR(20) NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(10, 2) NOT NULL,
  PRIMARY KEY (order_id, line_number),
  FOREIGN KEY (order_id) REFERENCES orders(id)
);

INSERT INTO customers VALUES (1, '华北'), (2, '华东'), (3, '华南');
INSERT INTO orders VALUES
  (101, 1, '2026-10-04', 'paid'), (102, 1, '2026-10-15', 'paid'),
  (103, 2, '2026-10-18', 'paid'), (104, 3, '2026-10-21', 'paid'),
  (105, 1, '2026-10-24', 'refunded'), (106, 2, '2026-10-28', 'cancelled'),
  (107, 3, '2026-11-01', 'paid'), (108, 2, '2026-10-31', 'paid');
INSERT INTO order_items VALUES
  (101, 1, '办公', 2, 60), (101, 2, '家居', 1, 80),
  (102, 1, '办公', 1, 150), (103, 1, '办公', 3, 100),
  (104, 1, '家居', 2, 90), (105, 1, '办公', 10, 99),
  (106, 1, '家居', 10, 88), (107, 1, '家居', 5, 92),
  (108, 1, '家居', 1, 75);

-- 固定口令仅供绑定到回环地址的本地验收环境使用。
CREATE USER 'portfolio_reader'@'%' IDENTIFIED BY 'PortfolioReadOnly2026!';
GRANT SELECT ON portfolio_orders.* TO 'portfolio_reader'@'%';
