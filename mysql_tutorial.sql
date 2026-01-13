-- ============================================
-- MYSQL TUTORIAL: FROM BASICS TO ADVANCED
-- ============================================

-- STEP 1: CREATE DATABASE
-- ============================================
DROP DATABASE IF EXISTS ecommerce_practice;
CREATE DATABASE ecommerce_practice;
USE ecommerce_practice;

-- STEP 2: CREATE TABLES
-- ============================================

-- Users table
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Categories table
CREATE TABLE categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    description TEXT
);

-- Products table
CREATE TABLE products (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    stock INT DEFAULT 0,
    category_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id)
);

-- Orders table
CREATE TABLE orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    status ENUM('pending', 'processing', 'completed', 'cancelled') DEFAULT 'pending',
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Order items table (many-to-many relationship between orders and products)
CREATE TABLE order_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- Reviews table
CREATE TABLE reviews (
    id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT NOT NULL,
    user_id INT NOT NULL,
    rating INT CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(id),
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- STEP 3: INSERT SAMPLE DATA
-- ============================================

-- Insert users
INSERT INTO users (username, email, password) VALUES
('john_doe', 'john@example.com', 'hashed_password_1'),
('jane_smith', 'jane@example.com', 'hashed_password_2'),
('mike_wilson', 'mike@example.com', 'hashed_password_3'),
('sarah_jones', 'sarah@example.com', 'hashed_password_4'),
('tom_brown', 'tom@example.com', 'hashed_password_5');

-- Insert categories
INSERT INTO categories (name, description) VALUES
('Electronics', 'Electronic devices and gadgets'),
('Clothing', 'Men and women clothing'),
('Books', 'Physical and digital books'),
('Home & Kitchen', 'Home appliances and kitchen items');

-- Insert products
INSERT INTO products (name, description, price, stock, category_id) VALUES
('Laptop', 'High performance laptop', 899.99, 15, 1),
('Smartphone', 'Latest model smartphone', 699.99, 25, 1),
('Headphones', 'Noise cancelling headphones', 199.99, 50, 1),
('T-Shirt', 'Cotton t-shirt', 19.99, 100, 2),
('Jeans', 'Blue denim jeans', 49.99, 75, 2),
('Novel Book', 'Bestselling fiction novel', 14.99, 200, 3),
('Cookbook', 'Recipes from around the world', 24.99, 80, 3),
('Blender', 'High-speed blender', 89.99, 30, 4),
('Coffee Maker', 'Automatic coffee maker', 129.99, 20, 4),
('Toaster', '4-slice toaster', 39.99, 45, 4);

-- Insert orders
INSERT INTO orders (user_id, total_amount, status) VALUES
(1, 899.99, 'completed'),
(2, 719.98, 'completed'),
(3, 199.99, 'processing'),
(1, 149.98, 'completed'),
(4, 89.99, 'pending'),
(2, 49.99, 'completed'),
(5, 1599.96, 'completed');

-- Insert order items
INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
(1, 1, 1, 899.99),
(2, 2, 1, 699.99),
(2, 4, 1, 19.99),
(3, 3, 1, 199.99),
(4, 6, 2, 14.99),
(4, 7, 1, 24.99),
(4, 5, 2, 49.99),
(5, 8, 1, 89.99),
(6, 5, 1, 49.99),
(7, 1, 1, 899.99),
(7, 2, 1, 699.99);

-- Insert reviews
INSERT INTO reviews (product_id, user_id, rating, comment) VALUES
(1, 1, 5, 'Excellent laptop, very fast!'),
(1, 2, 4, 'Good value for money'),
(2, 2, 5, 'Love this phone!'),
(3, 3, 4, 'Great sound quality'),
(4, 1, 3, 'Good but size is a bit small'),
(5, 2, 5, 'Perfect fit!'),
(8, 4, 5, 'Makes smoothies perfectly');

-- ============================================
-- PRACTICE QUERIES - LEVEL 1: BASIC QUERIES
-- ============================================

-- Query 1: SELECT all products
SELECT * FROM products;

-- Query 2: SELECT specific columns
SELECT name, price FROM products;

-- Query 3: WHERE clause - products under $50
SELECT name, price FROM products WHERE price < 50;

-- Query 4: ORDER BY - products by price (descending)
SELECT name, price FROM products ORDER BY price DESC;

-- Query 5: LIMIT - get top 5 most expensive products
SELECT name, price FROM products ORDER BY price DESC LIMIT 5;

-- Query 6: COUNT - how many products do we have?
SELECT COUNT(*) as total_products FROM products;

-- Query 7: SUM - total value of all products in stock
SELECT SUM(price * stock) as total_inventory_value FROM products;

-- Query 8: AVG - average product price
SELECT AVG(price) as average_price FROM products;

-- Query 9: MIN and MAX
SELECT MIN(price) as cheapest, MAX(price) as most_expensive FROM products;

-- Query 10: LIKE - search products with 'er' in name
SELECT name, price FROM products WHERE name LIKE '%er%';

-- ============================================
-- PRACTICE QUERIES - LEVEL 2: JOINS
-- ============================================

-- Query 11: INNER JOIN - products with their category names
SELECT products.name, products.price, categories.name as category_name
FROM products
INNER JOIN categories ON products.category_id = categories.id;

-- Query 12: LEFT JOIN - all categories and their product count
SELECT categories.name, COUNT(products.id) as product_count
FROM categories
LEFT JOIN products ON categories.id = products.category_id
GROUP BY categories.id;

-- Query 13: Multiple JOINs - orders with user and product details
SELECT 
    orders.id as order_id,
    users.username,
    products.name as product_name,
    order_items.quantity,
    order_items.price
FROM orders
INNER JOIN users ON orders.user_id = users.id
INNER JOIN order_items ON orders.id = order_items.order_id
INNER JOIN products ON order_items.product_id = products.id;

-- Query 14: Get products with their average rating
SELECT 
    products.name,
    products.price,
    AVG(reviews.rating) as avg_rating,
    COUNT(reviews.id) as review_count
FROM products
LEFT JOIN reviews ON products.id = reviews.product_id
GROUP BY products.id;

-- ============================================
-- PRACTICE QUERIES - LEVEL 3: GROUP BY & HAVING
-- ============================================

-- Query 15: Products per category
SELECT 
    categories.name as category,
    COUNT(products.id) as product_count
FROM categories
LEFT JOIN products ON categories.id = products.category_id
GROUP BY categories.id;

-- Query 16: Total orders per user
SELECT 
    users.username,
    COUNT(orders.id) as order_count,
    SUM(orders.total_amount) as total_spent
FROM users
LEFT JOIN orders ON users.id = orders.user_id
GROUP BY users.id;

-- Query 17: HAVING clause - users who spent more than $500
SELECT 
    users.username,
    SUM(orders.total_amount) as total_spent
FROM users
INNER JOIN orders ON users.id = orders.user_id
GROUP BY users.id
HAVING total_spent > 500;

-- Query 18: Categories with more than 2 products
SELECT 
    categories.name,
    COUNT(products.id) as product_count
FROM categories
INNER JOIN products ON categories.id = products.category_id
GROUP BY categories.id
HAVING product_count > 2;

-- ============================================
-- PRACTICE QUERIES - LEVEL 4: SUBQUERIES
-- ============================================

-- Query 19: Products more expensive than average
SELECT name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products);

