-- ============================================================
-- MADURAI RESTAURANT DISH REVIEW SYSTEM
-- Schema + Seed Data (Phase 1: Madurai city)
-- Engine: MySQL 8+ (InnoDB). For PostgreSQL: swap AUTO_INCREMENT -> SERIAL,
-- ENUM -> CHECK constraints or native enum types, and remove ENGINE= lines.
-- ============================================================

DROP DATABASE IF EXISTS dish_review_madurai;
CREATE DATABASE dish_review_madurai CHARACTER SET utf8mb4;
USE dish_review_madurai;

-- ------------------------------------------------------------
-- 1. CATEGORIES  (cuisine / dish categories, shared by restaurants & dishes)
-- ------------------------------------------------------------
CREATE TABLE categories (
    category_id     INT AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(100) NOT NULL UNIQUE,
    description     VARCHAR(255)
) ENGINE=InnoDB;

INSERT INTO categories (name, description) VALUES
('South Indian Breakfast', 'Idli, dosa, pongal and traditional tiffin items'),
('Chettinad Non-Veg', 'Spicy Madurai/Chettinad style meat, mutton, chicken, seafood mess food'),
('Street Food', 'Roadside and stall-style quick eats'),
('Desserts & Beverages', 'Jigarthanda, sweets, filter coffee and cold drinks'),
('North Indian', 'Paneer, roti, thali and Punjabi-style dishes'),
('Multicuisine', 'Mixed menu spanning Indian, Chinese, Continental'),
('Saurashtrian', 'Traditional dishes of Madurai''s Saurashtrian community'),
('Chinese', 'Indo-Chinese dishes'),
('BBQ / Grill', 'Barbecue and live-grill style dining');

