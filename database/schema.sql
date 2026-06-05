-- ============================================================
--  FOODIE HUB — MySQL Database Schema
-- ============================================================

CREATE DATABASE IF NOT EXISTS foodie_hub CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE foodie_hub;

-- ─────────────────────────────────────────────────────────────
--  USERS
-- ─────────────────────────────────────────────────────────────
CREATE TABLE users (
  id              INT           AUTO_INCREMENT PRIMARY KEY,
  name            VARCHAR(100)  NOT NULL,
  email           VARCHAR(150)  UNIQUE NOT NULL,
  password        VARCHAR(255)  NOT NULL,
  phone           VARCHAR(20),
  address         TEXT,
  profile_image   VARCHAR(500),
  reset_token     VARCHAR(255),
  reset_token_expiry DATETIME,
  is_active       BOOLEAN       DEFAULT TRUE,
  created_at      TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMP     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ─────────────────────────────────────────────────────────────
--  CATEGORIES
-- ─────────────────────────────────────────────────────────────
CREATE TABLE categories (
  id          INT           AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(100)  NOT NULL,
  image       VARCHAR(500),
  description TEXT,
  is_active   BOOLEAN       DEFAULT TRUE,
  created_at  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP
);

-- ─────────────────────────────────────────────────────────────
--  FOOD ITEMS
-- ─────────────────────────────────────────────────────────────
CREATE TABLE food_items (
  id              INT             AUTO_INCREMENT PRIMARY KEY,
  category_id     INT             NOT NULL,
  name            VARCHAR(150)    NOT NULL,
  description     TEXT,
  price           DECIMAL(10,2)   NOT NULL,
  image           VARCHAR(500),
  is_featured     BOOLEAN         DEFAULT FALSE,
  is_available    BOOLEAN         DEFAULT TRUE,
  rating          DECIMAL(3,2)    DEFAULT 0.00,
  total_reviews   INT             DEFAULT 0,
  prep_time_mins  INT             DEFAULT 20,
  created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────────────────────
--  CART  (one cart per user)
-- ─────────────────────────────────────────────────────────────
CREATE TABLE cart (
  id          INT       AUTO_INCREMENT PRIMARY KEY,
  user_id     INT       NOT NULL UNIQUE,
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────────────────────
--  CART ITEMS
-- ─────────────────────────────────────────────────────────────
CREATE TABLE cart_items (
  id                    INT       AUTO_INCREMENT PRIMARY KEY,
  cart_id               INT       NOT NULL,
  food_item_id          INT       NOT NULL,
  quantity              INT       NOT NULL DEFAULT 1,
  special_instructions  TEXT,
  created_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_cart_food (cart_id, food_item_id),
  FOREIGN KEY (cart_id)      REFERENCES cart(id)       ON DELETE CASCADE,
  FOREIGN KEY (food_item_id) REFERENCES food_items(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────────────────────
--  ORDERS
-- ─────────────────────────────────────────────────────────────
CREATE TABLE orders (
  id               INT            AUTO_INCREMENT PRIMARY KEY,
  user_id          INT            NOT NULL,
  total_amount     DECIMAL(10,2)  NOT NULL,
  delivery_fee     DECIMAL(10,2)  DEFAULT 2.99,
  status           ENUM('pending','confirmed','preparing','out_for_delivery','delivered','cancelled') DEFAULT 'pending',
  delivery_address TEXT           NOT NULL,
  payment_method   ENUM('cash','card','wallet') DEFAULT 'cash',
  payment_status   ENUM('pending','paid','failed')         DEFAULT 'pending',
  notes            TEXT,
  created_at       TIMESTAMP      DEFAULT CURRENT_TIMESTAMP,
  updated_at       TIMESTAMP      DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────────────────────
--  ORDER ITEMS
-- ─────────────────────────────────────────────────────────────
CREATE TABLE order_items (
  id                    INT            AUTO_INCREMENT PRIMARY KEY,
  order_id              INT            NOT NULL,
  food_item_id          INT            NOT NULL,
  quantity              INT            NOT NULL,
  unit_price            DECIMAL(10,2)  NOT NULL,
  special_instructions  TEXT,
  FOREIGN KEY (order_id)      REFERENCES orders(id)     ON DELETE CASCADE,
  FOREIGN KEY (food_item_id)  REFERENCES food_items(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────────────────────
--  FAVOURITES
-- ─────────────────────────────────────────────────────────────
CREATE TABLE favourites (
  id            INT       AUTO_INCREMENT PRIMARY KEY,
  user_id       INT       NOT NULL,
  food_item_id  INT       NOT NULL,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_user_food (user_id, food_item_id),
  FOREIGN KEY (user_id)      REFERENCES users(id)      ON DELETE CASCADE,
  FOREIGN KEY (food_item_id) REFERENCES food_items(id) ON DELETE CASCADE
);

-- ============================================================
--  SEED DATA
-- ============================================================

INSERT INTO categories (name, image, description) VALUES
('Pizza',    'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=300', 'Crispy, cheesy pizzas'),
('Burgers',  'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=300', 'Juicy handcrafted burgers'),
('Sushi',    'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=300', 'Fresh and authentic sushi'),
('Pasta',    'https://images.unsplash.com/photo-1555949258-eb67b1ef0ceb?w=300', 'Classic Italian pasta'),
('Desserts', 'https://images.unsplash.com/photo-1551024601-bec78aea704b?w=300', 'Sweet indulgences'),
('Drinks',   'https://images.unsplash.com/photo-1544145945-f90425340c7e?w=300', 'Refreshing beverages');

INSERT INTO food_items (category_id, name, description, price, image, is_featured, rating, total_reviews, prep_time_mins) VALUES
-- Pizza
(1,'Margherita Pizza',       'Classic tomato base, fresh mozzarella, basil',          12.99,'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=500',TRUE,  4.8, 320, 20),
(1,'Pepperoni Feast',        'Double pepperoni, mozzarella, tomato sauce',             14.99,'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=500',FALSE, 4.7, 215, 25),
(1,'BBQ Chicken Pizza',      'Smoky BBQ base, grilled chicken, red onions',            15.99,'https://images.unsplash.com/photo-1590947132387-155cc02f3212?w=500',FALSE, 4.6, 180, 25),
-- Burgers
(2,'Classic Cheeseburger',   'Beef patty, cheddar, lettuce, tomato, pickles',          9.99, 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=500',TRUE,  4.9, 450, 15),
(2,'BBQ Bacon Burger',       'Double patty, crispy bacon, BBQ sauce',                 13.99,'https://images.unsplash.com/photo-1553979459-d2229ba7433b?w=500',FALSE, 4.7, 300, 18),
(2,'Mushroom Swiss Burger',  'Swiss cheese, sautéed mushrooms, garlic aioli',         11.99,'https://images.unsplash.com/photo-1586816001966-79b736744398?w=500',FALSE, 4.5, 175, 18),
-- Sushi
(3,'Salmon Roll (8pc)',      'Fresh salmon, avocado, cucumber, sesame',                16.99,'https://images.unsplash.com/photo-1617196034183-421b4040ed20?w=500',TRUE,  4.8, 290, 15),
(3,'California Roll (8pc)', 'Crab, avocado, cucumber, tobiko',                        12.99,'https://images.unsplash.com/photo-1559410545-0bdcd187e0a6?w=500',FALSE, 4.6, 210, 15),
(3,'Dragon Roll (8pc)',     'Shrimp tempura, avocado top, eel sauce',                  18.99,'https://images.unsplash.com/photo-1562802378-063ec186a863?w=500',FALSE, 4.9, 180, 20),
-- Pasta
(4,'Spaghetti Carbonara',   'Pancetta, egg, pecorino romano, black pepper',            13.99,'https://images.unsplash.com/photo-1612874742237-6526221588e3?w=500',TRUE,  4.7, 340, 20),
(4,'Penne Arrabbiata',      'Spicy tomato sauce, garlic, chili flakes',               11.99,'https://images.unsplash.com/photo-1555949258-eb67b1ef0ceb?w=500',FALSE, 4.4, 160, 18),
(4,'Fettuccine Alfredo',    'Rich cream sauce, parmesan, butter',                     12.99,'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?w=500',FALSE, 4.6, 200, 20),
-- Desserts
(5,'Chocolate Lava Cake',   'Warm chocolate cake with molten center, vanilla ice cream', 7.99,'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=500',TRUE,4.9, 500, 12),
(5,'Tiramisu',              'Classic Italian coffee and mascarpone dessert',            6.99,'https://images.unsplash.com/photo-1571877227200-a0d98ea607e9?w=500',FALSE, 4.7, 280, 5),
(5,'New York Cheesecake',   'Creamy baked cheesecake with berry compote',               6.99,'https://images.unsplash.com/photo-1533134242443-d4fd215305ad?w=500',FALSE, 4.8, 310, 5),
-- Drinks
(6,'Mango Smoothie',        'Fresh mango blended with yogurt and honey',               4.99,'https://images.unsplash.com/photo-1546173159-315724a31696?w=500',FALSE, 4.6, 180, 5),
(6,'Iced Coffee',           'Cold brew coffee with oat milk, lightly sweetened',       3.99,'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=500',FALSE, 4.5, 220, 5),
(6,'Fresh Lemonade',        'Hand-squeezed lemonade with mint and ice',                3.49,'https://images.unsplash.com/photo-1621263764928-df1444c5e859?w=500',FALSE, 4.4, 150, 5);
