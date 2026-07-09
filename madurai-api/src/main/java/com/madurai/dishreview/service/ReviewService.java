package com.madurai.dishreview.service;

import com.madurai.dishreview.entity.Review;
import com.madurai.dishreview.repository.AppUserRepository;
import com.madurai.dishreview.repository.DishRepository;
import com.madurai.dishreview.repository.ReviewRepository;
import com.madurai.dishreview.repository.RestaurantRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class ReviewService {

    @Autowired
    private ReviewRepository reviewRepository;
    @Autowired
    private AppUserRepository userRepository;
    @Autowired
    private RestaurantRepository restaurantRepository;
    @Autowired
    private DishRepository dishRepository;

    public List<Review> getAllReviews() {
        return reviewRepository.findAll();
    }

    public List<Review> getReviewsForRestaurant(Integer restaurantId) {
        return reviewRepository.findByRestaurant_RestaurantIdOrderByReviewDateDesc(restaurantId);
    }

    public List<Review> getReviewsForDish(Integer dishId) {
        return reviewRepository.findByDish_DishIdOrderByReviewDateDesc(dishId);
    }

    // Validates the referenced user/restaurant/dish actually exist, then saves.
    // Saving here is the ONLY step needed - the MySQL trigger
    // (trg_review_after_insert) handles recalculating the ratings table
    // and the avg_rating/total_reviews columns automatically, at the
    // database level, right after this INSERT commits.
    public String validateReview(Review review) {
        if (review.getUser() == null || review.getUser().getUserId() == null
                || !userRepository.existsById(review.getUser().getUserId())) {
            return "A valid user.userId is required";
        }
        if (review.getRestaurant() == null || review.getRestaurant().getRestaurantId() == null
                || !restaurantRepository.existsById(review.getRestaurant().getRestaurantId())) {
            return "A valid restaurant.restaurantId is required";
        }
        if (review.getDish() != null && review.getDish().getDishId() != null
                && !dishRepository.existsById(review.getDish().getDishId())) {
            return "dish.dishId does not exist";
        }
        return null; // null = valid
    }

    public Review createReview(Review review) {
        return reviewRepository.save(review);
    }

    public boolean deleteReview(Integer id) {
        if (!reviewRepository.existsById(id)) {
            return false;
        }
        reviewRepository.deleteById(id);
        return true;
    }
}
