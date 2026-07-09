package com.madurai.dishreview.controller;

import com.madurai.dishreview.entity.Dish;
import com.madurai.dishreview.service.DishService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/dishes")
@CrossOrigin(origins = "*")
public class DishController {

    @Autowired
    private DishService dishService;

    // GET /api/dishes                  -> all dishes
    // GET /api/dishes?veg=true          -> only veg dishes
    // GET /api/dishes?search=idli       -> dishes whose name contains "idli"
    //                                      (this is what powers dish-specific
    //                                      search on the frontend, e.g.
    //                                      searching "idli" surfaces every
    //                                      idli dish across all restaurants)
    @GetMapping
    public List<Dish> getAllDishes(
            @RequestParam(required = false) Boolean veg,
            @RequestParam(required = false) String search) {
        if (search != null && !search.isBlank()) return dishService.searchByName(search);
        if (veg != null) return dishService.getDishesByVegStatus(veg);
        return dishService.getAllDishes();
    }

    @GetMapping("/top-rated")
    public List<Dish> getTopRatedDishes() {
        return dishService.getTopRatedDishes();
    }

    @GetMapping("/restaurant/{restaurantId}")
    public List<Dish> getDishesByRestaurant(@PathVariable Integer restaurantId) {
        return dishService.getDishesByRestaurant(restaurantId);
    }

    @GetMapping("/{id}")
    public ResponseEntity<Dish> getDishById(@PathVariable Integer id) {
        return dishService.getDishById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // Body example:
    // { "name": "Ghee Roast", "price": 120.00, "isVeg": true,
    //   "restaurant": { "restaurantId": 1 }, "category": { "categoryId": 1 } }
    @PostMapping
    public ResponseEntity<?> createDish(@Valid @RequestBody Dish dish) {
        Dish saved = dishService.createDish(dish);
        if (saved == null) {
            return ResponseEntity.badRequest().body("A valid restaurant.restaurantId is required");
        }
        return ResponseEntity.status(HttpStatus.CREATED).body(saved);
    }

    @PutMapping("/{id}")
    public ResponseEntity<Dish> updateDish(@PathVariable Integer id, @RequestBody Dish updated) {
        return dishService.updateDish(id, updated)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteDish(@PathVariable Integer id) {
        if (!dishService.deleteDish(id)) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.noContent().build();
    }
}
