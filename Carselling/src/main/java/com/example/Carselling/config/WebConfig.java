package com.example.Carselling.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.data.domain.Page;
import org.springframework.format.FormatterRegistry;
import org.springframework.web.servlet.config.annotation.ViewControllerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.math.BigDecimal;
import java.text.ParseException;
import java.util.Locale;

@Configuration
public class WebConfig implements WebMvcConfigurer {
    
    @Override
    public void addViewControllers(ViewControllerRegistry registry) {
        registry.addViewController("/login").setViewName("auth/login");
        registry.addViewController("/").setViewName("index");
    }
    
    @Override
    public void addFormatters(FormatterRegistry registry) {
        registry.addFormatter(new org.springframework.format.Formatter<BigDecimal>() {
            @Override
            public BigDecimal parse(String text, Locale locale) throws ParseException {
                if (text == null || text.trim().isEmpty()) {
                    return null;
                }
                try {
                    return new BigDecimal(text.replace(",", "").trim());
                } catch (NumberFormatException e) {
                    throw new ParseException("Invalid number format: " + text, 0);
                }
            }
            
            @Override
            public String print(BigDecimal object, Locale locale) {
                if (object == null) {
                    return "";
                }
                return object.toString();
            }
        });
    }
}
