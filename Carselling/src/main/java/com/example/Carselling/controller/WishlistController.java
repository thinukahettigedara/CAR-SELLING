package com.example.Carselling.controller;

import com.example.Carselling.entity.Wishlist;
import com.example.Carselling.service.CarService;
import com.example.Carselling.service.WishlistService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequiredArgsConstructor
public class WishlistController {
    
    private final WishlistService wishlistService;
    private final CarService carService;
    
    @GetMapping("/wishlist")
    public String showWishlist(Model model) {
        try {
            Authentication auth = SecurityContextHolder.getContext().getAuthentication();
            if (auth == null || !auth.isAuthenticated() || "anonymousUser".equals(auth.getPrincipal())) {
                model.addAttribute("cars", java.util.Collections.emptyList());
                return "wishlist/index";
            }
            
            var wishlists = wishlistService.getUserWishlist(auth.getName());
            
            var carDtos = wishlists.stream()
                    .map(wishlist -> {
                        try {
                            return carService.convertToDto(wishlist.getCar());
                        } catch (Exception e) {
                            return null;
                        }
                    })
                    .filter(java.util.Objects::nonNull)
                    .toList();
            
            model.addAttribute("cars", carDtos);
        } catch (Exception e) {
            // If there's any issue with the database, show empty results
            model.addAttribute("cars", java.util.Collections.emptyList());
            model.addAttribute("error", "Unable to load wishlist");
        }
        return "wishlist/index";
    }
    
    @PostMapping("/wishlist/add/{carId}")
    public String addToWishlist(@PathVariable Long carId, RedirectAttributes redirectAttributes) {
        try {
            Authentication auth = SecurityContextHolder.getContext().getAuthentication();
            wishlistService.addToWishlist(carId, auth.getName());
            redirectAttributes.addFlashAttribute("success", "Car added to wishlist!");
        } catch (RuntimeException e) {
            redirectAttributes.addFlashAttribute("error", e.getMessage());
        }
        
        return "redirect:/cars";
    }
    
    @PostMapping("/wishlist/remove/{carId}")
    public String removeFromWishlist(@PathVariable Long carId, RedirectAttributes redirectAttributes) {
        try {
            Authentication auth = SecurityContextHolder.getContext().getAuthentication();
            wishlistService.removeFromWishlist(carId, auth.getName());
            redirectAttributes.addFlashAttribute("success", "Car removed from wishlist!");
        } catch (RuntimeException e) {
            redirectAttributes.addFlashAttribute("error", e.getMessage());
        }
        
        return "redirect:/wishlist";
    }
}
