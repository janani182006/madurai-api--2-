package com.madurai.dishreview.service;

import com.madurai.dishreview.entity.Restaurant;
import com.madurai.dishreview.repository.RestaurantRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class RestaurantService {

    @Autowired
    private RestaurantRepository restaurantRepository;

    public List<Restaurant> getAllRestaurants() {
        return restaurantRepository.findAll();
    }

    public List<Restaurant> searchByName(String name) {
        return restaurantRepository.findByNameContainingIgnoreCase(name);
    }

    public List<Restaurant> searchByArea(String area) {
        return restaurantRepository.findByAreaContainingIgnoreCase(area);
    }

    public List<Restaurant> getTopRated() {
        return restaurantRepository.findAllByOrderByAvgRatingDesc();
    }

    public List<Restaurant> getByCategory(Integer categoryId) {
        return restaurantRepository.findByCategory_CategoryId(categoryId);
    }

    public Optional<Restaurant> getRestaurantById(Integer id) {
        return restaurantRepository.findById(id);
    }

    public Restaurant createRestaurant(Restaurant restaurant) {
        return restaurantRepository.save(restaurant);
    }

    public Optional<Restaurant> updateRestaurant(Integer id, Restaurant updated) {
        return restaurantRepository.findById(id).map(existing -> {
            existing.setName(updated.getName());
            existing.setArea(updated.getArea());
            existing.setAddress(updated.getAddress());
            existing.setPhone(updated.getPhone());
            existing.setPriceRange(updated.getPriceRange());
            existing.setIsVegOnly(updated.getIsVegOnly());
            existing.setOpeningHours(updated.getOpeningHours());
            existing.setCategory(updated.getCategory());
            return restaurantRepository.save(existing);
        });
    }

    public boolean deleteRestaurant(Integer id) {
        if (!restaurantRepository.existsById(id)) {
            return false;
        }
        restaurantRepository.deleteById(id);
        return true;
    }
}
