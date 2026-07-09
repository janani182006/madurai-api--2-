package com.madurai.dishreview.controller;

import com.madurai.dishreview.entity.Rating;
import com.madurai.dishreview.service.RatingService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

// Read-only on purpose: this table is populated by the DB trigger,
// not by the API. See RatingService / Rating entity for details.
@RestController
@RequestMapping("/api/ratings")
@CrossOrigin(origins = "*")
public class RatingController {

    @Autowired
    private RatingService ratingService;

    @GetMapping("/restaurant/{restaurantId}")
    public ResponseEntity<Rating> getRestaurantRating(@PathVariable Integer restaurantId) {
        return ratingService.getRestaurantRating(restaurantId)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/dish/{dishId}")
    public ResponseEntity<Rating> getDishRating(@PathVariable Integer dishId) {
        return ratingService.getDishRating(dishId)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }
}
