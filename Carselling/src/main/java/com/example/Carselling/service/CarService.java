package com.example.Carselling.service;

import com.example.Carselling.dto.CarDto;
import com.example.Carselling.dto.SearchDto;
import com.example.Carselling.entity.Car;
import com.example.Carselling.entity.User;
import com.example.Carselling.repository.CarRepository;
import com.example.Carselling.repository.WishlistRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional
public class CarService {
    
    private final CarRepository carRepository;
    private final UserService userService;
    private final WishlistRepository wishlistRepository;
    
    public Car createCar(CarDto carDto, String username) {
        User seller = userService.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found"));
        
        Car car = new Car();
        updateCarFromDto(car, carDto);
        car.setSeller(seller);
        car.setAvailable(true);
        
        // Assign a sample image if no image URL is provided
        if (car.getImageUrl() == null || car.getImageUrl().trim().isEmpty()) {
            String[] sampleImages = {
                "/images/sample-car-1.jpg",
                "/images/sample-car-2.jpg", 
                "/images/sample-car-3.jpg",
                "/images/sample-car-4.jpg"
            };
            // Randomly select a sample image
            int randomIndex = (int) (Math.random() * sampleImages.length);
            car.setImageUrl(sampleImages[randomIndex]);
        }
        
        return carRepository.save(car);
    }
    
    public Car updateCar(Long id, CarDto carDto, String username) {
        Car car = carRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Car not found"));
        
        if (!car.getSeller().getUsername().equals(username)) {
            throw new RuntimeException("You can only update your own cars");
        }
        
        updateCarFromDto(car, carDto);
        return carRepository.save(car);
    }
    
    public void deleteCar(Long id, String username) {
        Car car = carRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Car not found"));
        
        if (!car.getSeller().getUsername().equals(username)) {
            throw new RuntimeException("You can only delete your own cars");
        }
        
        // First remove all wishlist entries for this car
        wishlistRepository.deleteByCarId(id);
        
        // Then delete the car
        carRepository.deleteById(id);
    }
    
    public Optional<Car> findById(Long id) {
        return carRepository.findById(id);
    }
    
    public Optional<Car> findAvailableCarById(Long id) {
        return carRepository.findByIdAndAvailableTrue(id);
    }
    
    public Page<Car> getAllAvailableCars(int page, int size, String sortBy, String sortDirection) {
        Sort.Direction direction = sortDirection.equalsIgnoreCase("desc") ? 
            Sort.Direction.DESC : Sort.Direction.ASC;
        Pageable pageable = PageRequest.of(page, size, Sort.by(direction, sortBy));
        return carRepository.findByAvailableTrue(pageable);
    }
    
    public Page<Car> searchCars(SearchDto searchDto) {
        Sort.Direction direction = searchDto.getSortDirection().equalsIgnoreCase("desc") ? 
            Sort.Direction.DESC : Sort.Direction.ASC;
        Pageable pageable = PageRequest.of(searchDto.getPage(), searchDto.getSize(), 
            Sort.by(direction, searchDto.getSortBy()));
        
        return carRepository.searchCars(
            searchDto.getMake(),
            searchDto.getModel(),
            searchDto.getYearFrom(),
            searchDto.getYearTo(),
            searchDto.getPriceMin(),
            searchDto.getPriceMax(),
            searchDto.getMileageMax(),
            searchDto.getFuelType(),
            searchDto.getTransmissionType(),
            searchDto.getBodyType(),
            pageable
        );
    }
    
    public List<Car> findCarsBySeller(String username) {
        User seller = userService.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found"));
        return carRepository.findBySellerId(seller.getId());
    }
    
    public List<String> getAllMakes() {
        return carRepository.findDistinctMakes();
    }
    
    public List<String> getModelsByMake(String make) {
        return carRepository.findDistinctModelsByMake(make);
    }
    
    public CarDto convertToDto(Car car) {
        CarDto dto = new CarDto();
        dto.setId(car.getId());
        dto.setMake(car.getMake());
        dto.setModel(car.getModel());
        dto.setYear(car.getYear());
        dto.setPrice(car.getPrice());
        dto.setDescription(car.getDescription());
        dto.setMileage(car.getMileage());
        dto.setFuelType(car.getFuelType());
        dto.setTransmissionType(car.getTransmissionType());
        dto.setBodyType(car.getBodyType());
        dto.setEngineSize(car.getEngineSize());
        dto.setColor(car.getColor());
        dto.setVinNumber(car.getVinNumber());
        dto.setAvailable(car.getAvailable());
        dto.setImageUrl(car.getImageUrl());
        dto.setSellerId(car.getSeller().getId());
        dto.setSellerName(car.getSeller().getUsername());
        return dto;
    }
    
    public List<CarDto> convertToDtoList(List<Car> cars) {
        return cars.stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }
    
    private void updateCarFromDto(Car car, CarDto dto) {
        car.setMake(dto.getMake());
        car.setModel(dto.getModel());
        car.setYear(dto.getYear());
        car.setPrice(dto.getPrice());
        car.setDescription(dto.getDescription());
        car.setMileage(dto.getMileage());
        car.setFuelType(dto.getFuelType());
        car.setTransmissionType(dto.getTransmissionType());
        car.setBodyType(dto.getBodyType());
        car.setEngineSize(dto.getEngineSize());
        car.setColor(dto.getColor());
        car.setVinNumber(dto.getVinNumber());
        car.setAvailable(dto.getAvailable() != null ? dto.getAvailable() : true);
        car.setImageUrl(dto.getImageUrl());
    }
}
