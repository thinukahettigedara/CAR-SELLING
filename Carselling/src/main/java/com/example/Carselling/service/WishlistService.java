package com.example.Carselling.service;

import com.example.Carselling.entity.Wishlist;
import com.example.Carselling.repository.WishlistRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Transactional
public class WishlistService {
    
    private final WishlistRepository wishlistRepository;
    private final CarService carService;
    private final UserService userService;
    
    public Wishlist addToWishlist(Long carId, String username) {
        if (!carService.findAvailableCarById(carId).isPresent()) {
            throw new RuntimeException("Car not found or not available");
        }
        
        var user = userService.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found"));
        
        if (wishlistRepository.existsByUserIdAndCarId(user.getId(), carId)) {
            throw new RuntimeException("Car already in wishlist");
        }
        
        Wishlist wishlist = new Wishlist();
        wishlist.setUser(user);
        wishlist.setCar(carService.findById(carId).get());
        
        return wishlistRepository.save(wishlist);
    }
    
    public void removeFromWishlist(Long carId, String username) {
        var user = userService.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found"));
        
        if (!wishlistRepository.existsByUserIdAndCarId(user.getId(), carId)) {
            throw new RuntimeException("Car not in wishlist");
        }
        
        wishlistRepository.deleteByUserIdAndCarId(user.getId(), carId);
    }
    
    public List<Wishlist> getUserWishlist(String username) {
        var user = userService.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found"));
        
        return wishlistRepository.findByUserId(user.getId());
    }
    
    public boolean isInWishlist(Long carId, String username) {
        var user = userService.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found"));
        
        return wishlistRepository.existsByUserIdAndCarId(user.getId(), carId);
    }
}