-- ------------------------------------------------------------
-- 2. RESTAURANTS
-- ------------------------------------------------------------
CREATE TABLE restaurants (
    restaurant_id   INT AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(150) NOT NULL,
    area            VARCHAR(100),
    city            VARCHAR(50) DEFAULT 'Madurai',
    address         VARCHAR(255),
    phone           VARCHAR(20),
    category_id     INT,
    price_range     ENUM('budget','mid-range','premium') DEFAULT 'mid-range',
    is_veg_only     BOOLEAN DEFAULT FALSE,
    opening_hours   VARCHAR(100),
    avg_rating      DECIMAL(2,1) DEFAULT 0.0,
    total_reviews   INT DEFAULT 0,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 3. DISHES
-- ------------------------------------------------------------
CREATE TABLE dishes (
    dish_id         INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_id   INT NOT NULL,
    name            VARCHAR(150) NOT NULL,
    category_id     INT,
    description     VARCHAR(255),
    price           DECIMAL(8,2),
    is_veg          BOOLEAN DEFAULT TRUE,
    avg_rating      DECIMAL(2,1) DEFAULT 0.0,
    total_reviews   INT DEFAULT 0,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 4. USERS  (reviewers)
-- ------------------------------------------------------------
CREATE TABLE users (
    user_id         INT AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    email           VARCHAR(150) UNIQUE,
    joined_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 5. REVIEWS  (a review can be about a restaurant, or a specific dish)
-- ------------------------------------------------------------
CREATE TABLE reviews (
    review_id       INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT NOT NULL,
    restaurant_id   INT NOT NULL,
    dish_id         INT DEFAULT NULL,
    rating          TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment         TEXT,
    review_date     DATE NOT NULL,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id) ON DELETE CASCADE,
    FOREIGN KEY (dish_id) REFERENCES dishes(dish_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 6. RATINGS  (aggregated rating snapshot per restaurant or dish;
--    kept separate from raw reviews so the app can read summaries fast)
-- ------------------------------------------------------------
CREATE TABLE ratings (
    rating_id       INT AUTO_INCREMENT PRIMARY KEY,
    entity_type     ENUM('restaurant','dish') NOT NULL,
    entity_id       INT NOT NULL,
    rating_1        INT DEFAULT 0,
    rating_2        INT DEFAULT 0,
    rating_3        INT DEFAULT 0,
    rating_4        INT DEFAULT 0,
    rating_5        INT DEFAULT 0,
    avg_rating      DECIMAL(3,2) DEFAULT 0.00,
    total_ratings   INT DEFAULT 0,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uniq_entity (entity_type, entity_id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 7. IMAGES  (polymorphic: attach to a restaurant or a dish)
-- ------------------------------------------------------------
CREATE TABLE images (
    image_id        INT AUTO_INCREMENT PRIMARY KEY,
    entity_type     ENUM('restaurant','dish') NOT NULL,
    entity_id       INT NOT NULL,
    image_url       VARCHAR(500) NOT NULL,
    caption         VARCHAR(200),
    is_primary      BOOLEAN DEFAULT FALSE,
    uploaded_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE INDEX idx_dishes_restaurant ON dishes(restaurant_id);
CREATE INDEX idx_reviews_restaurant ON reviews(restaurant_id);
CREATE INDEX idx_reviews_dish ON reviews(dish_id);
CREATE INDEX idx_images_entity ON images(entity_type, entity_id);
CREATE INDEX idx_ratings_entity ON ratings(entity_type, entity_id);

-- ============================================================
-- TRIGGERS: keep ratings + avg_rating/total_reviews in sync
-- whenever a review is inserted
-- ============================================================
DELIMITER //

CREATE TRIGGER trg_review_after_insert
AFTER INSERT ON reviews
FOR EACH ROW
BEGIN
    -- Restaurant-level rating rollup
    INSERT INTO ratings (entity_type, entity_id, rating_1, rating_2, rating_3, rating_4, rating_5, avg_rating, total_ratings)
    SELECT 'restaurant', NEW.restaurant_id,
        SUM(rating=1), SUM(rating=2), SUM(rating=3), SUM(rating=4), SUM(rating=5),
        AVG(rating), COUNT(*)
    FROM reviews WHERE restaurant_id = NEW.restaurant_id
    ON DUPLICATE KEY UPDATE
        rating_1 = VALUES(rating_1), rating_2 = VALUES(rating_2), rating_3 = VALUES(rating_3),
        rating_4 = VALUES(rating_4), rating_5 = VALUES(rating_5),
        avg_rating = VALUES(avg_rating), total_ratings = VALUES(total_ratings);

    UPDATE restaurants SET
        avg_rating = (SELECT avg_rating FROM ratings WHERE entity_type='restaurant' AND entity_id = NEW.restaurant_id),
        total_reviews = (SELECT total_ratings FROM ratings WHERE entity_type='restaurant' AND entity_id = NEW.restaurant_id)
    WHERE restaurant_id = NEW.restaurant_id;

    -- Dish-level rating rollup (only if the review targets a specific dish)
    IF NEW.dish_id IS NOT NULL THEN
        INSERT INTO ratings (entity_type, entity_id, rating_1, rating_2, rating_3, rating_4, rating_5, avg_rating, total_ratings)
        SELECT 'dish', NEW.dish_id,
            SUM(rating=1), SUM(rating=2), SUM(rating=3), SUM(rating=4), SUM(rating=5),
            AVG(rating), COUNT(*)
        FROM reviews WHERE dish_id = NEW.dish_id
        ON DUPLICATE KEY UPDATE
            rating_1 = VALUES(rating_1), rating_2 = VALUES(rating_2), rating_3 = VALUES(rating_3),
            rating_4 = VALUES(rating_4), rating_5 = VALUES(rating_5),
            avg_rating = VALUES(avg_rating), total_ratings = VALUES(total_ratings);

        UPDATE dishes SET
            avg_rating = (SELECT avg_rating FROM ratings WHERE entity_type='dish' AND entity_id = NEW.dish_id),
            total_reviews = (SELECT total_ratings FROM ratings WHERE entity_type='dish' AND entity_id = NEW.dish_id)
        WHERE dish_id = NEW.dish_id;
    END IF;
END//

DELIMITER ;

-- ============================================================
-- SEED DATA: 27 well-known Madurai restaurants
-- (Names/specialties verified from public restaurant guides & reviews.
--  Exact addresses/phone numbers are placeholders -- replace with
--  Google Places / Zomato API data before going to production.)
-- ============================================================

INSERT INTO restaurants (name, area, address, phone, category_id, price_range, is_veg_only, opening_hours) VALUES
('Murugan Idli Shop', 'West Masi Street', 'West Masi Street, Madurai 625001', '+91-452-0000001', 1, 'budget', TRUE, '6:00 AM - 11:00 PM'),
('Hotel Sree Sabarees', 'Netaji Road / College House', 'Netaji Road, Madurai 625001', '+91-452-0000002', 1, 'budget', TRUE, '6:30 AM - 10:30 PM'),
('Bhagawati Mohan''s Bhojanshala', 'Town Hall Road', 'Town Hall Road, Madurai', '+91-452-0000003', 5, 'mid-range', TRUE, '11:00 AM - 10:00 PM'),
('Amma Mess', 'Alagar Koil Main Road', 'Alagar Koil Main Road, Madurai', '+91-452-0000004', 2, 'mid-range', FALSE, '11:00 AM - 11:00 PM'),
('Chandran Mess', 'Tallakulam', '2, Perumal Kovil North St, Tallakulam, Madurai 625002', '+91-452-0000005', 2, 'mid-range', FALSE, '12:00 PM - 11:00 PM'),
('Konar Mess', 'Near Meenakshi Temple', 'Netaji Road area, Madurai', '+91-452-0000006', 2, 'mid-range', FALSE, '7:00 AM - 10:00 PM'),
('Kumar Mess', 'Bypass Road / Azhagar Koil Street', 'Bypass Road, Madurai', '+91-452-0000007', 2, 'mid-range', FALSE, '11:00 AM - 11:00 PM'),
('Muniyandi Vilas', 'Multiple Branches', 'Madurai (originating outlet)', '+91-452-0000008', 2, 'mid-range', FALSE, '11:00 AM - 11:00 PM'),
('Arumugam Mess', 'Alagar Koil Road', 'Alagar Koil Road, Madurai', '+91-452-0000009', 2, 'budget', FALSE, '11:00 AM - 10:00 PM'),
('Zaitoon Restaurant', 'Madurai', 'Madurai', '+91-452-0000010', 2, 'mid-range', FALSE, '12:00 PM - 11:00 PM'),
('Konar Kadai', 'Madurai', 'Madurai', '+91-452-0000011', 2, 'budget', FALSE, '11:00 AM - 10:00 PM'),
('Madurai Bun Parotta Kadai (Sri Meenakshi)', 'Aavin Signal, Managiri', 'Aavin Signal, Kallal Rd, Managiri, Madurai 625020', '+91-452-0000012', 3, 'budget', FALSE, '6:00 PM - 1:00 AM'),
('Famous Jigarthanda', 'Near Thirumalai Nayakar Mahal', 'Near Thirumalai Nayakar Mahal signal, Madurai', '+91-452-0000013', 4, 'budget', TRUE, '10:00 AM - 11:00 PM'),
('Sri Nagalakshmi Annexe', 'Chinna Chokikulam', 'Chinna Chokikulam, Madurai', '+91-452-0000014', 7, 'budget', TRUE, '8:00 AM - 9:00 PM'),
('Visalam Coffee Shop', 'Chinna Chokikulam', 'Chinna Chokikulam, Madurai', '+91-452-0000015', 4, 'budget', TRUE, '5:30 AM - 9:00 PM'),
('House of Paneer', 'Madurai', 'Madurai', '+91-452-0000016', 5, 'mid-range', TRUE, '11:00 AM - 10:30 PM'),
('Royal Court', 'Madurai', 'Madurai', '+91-452-0000017', 6, 'premium', FALSE, '11:00 AM - 11:00 PM'),
('Phil''s Bistro', 'Multiple Areas', 'Madurai', '+91-452-0000018', 6, 'mid-range', FALSE, '11:00 AM - 11:00 PM'),
('The Chopstix', 'KK Nagar', 'KK Nagar, Madurai', '+91-452-0000019', 8, 'mid-range', FALSE, '12:00 PM - 11:00 PM'),
('Barbecue Nation Madurai', 'Madurai', 'Madurai', '+91-452-0000020', 9, 'premium', FALSE, '12:00 PM - 11:00 PM'),
('Heritage Madurai', 'Temple Town', 'Madurai', '+91-452-0000021', 6, 'premium', FALSE, '7:00 AM - 11:00 PM'),
('Hotel Sri Annapoorna Tower', 'Sathamangalam', 'Sathamangalam, Madurai', '+91-452-0000022', 1, 'budget', TRUE, '6:30 AM - 10:00 PM'),
('Thangam Hotel', 'Arappalayam', 'Arappalayam, Madurai', '+91-452-0000023', 6, 'mid-range', FALSE, '11:00 AM - 11:00 PM'),
('Poppy''s Hotel', 'KK Nagar', 'KK Nagar, Madurai', '+91-452-0000024', 6, 'mid-range', FALSE, '11:00 AM - 11:00 PM'),
('V Grand Hotel', 'KK Nagar', 'KK Nagar, Madurai', '+91-452-0000025', 6, 'mid-range', FALSE, '11:00 AM - 11:00 PM'),
('Vishaal de Mal', 'KK Nagar', 'KK Nagar, Madurai', '+91-452-0000026', 6, 'mid-range', FALSE, '11:00 AM - 11:00 PM'),
('Sriram Mess', 'Madurai', 'Madurai', '+91-452-0000027', 1, 'budget', TRUE, '7:00 AM - 9:30 PM');

-- ------------------------------------------------------------
-- DISHES (signature items per restaurant)
-- ------------------------------------------------------------
INSERT INTO dishes (restaurant_id, name, category_id, description, price, is_veg) VALUES
-- Murugan Idli Shop (1)
(1, 'Soft Idli with Chutneys', 1, 'Malli-poo soft idli served with a spread of chutneys', 60.00, TRUE),
(1, 'Masala Dosa', 1, 'Crisp dosa with spiced potato filling', 90.00, TRUE),
(1, 'Ghee Pongal', 1, 'Rice-lentil pongal finished with ghee', 70.00, TRUE),

-- Hotel Sree Sabarees (2)
(2, 'Ghee Podu Dosa', 1, 'Dosa topped with a generous layer of ghee', 85.00, TRUE),
(2, 'Full Meals (Banana Leaf)', 1, 'Traditional South Indian thali on banana leaf', 150.00, TRUE),
(2, 'Sambar Vada', 1, 'Deep fried lentil vada dunked in sambar', 55.00, TRUE),

-- Bhagawati Mohan's Bhojanshala (3)
(3, 'Special Roti Thali', 5, 'Large North Indian thali with assorted rotis and curries', 220.00, TRUE),
(3, 'Paneer Butter Masala', 5, 'Paneer cubes in rich tomato-butter gravy', 190.00, TRUE),

-- Amma Mess (4)
(4, 'Mutton Biryani', 2, 'Signature Madurai-style mutton biryani', 220.00, FALSE),
(4, 'Kola Urundai', 2, 'Deep fried minced mutton balls with spices', 180.00, FALSE),
(4, 'Crab Omelette', 2, 'Egg omelette loaded with crab meat', 200.00, FALSE),
(4, 'Ayira Meen Kuzhambu', 2, 'Tiny ayira fish cooked in tangy curry', 190.00, FALSE),

-- Chandran Mess (5)
(5, 'Kola Urundai', 2, 'Hand-pounded mutton balls, stone-ground spices', 180.00, FALSE),
(5, 'Mutton Biryani', 2, 'Traditional Chandran Mess biryani', 210.00, FALSE),
(5, 'Crab Roast', 2, 'Crab roasted in Chettinad-style masala', 230.00, FALSE),
(5, 'Nattukozhi Kulambu', 2, 'Country chicken in spicy gravy', 200.00, FALSE),

-- Konar Mess (6)
(6, 'Kari Dosa', 2, 'Dosa topped with minced mutton', 140.00, FALSE),
(6, 'Elumbu Roast', 2, 'Bone marrow roast, deeply spiced', 210.00, FALSE),
(6, 'Idiyappam with Nalli Roast', 2, 'String hoppers paired with bone roast', 190.00, FALSE),

-- Kumar Mess (7)
(7, 'Mutton Biryani', 2, 'Well-known Kumar Mess biryani', 210.00, FALSE),
(7, 'Crab Varuval', 2, 'Dry-roasted spicy crab', 230.00, FALSE),
(7, 'Mutton Chukka', 2, 'Semi-dry spiced mutton', 200.00, FALSE),

-- Muniyandi Vilas (8)
(8, 'Mutton Biryani', 2, 'The dish Muniyandi Vilas is known for city-wide', 200.00, FALSE),
(8, 'Ayira Fish Curry', 2, 'Curry made with tiny ayira fish', 180.00, FALSE),
(8, 'Crab Omelette', 2, 'Signature crab-loaded omelette', 190.00, FALSE),

-- Arumugam Mess (9)
(9, 'Kudal Roast', 2, 'Goat intestine roast, a Madurai specialty', 170.00, FALSE),
(9, 'Mutton Curry', 2, 'Classic mutton curry with rice', 180.00, FALSE),

-- Zaitoon Restaurant (10)
(10, 'Mutton Raan Mandi Biryani', 2, 'Slow-cooked mutton leg served over mandi rice', 350.00, FALSE),

-- Konar Kadai (11)
(11, 'Chicken Kari Dosa', 2, 'Dosa topped with minced chicken', 130.00, FALSE),
(11, 'Mutton Chukka', 2, 'Dry roasted mutton, well spiced', 190.00, FALSE),

-- Madurai Bun Parotta Kadai (12)
(12, 'Bun Parotta with Mutton Chukka', 3, 'Soft layered bun parotta served with mutton chukka', 160.00, FALSE),
(12, 'Ilai Parotta', 3, 'Thin, layered parotta soaked in gravy', 90.00, FALSE),
(12, 'Mutton/Chicken Biryani', 3, 'Weekend special biryani', 200.00, FALSE),

-- Famous Jigarthanda (13)
(13, 'Regular Jigarthanda', 4, 'Almond gum, milk, sarsaparilla syrup, ice cream', 70.00, TRUE),
(13, 'Special Jigarthanda', 4, 'Loaded version with extra toppings', 100.00, TRUE),
(13, 'Mini Jigarthanda', 4, 'Smaller portion for a quick treat', 45.00, TRUE),

-- Sri Nagalakshmi Annexe (14)
(14, 'Saurashtrian Sweet Rice', 7, 'Rice-based sweet dish from the Saurashtrian community', 80.00, TRUE),

-- Visalam Coffee Shop (15)
(15, 'Filter Coffee', 4, 'Classic South Indian filter coffee', 20.00, TRUE),

-- House of Paneer (16)
(16, 'Paneer Butter Masala', 5, 'Rich paneer curry in butter-tomato gravy', 200.00, TRUE),
(16, 'Paneer Tikka', 5, 'Grilled marinated paneer cubes', 220.00, TRUE),
(16, 'Kadai Paneer', 5, 'Paneer cooked with peppers in kadai masala', 210.00, TRUE),

-- Royal Court (17)
(17, 'North Indian Thali', 6, 'Assorted North Indian curries with breads', 300.00, TRUE),
(17, 'Chinese Combo Platter', 6, 'Mixed Indo-Chinese platter', 280.00, FALSE),

-- Phil's Bistro (18)
(18, 'Fried Chicken', 6, 'American-style crispy fried chicken', 260.00, FALSE),
(18, 'Lamb Shank', 6, 'Slow-cooked lamb shank', 380.00, FALSE),
(18, 'Pasta Alfredo', 6, 'Creamy Italian pasta', 240.00, TRUE),

-- The Chopstix (19)
(19, 'Chicken Peri Peri Momos', 8, 'Momos tossed in peri peri sauce', 180.00, FALSE),
(19, 'Chicken Manchurian', 8, 'South-Indian style Indo-Chinese chicken manchurian', 210.00, FALSE),

-- Barbecue Nation Madurai (20)
(20, 'Live Barbecue Platter', 9, 'Unlimited live-grilled starters', 700.00, FALSE),
(20, 'Grilled Chicken Skewers', 9, 'Tandoor-grilled marinated chicken', 320.00, FALSE),

-- Heritage Madurai (21)
(21, 'Chettinad Thali', 6, 'Fine-dining Chettinad tasting thali', 450.00, FALSE),
(21, 'Continental Platter', 6, 'Multi-course continental spread', 500.00, FALSE),

-- Hotel Sri Annapoorna Tower (22)
(22, 'Tiffin Combo', 1, 'Idli, vada, dosa combo', 100.00, TRUE),
(22, 'Mysore Pak', 1, 'Classic ghee sweet', 40.00, TRUE),

-- Thangam Hotel (23)
(23, 'Chicken Biryani', 6, 'House special biryani', 200.00, FALSE),

-- Poppy's Hotel (24)
(24, 'Veg Fried Rice', 6, 'Indo-Chinese style fried rice', 150.00, TRUE),

-- V Grand Hotel (25)
(25, 'Butter Chicken', 6, 'North Indian curry classic', 240.00, FALSE),

-- Vishaal de Mal (26)
(26, 'Family Combo Meal', 6, 'Multi-cuisine family platter', 500.00, FALSE),

-- Sriram Mess (27)
(27, 'Banana Leaf Meals', 1, 'Full vegetarian thali with sambar, rasam, curd rice', 140.00, TRUE),
(27, 'Curd Rice', 1, 'Comfort curd rice with tempering', 60.00, TRUE);

-- ------------------------------------------------------------
-- USERS
-- ------------------------------------------------------------
INSERT INTO users (name, email) VALUES
('Aravindan A', 'aravindan.a@example.com'),
('Antony J', 'antony.j@example.com'),
('Lalith K', 'lalith.k@example.com'),
('Jash P', 'jash.p@example.com'),
('Satheesh R', 'satheesh.r@example.com'),
('Christina J', 'christina.j@example.com'),
('Tindipotha C', 'tindipotha.c@example.com'),
('Mohanraj N', 'mohanraj.n@example.com'),
('Vinoth V', 'vinoth.v@example.com'),
('Prashant S', 'prashant.s@example.com'),
('Pasupathi T', 'pasupathi.t@example.com'),
('KV', 'kv@example.com'),
('Mars P', 'mars.p@example.com');

-- ------------------------------------------------------------
-- REVIEWS (sample seed reviews; triggers auto-populate ratings)
-- ------------------------------------------------------------
INSERT INTO reviews (user_id, restaurant_id, dish_id, rating, comment, review_date) VALUES
(1, 1, 1, 5, 'Sambar was awesome, plain idli and podi idli are must try.', '2026-05-02'),
(2, 4, 9, 4, 'Very nice taste, more variety of non-veg dishes like mutton chukka and chicken chukka.', '2026-05-10'),
(3, 4, NULL, 4, 'Popular restaurant serving Madurai signature dishes at nominal cost.', '2026-05-11'),
(4, 2, 5, 5, 'Best idli in Madurai, dipping chutneys are a must try, fully AC.', '2026-04-20'),
(5, 12, 30, 3, 'Bun porotta was just okay, nothing worth the hype.', '2026-03-15'),
(6, 12, 30, 2, 'Chicken drumsticks were a total waste, no flavour at all.', '2026-03-16'),
(7, 6, 17, 5, 'Best version of Kari Dosa I have had, crab kari dose was the best.', '2026-02-28'),
(8, 2, 4, 4, 'Earlier days Sabareesh was very famous, still a solid tiffin spot.', '2026-06-01'),
(9, 5, 13, 5, 'Kola Urundai made from scratch, every dish was excellent.', '2026-05-18'),
(10, 7, 21, 4, 'Mutton biryani and mutton chukka were flavourful and well prepared.', '2026-04-05'),
(11, 6, 18, 5, 'Mutton kari dosa is awesome, elumbu roast is the tastiest.', '2026-01-22'),
(12, 4, NULL, 5, 'Non-veg paradise, great value for money, warm hospitality.', '2026-06-10'),
(13, 4, NULL, 3, 'Very popular and quite crowded, food was tasty but rushed.', '2026-06-11'),
(1, 13, 33, 5, 'The ultimate summer cooler in Madurai, special jigarthanda is loaded.', '2026-05-25'),
(2, 8, 24, 5, 'Best mutton biryani I have had in Madurai, ayira fish curry is unique.', '2026-04-30'),
(3, 16, 40, 4, 'Paneer butter masala rich and creamy, great veg specialty restaurant.', '2026-03-10'),
(4, 20, 45, 5, 'Great live barbecue spread, good for family celebrations.', '2026-02-14'),
(5, 27, 48, 4, 'Classic banana leaf meals, curd rice was very comforting.', '2026-01-05'),
(6, 21, 43, 5, 'Fine dining Chettinad thali, excellent ambience at the heritage hotel.', '2026-06-20'),
(7, 9, 26, 4, 'Kudal roast is an adventurous must-try, fresh and well cleaned.', '2026-05-14');

-- ------------------------------------------------------------
-- IMAGES  (placeholder URLs -- replace with real photos / your own uploads
-- or a Google Places / Zomato photo API before going live)
-- ------------------------------------------------------------
INSERT INTO images (entity_type, entity_id, image_url, caption, is_primary) VALUES
('restaurant', 1, '/images/restaurants/murugan-idli-shop.jpg', 'Murugan Idli Shop storefront', TRUE),
('restaurant', 4, '/images/restaurants/amma-mess.jpg', 'Amma Mess dining area', TRUE),
('restaurant', 6, '/images/restaurants/konar-mess.jpg', 'Konar Mess signage', TRUE),
('restaurant', 8, '/images/restaurants/muniyandi-vilas.jpg', 'Muniyandi Vilas outlet', TRUE),
('restaurant', 13, '/images/restaurants/famous-jigarthanda.jpg', 'Famous Jigarthanda counter', TRUE),
('restaurant', 12, '/images/restaurants/bun-parotta-kadai.jpg', 'Bun Parotta Kadai stall at night', TRUE),
('dish', 1, '/images/dishes/idli-chutneys.jpg', 'Soft idli with chutney spread', TRUE),
('dish', 9, '/images/dishes/mutton-biryani-amma-mess.jpg', 'Amma Mess mutton biryani', TRUE),
('dish', 11, '/images/dishes/crab-omelette.jpg', 'Crab omelette close-up', TRUE),
('dish', 17, '/images/dishes/kari-dosa.jpg', 'Kari dosa topped with minced mutton', TRUE),
('dish', 33, '/images/dishes/special-jigarthanda.jpg', 'Special Jigarthanda with toppings', TRUE),
('dish', 30, '/images/dishes/bun-parotta.jpg', 'Bun parotta with mutton chukka', TRUE);

-- ============================================================
-- USEFUL QUERIES
-- ============================================================

-- Top rated restaurants
-- SELECT name, area, avg_rating, total_reviews FROM restaurants ORDER BY avg_rating DESC, total_reviews DESC;

-- Top rated dishes with restaurant name
-- SELECT d.name AS dish, r.name AS restaurant, d.avg_rating, d.total_reviews
-- FROM dishes d JOIN restaurants r ON d.restaurant_id = r.restaurant_id
-- ORDER BY d.avg_rating DESC, d.total_reviews DESC;

-- All reviews for a restaurant, newest first
-- SELECT u.name, rv.rating, rv.comment, rv.review_date
-- FROM reviews rv JOIN users u ON rv.user_id = u.user_id
-- WHERE rv.restaurant_id = 4 ORDER BY rv.review_date DESC;

-- Restaurants by category
-- SELECT c.name AS category, r.name AS restaurant
-- FROM restaurants r JOIN categories c ON r.category_id = c.category_id
-- ORDER BY c.name, r.name;
