package com.madurai.dishreview.repository;

import com.madurai.dishreview.entity.ImageEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface ImageRepository extends JpaRepository<ImageEntity, Integer> {
    List<ImageEntity> findByEntityTypeAndEntityId(String entityType, Integer entityId);
}
