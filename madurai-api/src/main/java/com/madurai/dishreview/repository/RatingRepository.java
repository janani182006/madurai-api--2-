package com.madurai.dishreview.repository;

import com.madurai.dishreview.entity.Rating;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface RatingRepository extends JpaRepository<Rating, Integer> {
    Optional<Rating> findByEntityTypeAndEntityId(String entityType, Integer entityId);
}
