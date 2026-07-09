package com.madurai.dishreview.controller;

import com.madurai.dishreview.entity.ImageEntity;
import com.madurai.dishreview.service.ImageService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/images")
@CrossOrigin(origins = "*")
public class ImageController {

    @Autowired
    private ImageService imageService;

    @GetMapping("/restaurant/{restaurantId}")
    public List<ImageEntity> getRestaurantImages(@PathVariable Integer restaurantId) {
        return imageService.getRestaurantImages(restaurantId);
    }

    @GetMapping("/dish/{dishId}")
    public List<ImageEntity> getDishImages(@PathVariable Integer dishId) {
        return imageService.getDishImages(dishId);
    }

    @PostMapping
    public ResponseEntity<ImageEntity> addImage(@Valid @RequestBody ImageEntity image) {
        ImageEntity saved = imageService.addImage(image);
        return ResponseEntity.status(HttpStatus.CREATED).body(saved);
    }
}
