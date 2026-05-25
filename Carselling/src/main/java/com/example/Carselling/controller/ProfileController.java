package com.example.Carselling.controller;

import com.example.Carselling.dto.ProfileDto;
import com.example.Carselling.dto.UserDto;
import com.example.Carselling.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

@Controller
@RequiredArgsConstructor
public class ProfileController {
    
    private final UserService userService;
    
    @GetMapping("/profile")
    public String showProfile(Model model) {
        try {
            Authentication auth = SecurityContextHolder.getContext().getAuthentication();
            String username = auth.getName();
            
            var user = userService.findByUsername(username)
                    .orElseThrow(() -> new RuntimeException("User not found"));
            
            ProfileDto profileDto = new ProfileDto();
            profileDto.setId(user.getId());
            profileDto.setUsername(user.getUsername());
            profileDto.setEmail(user.getEmail());
            profileDto.setFullName(user.getFullName());
            profileDto.setRole(user.getRole().toString());
            profileDto.setEnabled(user.getEnabled());
            
            model.addAttribute("profileDto", profileDto);
            model.addAttribute("success", model.getAttribute("success"));
            model.addAttribute("error", model.getAttribute("error"));
            
        } catch (Exception e) {
            model.addAttribute("error", "Unable to load profile information");
        }
        
        return "profile/index";
    }
    
    @PostMapping("/profile")
    public String updateProfile(@Valid @ModelAttribute ProfileDto profileDto,
                               BindingResult bindingResult,
                               RedirectAttributes redirectAttributes,
                               Model model) {
        if (bindingResult.hasErrors()) {
            return "profile/index";
        }
        
        try {
            Authentication auth = SecurityContextHolder.getContext().getAuthentication();
            String currentUsername = auth.getName();
            
            var user = userService.findByUsername(currentUsername)
                    .orElseThrow(() -> new RuntimeException("User not found"));
            
            // Check if email is being changed and if it's already taken
            if (!user.getEmail().equals(profileDto.getEmail()) && 
                userService.existsByEmail(profileDto.getEmail())) {
                model.addAttribute("error", "Email is already in use by another user");
                return "profile/index";
            }
            
            // Convert ProfileDto to UserDto for service method
            UserDto userDto = new UserDto();
            userDto.setEmail(profileDto.getEmail());
            userDto.setFullName(profileDto.getFullName());
            
            userService.updateUser(user.getId(), userDto);
            redirectAttributes.addFlashAttribute("success", "Profile updated successfully!");
            
        } catch (RuntimeException e) {
            redirectAttributes.addFlashAttribute("error", e.getMessage());
        }
        
        return "redirect:/profile";
    }
    
    @GetMapping("/profile/change-password")
    public String showChangePasswordForm(Model model) {
        model.addAttribute("passwordForm", new PasswordChangeForm());
        return "profile/change-password";
    }
    
    @PostMapping("/profile/change-password")
    public String changePassword(@Valid @ModelAttribute PasswordChangeForm passwordForm,
                                BindingResult bindingResult,
                                RedirectAttributes redirectAttributes) {
        if (bindingResult.hasErrors()) {
            return "profile/change-password";
        }
        
        // Additional validation for password confirmation
        if (!passwordForm.getNewPassword().equals(passwordForm.getConfirmPassword())) {
            bindingResult.rejectValue("confirmPassword", "password.mismatch", 
                "New password and confirm password must match");
            return "profile/change-password";
        }
        
        try {
            Authentication auth = SecurityContextHolder.getContext().getAuthentication();
            String username = auth.getName();
            
            userService.changePassword(username, passwordForm.getCurrentPassword(), 
                                     passwordForm.getNewPassword());
            
            redirectAttributes.addFlashAttribute("success", "Password changed successfully!");
            
        } catch (RuntimeException e) {
            redirectAttributes.addFlashAttribute("error", e.getMessage());
        }
        
        return "redirect:/profile";
    }
    
    public static class PasswordChangeForm {
        
        @NotBlank(message = "Current password is required")
        private String currentPassword;
        
        @NotBlank(message = "New password is required")
        @Size(min = 6, message = "Password must be at least 6 characters long")
        private String newPassword;
        
        @NotBlank(message = "Confirm password is required")
        private String confirmPassword;
        
        // Getters and setters
        public String getCurrentPassword() { return currentPassword; }
        public void setCurrentPassword(String currentPassword) { this.currentPassword = currentPassword; }
        
        public String getNewPassword() { return newPassword; }
        public void setNewPassword(String newPassword) { this.newPassword = newPassword; }
        
        public String getConfirmPassword() { return confirmPassword; }
        public void setConfirmPassword(String confirmPassword) { this.confirmPassword = confirmPassword; }
    }
}
