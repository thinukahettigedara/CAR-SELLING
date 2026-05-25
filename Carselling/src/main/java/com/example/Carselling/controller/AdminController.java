package com.example.Carselling.controller;

import com.example.Carselling.dto.CarDto;
import com.example.Carselling.dto.UserDto;
import com.example.Carselling.repository.CarRepository;
import com.example.Carselling.repository.WishlistRepository;
import com.example.Carselling.service.CarService;
import com.example.Carselling.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequiredArgsConstructor
@RequestMapping("/admin")
public class AdminController {
    
    private final UserService userService;
    private final CarService carService;
    private final CarRepository carRepository;
    private final WishlistRepository wishlistRepository;
    
    @GetMapping("/dashboard")
    public String dashboard(Model model) {
        try {
            long totalUsers = userService.findAll().size();
            long totalCars = carService.getAllAvailableCars(0, Integer.MAX_VALUE, "createdAt", "desc")
                    .getTotalElements();
            
            model.addAttribute("totalUsers", totalUsers);
            model.addAttribute("totalCars", totalCars);
        } catch (Exception e) {
            // If there's any issue with the database, show zeros
            model.addAttribute("totalUsers", 0);
            model.addAttribute("totalCars", 0);
            model.addAttribute("error", "Unable to load dashboard statistics");
        }
        return "admin/dashboard";
    }
    
    @GetMapping("/users")
    public String listUsers(@RequestParam(defaultValue = "0") int page,
                           @RequestParam(defaultValue = "10") int size,
                           Model model) {
        
        try {
            var users = userService.findAll();
            int start = page * size;
            int end = Math.min(start + size, users.size());
            var pageUsers = users.subList(start, end);
            
            model.addAttribute("users", pageUsers);
            model.addAttribute("currentPage", page);
            model.addAttribute("totalPages", (int) Math.ceil((double) users.size() / size));
            model.addAttribute("totalUsers", users.size());
        } catch (Exception e) {
            // If there's any issue with the database, show empty results
            model.addAttribute("users", java.util.Collections.emptyList());
            model.addAttribute("currentPage", 0);
            model.addAttribute("totalPages", 0);
            model.addAttribute("totalUsers", 0);
            model.addAttribute("error", "Unable to load users");
        }
        return "admin/users";
    }
    
    @GetMapping("/users/{id}/toggle")
    public String toggleUserStatus(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        try {
            var user = userService.findById(id)
                    .orElseThrow(() -> new RuntimeException("User not found"));
            
            user.setEnabled(!user.getEnabled());
            userService.updateUser(id, new UserDto());
            
            String status = user.getEnabled() ? "enabled" : "disabled";
            redirectAttributes.addFlashAttribute("success", "User " + status + " successfully!");
        } catch (RuntimeException e) {
            redirectAttributes.addFlashAttribute("error", e.getMessage());
        }
        
        return "redirect:/admin/users";
    }
    
    @GetMapping("/users/{id}/delete")
    public String deleteUser(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        try {
            userService.deleteUser(id);
            redirectAttributes.addFlashAttribute("success", "User deleted successfully!");
        } catch (RuntimeException e) {
            redirectAttributes.addFlashAttribute("error", e.getMessage());
        }
        
        return "redirect:/admin/users";
    }
    
    @GetMapping("/cars")
    public String listCars(@RequestParam(defaultValue = "0") int page,
                          @RequestParam(defaultValue = "10") int size,
                          Model model) {
        
        try {
            Page<CarDto> cars = carService.getAllAvailableCars(page, size, "createdAt", "desc")
                    .map(carService::convertToDto);
            
            model.addAttribute("cars", cars);
        } catch (Exception e) {
            // If there's any issue with the database, show empty results
            model.addAttribute("cars", org.springframework.data.domain.Page.empty());
            model.addAttribute("error", "Unable to load cars");
        }
        return "admin/cars";
    }
    
    @PostMapping("/cars/{id}/toggle")
    public String toggleCarStatus(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        try {
            var car = carService.findById(id)
                    .orElseThrow(() -> new RuntimeException("Car not found"));
            
            car.setAvailable(!car.getAvailable());
            redirectAttributes.addFlashAttribute("success", 
                "Car " + (car.getAvailable() ? "listed" : "unlisted") + " successfully!");
        } catch (RuntimeException e) {
            redirectAttributes.addFlashAttribute("error", e.getMessage());
        }
        
        return "redirect:/admin/cars";
    }
    
    @PostMapping("/cars/{id}/delete")
    public String deleteCar(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        try {
            // Admin can delete any car, so we need to bypass the ownership check
            var car = carService.findById(id)
                    .orElseThrow(() -> new RuntimeException("Car not found"));
            
            // First remove all wishlist entries for this car
            wishlistRepository.deleteByCarId(id);
            
            // Then delete the car
            carRepository.deleteById(id);
            
            redirectAttributes.addFlashAttribute("success", "Car deleted successfully!");
        } catch (RuntimeException e) {
            redirectAttributes.addFlashAttribute("error", e.getMessage());
        }
        
        return "redirect:/admin/cars";
    }
}
