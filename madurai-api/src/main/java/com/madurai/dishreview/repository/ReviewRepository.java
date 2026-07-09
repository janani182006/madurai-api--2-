package com.madurai.dishreview.repository;

import com.madurai.dishreview.entity.Review;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface ReviewRepository extends JpaRepository<Review, Integer> {
    List<Review> findByRestaurant_RestaurantIdOrderByReviewDateDesc(Integer restaurantId);
    List<Review> findByDish_DishIdOrderByReviewDateDesc(Integer dishId);
    List<Review> findByUser_UserId(Integer userId);
}
