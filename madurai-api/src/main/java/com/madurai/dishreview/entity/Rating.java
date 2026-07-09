package com.madurai.dishreview.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

// This table is maintained automatically by the MySQL trigger
// (trg_review_after_insert). We only ever READ from it in the
// API - never insert/update it manually, or you'll fight the trigger.
@Entity
@Table(name = "ratings")
public class Rating {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "rating_id")
    private Integer ratingId;

    @Column(name = "entity_type")
    private String entityType; // "restaurant" or "dish"

    @Column(name = "entity_id")
    private Integer entityId;

    @Column(name = "rating_1")
    private Integer rating1;
    @Column(name = "rating_2")
    private Integer rating2;
    @Column(name = "rating_3")
    private Integer rating3;
    @Column(name = "rating_4")
    private Integer rating4;
    @Column(name = "rating_5")
    private Integer rating5;

    @Column(name = "avg_rating")
    private BigDecimal avgRating;

    @Column(name = "total_ratings")
    private Integer totalRatings;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    public Integer getRatingId() { return ratingId; }
    public String getEntityType() { return entityType; }
    public Integer getEntityId() { return entityId; }
    public Integer getRating1() { return rating1; }
    public Integer getRating2() { return rating2; }
    public Integer getRating3() { return rating3; }
    public Integer getRating4() { return rating4; }
    public Integer getRating5() { return rating5; }
    public BigDecimal getAvgRating() { return avgRating; }
    public Integer getTotalRatings() { return totalRatings; }
    public LocalDateTime getUpdatedAt() { return updatedAt; }
}
