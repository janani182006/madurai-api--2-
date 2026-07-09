package com.madurai.dishreview.controller;

import com.madurai.dishreview.entity.Review;
import com.madurai.dishreview.service.ReviewService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/reviews")
@CrossOrigin(origins = "*")
public class ReviewController {

    @Autowired
    private ReviewService reviewService;

    @GetMapping
    public List<Review> getAllReviews() {
        return reviewService.getAllReviews();
    }

    @GetMapping("/restaurant/{restaurantId}")
    public List<Review> getReviewsForRestaurant(@PathVariable Integer restaurantId) {
        return reviewService.getReviewsForRestaurant(restaurantId);
    }

    @GetMapping("/dish/{dishId}")
    public List<Review> getReviewsForDish(@PathVariable Integer dishId) {
        return reviewService.getReviewsForDish(dishId);
    }

    // Body example (dish is optional - omit it to review the restaurant as a whole):
    // {
    //   "user": { "userId": 1 },
    //   "restaurant": { "restaurantId": 1 },
    //   "dish": { "dishId": 1 },
    //   "rating": 5,
    //   "comment": "Amazing idli!",
    //   "reviewDate": "2026-07-08"
    // }
    //
    // NOTE: saving this review is all this API needs to do - the MySQL
    // trigger (trg_review_after_insert) automatically recalculates the
    // `ratings` table and avg_rating/total_reviews on restaurants/dishes.
    @PostMapping
    public ResponseEntity<?> createReview(@Valid @RequestBody Review review) {
        String validationError = reviewService.validateReview(review);
        if (validationError != null) {
            return ResponseEntity.badRequest().body(validationError);
        }
        Review saved = reviewService.createReview(review);
        return ResponseEntity.status(HttpStatus.CREATED).body(saved);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteReview(@PathVariable Integer id) {
        if (!reviewService.deleteReview(id)) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.noContent().build();
        // Note: deleting a review does NOT retroactively recalculate ratings,
        // since the trigger only fires on INSERT. Worth mentioning if asked.
    }
}
