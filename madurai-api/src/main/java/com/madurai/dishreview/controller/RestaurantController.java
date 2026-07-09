package com.madurai.dishreview.controller;

import com.madurai.dishreview.entity.Restaurant;
import com.madurai.dishreview.service.RestaurantService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/restaurants")
@CrossOrigin(origins = "*")
public class RestaurantController {

    @Autowired
    private RestaurantService restaurantService;

    // GET /api/restaurants                -> all restaurants
    // GET /api/restaurants?area=KK%20Nagar -> filter by area
    // GET /api/restaurants?name=Mess       -> search by name
    @GetMapping
    public List<Restaurant> getAllRestaurants(
            @RequestParam(required = false) String area,
            @RequestParam(required = false) String name) {
        if (area != null) return restaurantService.searchByArea(area);
        if (name != null) return restaurantService.searchByName(name);
        return restaurantService.getAllRestaurants();
    }

    @GetMapping("/top-rated")
    public List<Restaurant> getTopRated() {
        return restaurantService.getTopRated();
    }

    @GetMapping("/category/{categoryId}")
    public List<Restaurant> getByCategory(@PathVariable Integer categoryId) {
        return restaurantService.getByCategory(categoryId);
    }

    @GetMapping("/{id}")
    public ResponseEntity<Restaurant> getRestaurantById(@PathVariable Integer id) {
        return restaurantService.getRestaurantById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping
    public ResponseEntity<Restaurant> createRestaurant(@Valid @RequestBody Restaurant restaurant) {
        Restaurant saved = restaurantService.createRestaurant(restaurant);
        return ResponseEntity.status(HttpStatus.CREATED).body(saved);
    }

    @PutMapping("/{id}")
    public ResponseEntity<Restaurant> updateRestaurant(@PathVariable Integer id, @RequestBody Restaurant updated) {
        return restaurantService.updateRestaurant(id, updated)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteRestaurant(@PathVariable Integer id) {
        if (!restaurantService.deleteRestaurant(id)) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.noContent().build();
    }
}
