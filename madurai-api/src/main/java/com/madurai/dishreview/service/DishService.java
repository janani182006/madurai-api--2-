package com.madurai.dishreview.service;

import com.madurai.dishreview.entity.Dish;
import com.madurai.dishreview.repository.DishRepository;
import com.madurai.dishreview.repository.RestaurantRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class DishService {

    @Autowired
    private DishRepository dishRepository;

    @Autowired
    private RestaurantRepository restaurantRepository;

    public List<Dish> getAllDishes() {
        return dishRepository.findAll();
    }

    public List<Dish> getDishesByVegStatus(Boolean isVeg) {
        return dishRepository.findByIsVeg(isVeg);
    }

    public List<Dish> searchByName(String name) {
        return dishRepository.findByNameContainingIgnoreCase(name);
    }

    public List<Dish> getTopRatedDishes() {
        return dishRepository.findAllByOrderByAvgRatingDesc();
    }

    public List<Dish> getDishesByRestaurant(Integer restaurantId) {
        return dishRepository.findByRestaurant_RestaurantId(restaurantId);
    }

    public Optional<Dish> getDishById(Integer id) {
        return dishRepository.findById(id);
    }

    // Returns null if the referenced restaurant doesn't exist -
    // controller turns that into a 400 Bad Request.
    public Dish createDish(Dish dish) {
        if (dish.getRestaurant() == null || dish.getRestaurant().getRestaurantId() == null
                || !restaurantRepository.existsById(dish.getRestaurant().getRestaurantId())) {
            return null;
        }
        return dishRepository.save(dish);
    }

    public Optional<Dish> updateDish(Integer id, Dish updated) {
        return dishRepository.findById(id).map(existing -> {
            existing.setName(updated.getName());
            existing.setDescription(updated.getDescription());
            existing.setPrice(updated.getPrice());
            existing.setIsVeg(updated.getIsVeg());
            if (updated.getCategory() != null) existing.setCategory(updated.getCategory());
            return dishRepository.save(existing);
        });
    }

    public boolean deleteDish(Integer id) {
        if (!dishRepository.existsById(id)) {
            return false;
        }
        dishRepository.deleteById(id);
        return true;
    }
}
