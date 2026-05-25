package com.example.Carselling.dto;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class SearchDto {
    private String make;
    private String model;
    private Integer yearFrom;
    private Integer yearTo;
    private Double priceMin;
    private Double priceMax;
    private Integer mileageMax;
    private String fuelType;
    private String transmissionType;
    private String bodyType;
    private String sortBy = "createdAt";
    private String sortDirection = "desc";
    private int page = 0;
    private int size = 10;
}
