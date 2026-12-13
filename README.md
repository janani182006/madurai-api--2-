🍽️ DishRank
Dish-Specific Rating & Signature Dish Discovery Platform

Discover the best dish — not just the best restaurant.


"Java" (https://img.shields.io/badge/Java-17-orange?style=for-the-badge&logo=openjdk) "Spring Boot" (https://img.shields.io/badge/Spring_Boot-3.x-green?style=for-the-badge&logo=springboot) "MySQL" (https://img.shields.io/badge/MySQL-Database-blue?style=for-the-badge&logo=mysql) "HTML" (https://img.shields.io/badge/HTML5-Frontend-orange?style=for-the-badge&logo=html5) "CSS" (https://img.shields.io/badge/CSS3-Styling-blue?style=for-the-badge&logo=css3) "JavaScript" (https://img.shields.io/badge/JavaScript-Frontend-yellow?style=for-the-badge&logo=javascript)

---
📌 Overview

DishRank is a dish-specific restaurant discovery platform designed to help users find the best-rated, most popular, and signature dishes available at individual restaurants.

Most restaurant discovery platforms primarily answer:

«"Which restaurant should I visit?"»

DishRank focuses on another important question:

«🍛 "What should I actually order there?"»

Instead of depending only on an overall restaurant rating, DishRank focuses on individual dish ratings.

This allows users to understand what each restaurant is actually famous for and discover its highest-rated dishes.

💡 Problem Statement

Imagine visiting a restaurant with hundreds of positive reviews.

The restaurant might serve:

🍛 Biryani
🍗 Chicken 65
🥘 Mutton Curry
🍜 Noodles
🍚 Fried Rice
🥞 Dosa
But an overall restaurant rating of 4.5 ⭐ does not tell you which individual dish is the best.

Customers still have questions like:

«🤔 What should I order?»

«⭐ Which dish has the highest rating?»

«👑 What is this restaurant famous for?»

«🍽️ Which dish do customers recommend?»

DishRank is designed to solve this problem through dish-level ratings and signature-dish discovery.

💡 Solution

DishRank maintains ratings for individual dishes rather than treating the entire restaurant as a single rating entity.

                🏨 RESTAURANT
                      │
                      ▼
                🍽️ DISH MENU
                      │
        ┌─────────────┼─────────────┐
        ▼             ▼             ▼
     🍛 Dish A      🍗 Dish B      🍜 Dish C
        │             │             │
        ▼             ▼             ▼
      ⭐ 4.8         ⭐ 4.5         ⭐ 4.2
        │             │             │
        └─────────────┼─────────────┘
                      ▼
              📊 Rating Analysis
                      │
                      ▼
             🏆 Highest Rated Dish
                      │
                      ▼
               👑 SIGNATURE DISH
⭐ Example

Consider a restaurant called Spice Garden.

Dish| Rating 🍛 Chicken Biryani| ⭐ 4.8 🥘 Mutton Biryani| ⭐ 4.6 🍗 Chicken 65| ⭐ 4.5 🍚 Fried Rice| ⭐ 4.2 🍜 Noodles| ⭐ 4.0

👑 Signature Dish

🍛 Chicken Biryani — ⭐ 4.8

Instead of spending time searching through hundreds of restaurant reviews, users can quickly identify the restaurant's most highly rated dish.

✨ Core Features

🏨 Restaurant Discovery

Users can browse restaurants and explore their available dishes.

🍽️ Dish-Level Ratings

Each dish maintains its own rating rather than depending only on the restaurant's overall rating.

👑 Signature Dish Identification

The system can highlight the highest-rated or most recommended dish of a restaurant.

⭐ Customer Ratings

Users can provide ratings for dishes they have tried.

💬 Reviews & Feedback

Customers can share feedback about individual dishes.

🔍 Search

Users can search for restaurants and specific dishes.

🏆 Dish Ranking

Dishes can be ranked according to their customer ratings and popularity.

📱 Responsive Interface

Designed to provide a simple and accessible experience across different screen sizes.

🧠 How DishRank Works

USER │ ▼ SEARCH RESTAURANT │ ▼ VIEW RESTAURANT │ ▼ EXPLORE DISHES │ ▼ VIEW DISH RATINGS │ ├──────────────► CUSTOMER REVIEWS │ ▼ COMPARE DISHES │ ▼ VIEW SIGNATURE DISH │ ▼ DECIDE WHAT TO ORDER 🍽️

👑 Signature Dish Logic

The core idea behind DishRank is to identify the dishes that perform best according to customer feedback.

Customer Ratings │ ▼ Individual Dish Ratings │ ▼ Average Rating Calculation │ ▼ Dish Ranking │ ▼ Highest-Rated Dish │ ▼ 👑 Signature Dish

As the platform develops, the ranking can be expanded beyond average rating to consider:

Number of ratings
Popularity
Recent ratings
Customer sentiment
Review count
🛠️ Technology Stack

Frontend

HTML5
CSS3
JavaScript
Backend

Java
Spring Boot
REST APIs
Database

MySQL
Development Tools

VS Code / IntelliJ IDEA
Git
GitHub
Postman
🏗️ Proposed Architecture

┌───────────────────────────────┐ │ USER │ └──────────────┬────────────────┘ │ ▼ ┌───────────────────────────────┐ │ WEB APPLICATION │ │ HTML + CSS + JavaScript │ └──────────────┬────────────────┘ │ REST API ▼ ┌───────────────────────────────┐ │ SPRING BOOT BACKEND │ │ │ │ Restaurant Service │ │ Dish Service │ │ Rating Service │ │ Review Service │ └──────────────┬────────────────┘ │ ▼ ┌───────────────────────────────┐ │ MySQL │ │ │ │ Restaurants │ │ Dishes │ │ Users │ │ Ratings │ │ Reviews │ └───────────────────────────────┘

🗄️ Database Design

The application can be organized around the following core entities:

USER │ └──── gives ────► RATING │ ▼ RESTAURANT ─────► DISH ◄──── REVIEW │ │ └──── contains multiple dishes

Main Tables

Users

user_id
name
email
Restaurants

restaurant_id
restaurant_name
location
description
Dishes

dish_id
restaurant_id
dish_name
description
price
Ratings

rating_id
user_id
dish_id
rating
Reviews

review_id
user_id
dish_id
review_text
📁 Suggested Project Structure

DishRank/ │ ├── backend/ │ └── src/ │ └── main/ │ ├── java/ │ │ └── com/dishrank/ │ │ ├── controller/ │ │ ├── service/ │ │ ├── repository/ │ │ ├── model/ │ │ └── dto/ │ │ │ └── resources/ │ └── application.properties │ ├── frontend/ │ ├── index.html │ ├── restaurants.html │ ├── dishes.html │ ├── css/ │ └── js/ │ ├── screenshots/ │ ├── README.md │ └── LICENSE

🚀 Getting Started

Clone the repository
git clone YOUR_REPOSITORY_URL

Enter the project directory
cd DishRank

Configure MySQL
Create the database:

CREATE DATABASE dishrank;

Configure your database credentials inside:

application.properties

Start the Spring Boot backend
mvn spring-boot:run

Open the frontend
Open:

frontend/index.html

in your browser.

📸 Screenshots

Add screenshots here once the UI is ready.

🏠 Home Page

«Add Home Page screenshot here.»

🏨 Restaurant Page

«Add Restaurant Page screenshot here.»

🍽️ Dish Details

«Add Dish Details screenshot here.»

👑 Signature Dish

«Add Signature Dish screenshot here.»

🔮 Future Enhancements

🔐 User authentication
❤️ Favorite dishes
📍 Location-based restaurant discovery
🗺️ Maps integration
📸 Dish image uploads
🤖 AI-powered food recommendations
💬 Sentiment analysis of reviews
🧠 Personalized recommendations
📊 Restaurant analytics dashboard
📱 Mobile application
🏆 City-wise dish rankings
🔥 Trending dishes
🍽️ Cuisine-based recommendations
🎯 Project Vision

DishRank aims to move restaurant discovery from:

«"Which restaurant is highly rated?"»

to:

«"What is the best dish I should try there?"»

By focusing on dish-specific ratings, the platform can make food discovery more useful, transparent, and personalized.

👩‍💻 Author

Janani A

B.Tech — Computer Science & Business Systems PSNA College of Engineering and Technology

📧 Email: ajanani182006@gmail.com

🍽️ Discover. Rate. Taste. Repeat.
If you find DishRank interesting, consider giving the repository a ⭐!
