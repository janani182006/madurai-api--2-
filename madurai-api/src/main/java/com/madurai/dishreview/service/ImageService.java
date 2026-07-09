package com.madurai.dishreview.service;

import com.madurai.dishreview.entity.ImageEntity;
import com.madurai.dishreview.repository.ImageRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class ImageService {

    @Autowired
    private ImageRepository imageRepository;

    public List<ImageEntity> getRestaurantImages(Integer restaurantId) {
        return imageRepository.findByEntityTypeAndEntityId("restaurant", restaurantId);
    }

    public List<ImageEntity> getDishImages(Integer dishId) {
        return imageRepository.findByEntityTypeAndEntityId("dish", dishId);
    }

    public ImageEntity addImage(ImageEntity image) {
        return imageRepository.save(image);
    }
}
