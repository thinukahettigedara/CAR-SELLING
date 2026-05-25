package com.example.Carselling.repository;

import com.example.Carselling.entity.Car;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CarRepository extends JpaRepository<Car, Long> {
    Page<Car> findByAvailableTrue(Pageable pageable);
    
    @Query("SELECT c FROM Car c WHERE c.available = true AND " +
           "(:make IS NULL OR LOWER(c.make) LIKE LOWER(CONCAT('%', :make, '%'))) AND " +
           "(:model IS NULL OR LOWER(c.model) LIKE LOWER(CONCAT('%', :model, '%'))) AND " +
           "(:yearFrom IS NULL OR c.year >= :yearFrom) AND " +
           "(:yearTo IS NULL OR c.year <= :yearTo) AND " +
           "(:priceMin IS NULL OR c.price >= :priceMin) AND " +
           "(:priceMax IS NULL OR c.price <= :priceMax) AND " +
           "(:mileageMax IS NULL OR c.mileage <= :mileageMax) AND " +
           "(:fuelType IS NULL OR c.fuelType = :fuelType) AND " +
           "(:transmissionType IS NULL OR c.transmissionType = :transmissionType) AND " +
           "(:bodyType IS NULL OR c.bodyType = :bodyType)")
    Page<Car> searchCars(@Param("make") String make,
                        @Param("model") String model,
                        @Param("yearFrom") Integer yearFrom,
                        @Param("yearTo") Integer yearTo,
                        @Param("priceMin") Double priceMin,
                        @Param("priceMax") Double priceMax,
                        @Param("mileageMax") Integer mileageMax,
                        @Param("fuelType") String fuelType,
                        @Param("transmissionType") String transmissionType,
                        @Param("bodyType") String bodyType,
                        Pageable pageable);
    
    List<Car> findBySellerId(Long sellerId);
    Optional<Car> findByIdAndAvailableTrue(Long id);
    
    @Query("SELECT DISTINCT c.make FROM Car c WHERE c.available = true")
    List<String> findDistinctMakes();
    
    @Query("SELECT DISTINCT c.model FROM Car c WHERE c.available = true AND c.make = :make")
    List<String> findDistinctModelsByMake(@Param("make") String make);
}