-- Query 20: Users who have placed orders
SELECT username, email
FROM users
WHERE id IN (SELECT DISTINCT user_id FROM orders);

-- Query 21: Products that have never been ordered
SELECT name, price
FROM products
WHERE id NOT IN (SELECT DISTINCT product_id FROM order_items);

-- Query 22: Category with most products
SELECT name, 
    (SELECT COUNT(*) FROM products WHERE products.category_id = categories.id) as product_count
FROM categories
ORDER BY product_count DESC
LIMIT 1;

-- ============================================
-- PRACTICE QUERIES - LEVEL 5: ADVANCED
-- ============================================

-- Query 23: EXISTS - Users who have reviewed products
SELECT username
FROM users u
WHERE EXISTS (
    SELECT 1 FROM reviews r WHERE r.user_id = u.id
);

-- Query 24: CASE statement - categorize products by price
SELECT 
    name,
    price,
    CASE
        WHEN price < 50 THEN 'Budget'
        WHEN price BETWEEN 50 AND 200 THEN 'Mid-range'
        ELSE 'Premium'
    END as price_category
FROM products;

-- Query 25: Self JOIN - find products in same category and similar price
SELECT 
    p1.name as product1,
    p2.name as product2,
    p1.price as price1,
    p2.price as price2
FROM products p1
INNER JOIN products p2 
    ON p1.category_id = p2.category_id 
    AND p1.id < p2.id
    AND ABS(p1.price - p2.price) < 100;

-- Query 26: Most popular product (most ordered)
SELECT 
    products.name,
    SUM(order_items.quantity) as total_sold
FROM products
INNER JOIN order_items ON products.id = order_items.product_id
GROUP BY products.id
ORDER BY total_sold DESC
LIMIT 1;

-- Query 27: Revenue per category
SELECT 
    categories.name,
    SUM(order_items.quantity * order_items.price) as total_revenue
FROM categories
INNER JOIN products ON categories.id = products.category_id
INNER JOIN order_items ON products.id = order_items.product_id
INNER JOIN orders ON order_items.order_id = orders.id
WHERE orders.status = 'completed'
GROUP BY categories.id
ORDER BY total_revenue DESC;

-- Query 28: Products with rating above 4 and sold more than once
SELECT 
    products.name,
    AVG(reviews.rating) as avg_rating,
    COUNT(DISTINCT order_items.order_id) as times_ordered
FROM products
INNER JOIN reviews ON products.id = reviews.product_id
INNER JOIN order_items ON products.id = order_items.product_id
GROUP BY products.id
HAVING avg_rating > 4 AND times_ordered > 1;

-- Query 29: User spending ranking
SELECT 
    username,
    total_spent,
    RANK() OVER (ORDER BY total_spent DESC) as spending_rank
FROM (
    SELECT 
        users.username,
        COALESCE(SUM(orders.total_amount), 0) as total_spent
    FROM users
    LEFT JOIN orders ON users.id = orders.user_id
    GROUP BY users.id
) as user_spending;

-- Query 30: Monthly order statistics
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') as month,
    COUNT(*) as order_count,
    SUM(total_amount) as monthly_revenue,
    AVG(total_amount) as avg_order_value
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month DESC;

-- ============================================
-- PRACTICE EXERCISES FOR YOU TO TRY
-- ============================================

/*
NOW TRY THESE YOURSELF:

1. Find all products that are out of stock (stock = 0)
2. Get the total number of reviews for each product
3. Find users who have never placed an order
4. Calculate the total revenue from all completed orders
5. Find the most reviewed product
6. Get all orders with status 'pending' along with user details
7. Find products that cost more than the average price in their category
8. List all users and the date of their last order
9. Find categories where the average product price is above $100
10. Get the top 3 customers by total spending

CHALLENGE QUERIES:
11. Find products that were ordered together (in the same order) with a specific product
12. Calculate the percentage of total revenue each category contributes
13. Find users who bought from at least 3 different categories
14. Get products with decreasing popularity (ordered less in recent orders)
*/
