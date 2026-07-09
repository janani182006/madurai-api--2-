# Madurai Dish Review API (Spring Boot)

REST API on top of your existing `dish_review_madurai` MySQL database.
It does NOT create the database - you already did that with
`Madurai_Dish_Review_Master.sql`. This API only reads/writes to it.

## 1. Setup (one-time)

1. Open `src/main/resources/application.properties`
2. Change this line to your real MySQL root password:
   ```
   spring.datasource.password=CHANGE_ME_TO_YOUR_MYSQL_PASSWORD
   ```
3. Make sure your `dish_review_madurai` database already exists (it does,
   since you ran the master SQL file already).

## 2. How to open/run this project

**Recommended: use an IDE (easiest for a beginner)**
- Open **IntelliJ IDEA** (Community edition is free) or **VS Code** with the
  "Extension Pack for Java" + "Spring Boot Extension Pack"
- File → Open → select this `madurai-api` folder
- Wait for it to download dependencies (needs internet, first time only)
- Run `DishReviewApplication.java` (right-click → Run)

**Or from a terminal (if you have Maven installed):**
```
cd madurai-api
mvn spring-boot:run
```

Either way, once it starts you'll see:
```
Tomcat started on port 8080
```

## 3. Test it's working

Open a browser or Postman and hit:
```
GET http://localhost:8080/api/restaurants
```
You should see your 27 restaurants as JSON.

## 4. All available endpoints

| Method | Endpoint | What it does |
|---|---|---|
| GET | `/api/categories` | List all categories |
| GET | `/api/restaurants` | List all restaurants |
| GET | `/api/restaurants?area=KK Nagar` | Filter by area |
| GET | `/api/restaurants?name=Mess` | Search by name |
| GET | `/api/restaurants/top-rated` | Restaurants sorted by rating |
| GET | `/api/restaurants/category/{id}` | Restaurants in a category |
| GET | `/api/restaurants/{id}` | One restaurant |
| POST | `/api/restaurants` | Add a restaurant |
| PUT | `/api/restaurants/{id}` | Edit a restaurant |
| DELETE | `/api/restaurants/{id}` | Delete a restaurant |
| GET | `/api/dishes` | List all dishes |
| GET | `/api/dishes?veg=true` | Only veg dishes |
| GET | `/api/dishes/top-rated` | Dishes sorted by rating |
| GET | `/api/dishes/restaurant/{id}` | Dishes for one restaurant |
| POST | `/api/dishes` | Add a dish |
| PUT / DELETE | `/api/dishes/{id}` | Edit / delete a dish |
| GET | `/api/users` | List reviewers |
| POST | `/api/users` | Add a reviewer |
| GET | `/api/reviews` | All reviews |
| GET | `/api/reviews/restaurant/{id}` | Reviews for a restaurant |
| GET | `/api/reviews/dish/{id}` | Reviews for a dish |
| POST | `/api/reviews` | **Add a review (triggers rating recalculation automatically)** |
| GET | `/api/ratings/restaurant/{id}` | Aggregated rating summary |
| GET | `/api/ratings/dish/{id}` | Aggregated rating summary |
| GET | `/api/images/restaurant/{id}` | Images for a restaurant |
| POST | `/api/images` | Add an image |

## 5. Example: posting a new review

```
POST http://localhost:8080/api/reviews
Content-Type: application/json

{
  "user": { "userId": 1 },
  "restaurant": { "restaurantId": 1 },
  "dish": { "dishId": 1 },
  "rating": 5,
  "comment": "Best idli in Madurai!",
  "reviewDate": "2026-07-08"
}
```
After this, `GET /api/ratings/restaurant/1` and `GET /api/restaurants/1` will
already reflect the new average - because the MySQL trigger you built earlier
(`trg_review_after_insert`) does that automatically. The API never calculates
ratings itself; it just writes the review and lets the database do its job.

## 6. Project structure (layered architecture)

```
src/main/java/com/madurai/dishreview/
  entity/       - one class per table (Restaurant, Dish, Review, ...)
  repository/   - Spring Data JPA interfaces (auto-generated queries)
  service/      - business logic sits here (validation, coordination
                  between repositories); controllers never talk to
                  repositories directly
  controller/   - REST endpoints (@GetMapping, @PostMapping, etc.);
                  each controller only calls its matching service
  config/       - global error handling
```

**Why a service layer?** It keeps controllers thin (just HTTP concerns:
status codes, request/response shape) and keeps business rules (e.g. "a
review needs a valid user, restaurant, and optionally dish") in one place,
separate from both the web layer and the database layer. This is the
standard `Controller -> Service -> Repository` pattern expected in most
Spring Boot codebases and interviews.

Dependencies themselves (Spring Web, Spring Data JPA, MySQL driver,
Validation) are declared in `pom.xml` at the project root - Maven reads
that file and downloads them automatically when you open the project.

## 7. Common issues

- **"Communications link failure"** → MySQL isn't running, or wrong
  port/password in `application.properties`
- **"Unknown database 'dish_review_madurai'"** → run the master SQL file
  first
- **404 on every endpoint** → check you're hitting `/api/...` and the app
  actually started (look for "Tomcat started on port 8080" in the console)
