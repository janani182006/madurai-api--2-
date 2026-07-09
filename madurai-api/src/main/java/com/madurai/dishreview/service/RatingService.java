package com.madurai.dishreview.service;

import com.madurai.dishreview.entity.Rating;
import com.madurai.dishreview.repository.RatingRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.Optional;

// Read-only service on purpose: the `ratings` table is populated by the
// MySQL trigger, not by application code. This service never writes to it.
@Service
public class RatingService {

    @Autowired
    private RatingRepository ratingRepository;

    public Optional<Rating> getRestaurantRating(Integer restaurantId) {
        return ratingRepository.findByEntityTypeAndEntityId("restaurant", restaurantId);
    }

    public Optional<Rating> getDishRating(Integer dishId) {
        return ratingRepository.findByEntityTypeAndEntityId("dish", dishId);
    }
}
