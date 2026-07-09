package com.madurai.dishreview.repository;

import com.madurai.dishreview.entity.Dish;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface DishRepository extends JpaRepository<Dish, Integer> {
    List<Dish> findByRestaurant_RestaurantId(Integer restaurantId);
    List<Dish> findByIsVeg(Boolean isVeg);
    List<Dish> findAllByOrderByAvgRatingDesc();
    // Powers dish-name search, e.g. searching "idli" finds "Soft Idli with Chutneys"
    // at every restaurant that serves it, not just restaurants named "Idli ...".
    List<Dish> findByNameContainingIgnoreCase(String name);
}
