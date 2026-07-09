package com.madurai.dishreview.repository;

import com.madurai.dishreview.entity.Restaurant;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface RestaurantRepository extends JpaRepository<Restaurant, Integer> {
    List<Restaurant> findByCategory_CategoryId(Integer categoryId);
    List<Restaurant> findByNameContainingIgnoreCase(String name);
    List<Restaurant> findByAreaContainingIgnoreCase(String area);
    List<Restaurant> findAllByOrderByAvgRatingDesc();
}
