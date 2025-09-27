-- Zomato SQL Analytics Project
-- OneCompiler-friendly version with sample data + output

/*============================================================
  1) DIMENSIONS & FACTS
============================================================*/
CREATE TABLE IF NOT EXISTS dim_locality (
  locality_id     INT PRIMARY KEY AUTO_INCREMENT,
  city_name       VARCHAR(64) NOT NULL,
  locality_name   VARCHAR(64) NOT NULL,
  CONSTRAINT uc_city_locality UNIQUE(city_name, locality_name)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS dim_customers (
  customer_id     BIGINT PRIMARY KEY,
  full_name       VARCHAR(128),
  gender          ENUM('M','F','O') NULL,
  age             INT NULL,
  city_name       VARCHAR(64) NOT NULL,
  locality_id     INT NULL,
  signup_date     DATE,
  is_gold_member  TINYINT(1) DEFAULT 0,
  gold_start_date DATE NULL,
  FOREIGN KEY (locality_id) REFERENCES dim_locality(locality_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS dim_restaurants (
  restaurant_id   BIGINT PRIMARY KEY,
  restaurant_name VARCHAR(128) NOT NULL,
  cuisine_primary VARCHAR(64),
  city_name       VARCHAR(64) NOT NULL,
  locality_id     INT NULL,
  is_gold_partner TINYINT(1) DEFAULT 0,
  FOREIGN KEY (locality_id) REFERENCES dim_locality(locality_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS dim_menu_items (
  item_id         BIGINT PRIMARY KEY,
  restaurant_id   BIGINT NOT NULL,
  item_name       VARCHAR(128) NOT NULL,
  category        VARCHAR(64),
  base_price      DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (restaurant_id) REFERENCES dim_restaurants(restaurant_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS fact_orders (
  order_id        BIGINT PRIMARY KEY,
  customer_id     BIGINT NOT NULL,
  restaurant_id   BIGINT NOT NULL,
  order_ts        DATETIME NOT NULL,
  locality_id     INT NULL,
  order_value     DECIMAL(12,2) NOT NULL,
  delivery_fee    DECIMAL(10,2) DEFAULT 0,
  discount_amount DECIMAL(10,2) DEFAULT 0,
  total_paid      DECIMAL(12,2) NOT NULL,
  payment_method  ENUM('card','upi','wallet','cod','netbanking') NOT NULL,
  order_status    ENUM('placed','delivered','cancelled','refunded') NOT NULL DEFAULT 'delivered',
  FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id),
  FOREIGN KEY (restaurant_id) REFERENCES dim_restaurants(restaurant_id),
  FOREIGN KEY (locality_id) REFERENCES dim_locality(locality_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS fact_order_items (
  order_id        BIGINT NOT NULL,
  item_id         BIGINT NOT NULL,
  qty             INT NOT NULL,
  price_paid      DECIMAL(10,2) NOT NULL,
  PRIMARY KEY(order_id, item_id),
  FOREIGN KEY (order_id) REFERENCES fact_orders(order_id),
  FOREIGN KEY (item_id) REFERENCES dim_menu_items(item_id)
) ENGINE=InnoDB;

/*============================================================
  2) HELPER VIEWS
============================================================*/
CREATE OR REPLACE VIEW vw_orders_clean AS
SELECT 
  order_id,
  customer_id,
  restaurant_id,
  order_ts,
  locality_id,
  order_value,
  delivery_fee,
  discount_amount,
  total_paid,
  order_status,
  CASE WHEN order_status='delivered' THEN 1 ELSE 0 END AS is_delivered
FROM fact_orders;

CREATE OR REPLACE VIEW vw_customer_spend AS
SELECT 
  c.customer_id,
  c.full_name,
  c.city_name,
  l.locality_name,
  c.is_gold_member,
  COUNT(CASE WHEN o.is_delivered=1 THEN 1 END) AS delivered_orders,
  SUM(CASE WHEN o.is_delivered=1 THEN o.total_paid END) AS total_spend,
  AVG(CASE WHEN o.is_delivered=1 THEN o.total_paid END) AS avg_basket_value,
  SUM(o.discount_amount) AS total_discounts
FROM dim_customers c
LEFT JOIN vw_orders_clean o USING (customer_id)
LEFT JOIN dim_locality l ON c.locality_id = l.locality_id
GROUP BY c.customer_id, c.full_name, c.city_name, l.locality_name, c.is_gold_member;

CREATE OR REPLACE VIEW vw_item_popularity AS
SELECT 
  mi.item_id,
  mi.item_name,
  r.restaurant_name,
  r.city_name,
  l.locality_name,
  COUNT(DISTINCT oi.order_id) AS orders_with_item,
  SUM(oi.qty) AS total_qty,
  SUM(oi.qty * oi.price_paid) AS total_revenue
FROM fact_order_items oi
JOIN dim_menu_items mi USING (item_id)
JOIN dim_restaurants r ON mi.restaurant_id = r.restaurant_id
LEFT JOIN fact_orders o ON oi.order_id = o.order_id
LEFT JOIN dim_locality l ON o.locality_id = l.locality_id
WHERE o.order_status = 'delivered'
GROUP BY mi.item_id, mi.item_name, r.restaurant_name, r.city_name, l.locality_name;

/*============================================================
  3) SAMPLE DATA
============================================================*/
INSERT INTO dim_locality (city_name, locality_name) VALUES 
('Delhi', 'South Delhi'),
('Delhi', 'North Delhi');

INSERT INTO dim_customers (customer_id, full_name, gender, age, city_name, locality_id, signup_date, is_gold_member, gold_start_date)
VALUES 
(1, 'Amit Sharma', 'M', 28, 'Delhi', 1, '2024-01-15', 1, '2024-05-01'),
(2, 'Priya Singh', 'F', 25, 'Delhi', 2, '2024-02-10', 0, NULL);

INSERT INTO dim_restaurants (restaurant_id, restaurant_name, cuisine_primary, city_name, locality_id, is_gold_partner)
VALUES 
(101, 'Spice Hub', 'Indian', 'Delhi', 1, 1),
(102, 'Pizza Town', 'Italian', 'Delhi', 2, 0);

INSERT INTO dim_menu_items (item_id, restaurant_id, item_name, category, base_price) VALUES
(1001, 101, 'Paneer Butter Masala', 'Main Course', 250.00),
(1002, 102, 'Margherita Pizza', 'Pizza', 300.00);

INSERT INTO fact_orders (order_id, customer_id, restaurant_id, order_ts, locality_id, order_value, delivery_fee, discount_amount, total_paid, payment_method, order_status)
VALUES
(5001, 1, 101, '2024-06-10 12:30:00', 1, 250.00, 20.00, 30.00, 240.00, 'upi', 'delivered'),
(5002, 2, 102, '2024-06-11 18:45:00', 2, 300.00, 25.00, 0.00, 325.00, 'card', 'delivered');

INSERT INTO fact_order_items (order_id, item_id, qty, price_paid) VALUES
(5001, 1001, 1, 220.00),
(5002, 1002, 1, 300.00);

/*============================================================
  4) TEST QUERIES (OUTPUT)
============================================================*/
SELECT * FROM dim_customers;
SELECT * FROM fact_orders;
SELECT * FROM vw_customer_spend;
SELECT * FROM vw_item_popularity;
