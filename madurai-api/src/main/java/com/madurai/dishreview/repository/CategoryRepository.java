package com.madurai.dishreview.repository;

import com.madurai.dishreview.entity.Category;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CategoryRepository extends JpaRepository<Category, Integer> {
}
