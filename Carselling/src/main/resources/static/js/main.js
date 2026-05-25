// CarSelling Website JavaScript

// DOM Content Loaded
document.addEventListener('DOMContentLoaded', function() {
    // Initialize tooltips
    var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
    var tooltipList = tooltipTriggerList.map(function (tooltipTriggerEl) {
        return new bootstrap.Tooltip(tooltipTriggerEl);
    });

    // Initialize popovers
    var popoverTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="popover"]'));
    var popoverList = popoverTriggerList.map(function (popoverTriggerEl) {
        return new bootstrap.Popover(popoverTriggerEl);
    });

    // Auto-hide alerts after 5 seconds
    setTimeout(function() {
        var alerts = document.querySelectorAll('.alert');
        alerts.forEach(function(alert) {
            var bsAlert = new bootstrap.Alert(alert);
            bsAlert.close();
        });
    }, 5000);

    // Form validation
    var forms = document.querySelectorAll('.needs-validation');
    Array.prototype.slice.call(forms).forEach(function(form) {
        form.addEventListener('submit', function(event) {
            if (!form.checkValidity()) {
                event.preventDefault();
                event.stopPropagation();
            }
            form.classList.add('was-validated');
        }, false);
    });

    // Search form enhancements
    initializeSearchForm();
    
    // Car image gallery
    initializeImageGallery();
    
    // Dynamic model loading
    initializeModelLoading();
    
    // Price formatting
    initializePriceFormatting();
    
    // Confirmation dialogs
    initializeConfirmationDialogs();
});

// Search Form Functions
function initializeSearchForm() {
    const searchForm = document.querySelector('#searchForm');
    if (searchForm) {
        // Auto-submit on make change if model is empty
        const makeSelect = document.querySelector('#make');
        const modelInput = document.querySelector('#model');
        
        if (makeSelect && modelInput) {
            makeSelect.addEventListener('change', function() {
                if (modelInput.value === '') {
                    // Load models for selected make
                    loadModels(this.value);
                }
            });
        }
    }
}

// Load models based on make selection
function loadModels(make) {
    const modelSelect = document.querySelector('#model');
    if (!modelSelect || !make) return;

    // Show loading state
    modelSelect.innerHTML = '<option value="">Loading models...</option>';
    modelSelect.disabled = true;

    fetch(`/cars/models/${make}`)
        .then(response => response.json())
        .then(models => {
            modelSelect.innerHTML = '<option value="">All models</option>';
            models.forEach(model => {
                const option = document.createElement('option');
                option.value = model;
                option.textContent = model;
                modelSelect.appendChild(option);
            });
            modelSelect.disabled = false;
        })
        .catch(error => {
            console.error('Error loading models:', error);
            modelSelect.innerHTML = '<option value="">Error loading models</option>';
            modelSelect.disabled = false;
        });
}

// Image Gallery Functions
function initializeImageGallery() {
    const galleryImages = document.querySelectorAll('.gallery-image');
    const mainImage = document.querySelector('#mainCarImage');
    
    if (galleryImages.length > 0 && mainImage) {
        galleryImages.forEach(function(img) {
            img.addEventListener('click', function() {
                mainImage.src = this.src;
                mainImage.alt = this.alt;
                
                // Update active state
                galleryImages.forEach(function(i) {
                    i.classList.remove('active');
                });
                this.classList.add('active');
            });
        });
    }
}

// Price Formatting
function initializePriceFormatting() {
    const priceInputs = document.querySelectorAll('input[type="number"][id*="price"]');
    
    priceInputs.forEach(function(input) {
        input.addEventListener('input', function() {
            // Format price display
            const value = parseFloat(this.value);
            if (!isNaN(value) && value >= 0) {
                this.value = value.toFixed(2);
            }
        });
    });
}

// Confirmation Dialogs
function initializeConfirmationDialogs() {
    const deleteButtons = document.querySelectorAll('.btn-delete');
    
    deleteButtons.forEach(function(button) {
        button.addEventListener('click', function(e) {
            const message = this.getAttribute('data-confirm-message') || 'Are you sure you want to delete this item?';
            if (!confirm(message)) {
                e.preventDefault();
                return false;
            }
        });
    });
}

// Utility Functions
function formatPrice(price) {
    return new Intl.NumberFormat('en-US', {
        style: 'currency',
        currency: 'USD'
    }).format(price);
}

function formatMileage(mileage) {
    return new Intl.NumberFormat('en-US').format(mileage) + ' km';
}

function showToast(message, type = 'info') {
    // Create toast container if it doesn't exist
    let toastContainer = document.querySelector('.toast-container');
    if (!toastContainer) {
        toastContainer = document.createElement('div');
        toastContainer.className = 'toast-container position-fixed top-0 end-0 p-3';
        document.body.appendChild(toastContainer);
    }

    // Create toast element
    const toastId = 'toast-' + Date.now();
    const toastHtml = `
        <div id="${toastId}" class="toast" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="toast-header">
                <i class="fas fa-info-circle me-2"></i>
                <strong class="me-auto">Notification</strong>
                <small>Just now</small>
                <button type="button" class="btn-close" data-bs-dismiss="toast" aria-label="Close"></button>
            </div>
            <div class="toast-body">
                ${message}
            </div>
        </div>
    `;
    
    toastContainer.insertAdjacentHTML('beforeend', toastHtml);
    
    // Show toast
    const toastElement = document.getElementById(toastId);
    const toast = new bootstrap.Toast(toastElement);
    toast.show();
    
    // Remove toast after hidden
    toastElement.addEventListener('hidden.bs.toast', function() {
        this.remove();
    });
}

// AJAX Functions
function addToWishlist(carId) {
    fetch(`/wishlist/add/${carId}`, {
        method: 'POST',
        headers: {
            'X-Requested-With': 'XMLHttpRequest',
            'Content-Type': 'application/json'
        }
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            showToast('Car added to wishlist!', 'success');
            updateWishlistButton(carId, true);
        } else {
            showToast(data.message || 'Error adding to wishlist', 'error');
        }
    })
    .catch(error => {
        console.error('Error:', error);
        showToast('Error adding to wishlist', 'error');
    });
}

function removeFromWishlist(carId) {
    fetch(`/wishlist/remove/${carId}`, {
        method: 'POST',
        headers: {
            'X-Requested-With': 'XMLHttpRequest',
            'Content-Type': 'application/json'
        }
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            showToast('Car removed from wishlist!', 'success');
            updateWishlistButton(carId, false);
            
            // Remove from wishlist page if we're on it
            if (window.location.pathname === '/wishlist') {
                const carCard = document.querySelector(`[data-car-id="${carId}"]`);
                if (carCard) {
                    carCard.remove();
                }
            }
        } else {
            showToast(data.message || 'Error removing from wishlist', 'error');
        }
    })
    .catch(error => {
        console.error('Error:', error);
        showToast('Error removing from wishlist', 'error');
    });
}

function updateWishlistButton(carId, isInWishlist) {
    const button = document.querySelector(`[data-car-id="${carId}"] .wishlist-btn`);
    if (button) {
        if (isInWishlist) {
            button.innerHTML = '<i class="fas fa-heart"></i> In Wishlist';
            button.classList.remove('btn-outline-danger');
            button.classList.add('btn-danger');
        } else {
            button.innerHTML = '<i class="fas fa-heart"></i> Add to Wishlist';
            button.classList.remove('btn-danger');
            button.classList.add('btn-outline-danger');
        }
    }
}

// Search and Filter Functions
function debounce(func, wait) {
    let timeout;
    return function executedFunction(...args) {
        const later = () => {
            clearTimeout(timeout);
            func(...args);
        };
        clearTimeout(timeout);
        timeout = setTimeout(later, wait);
    };
}

const debouncedSearch = debounce(function(searchTerm) {
    // Implement debounced search functionality
    console.log('Searching for:', searchTerm);
}, 300);

// Form Validation Functions
function validateCarForm(form) {
    const price = parseFloat(form.price.value);
    const mileage = parseFloat(form.mileage.value);
    const year = parseInt(form.year.value);
    
    // Validate price
    if (isNaN(price) || price <= 0) {
        showToast('Please enter a valid price greater than 0', 'error');
        return false;
    }
    
    // Validate mileage
    if (isNaN(mileage) || mileage < 0) {
        showToast('Please enter a valid mileage (0 or greater)', 'error');
        return false;
    }
    
    // Validate year
    const currentYear = new Date().getFullYear();
    if (isNaN(year) || year < 1900 || year > currentYear + 1) {
        showToast(`Please enter a valid year between 1900 and ${currentYear + 1}`, 'error');
        return false;
    }
    
    return true;
}

// Image Upload Functions
function previewImage(input, previewElement) {
    if (input.files && input.files[0]) {
        const reader = new FileReader();
        reader.onload = function(e) {
            previewElement.src = e.target.result;
        };
        reader.readAsDataURL(input.files[0]);
    }
}

// Contact Form Functions
function showContactForm(carId) {
    // Create modal for contact form
    const modalHtml = `
        <div class="modal fade" id="contactModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">Contact Seller</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <form id="contactForm">
                            <div class="mb-3">
                                <label for="message" class="form-label">Message</label>
                                <textarea class="form-control" id="message" rows="4" required 
                                          placeholder="I'm interested in this car. Please provide more information."></textarea>
                            </div>
                            <div class="mb-3">
                                <label for="phone" class="form-label">Phone Number (optional)</label>
                                <input type="tel" class="form-control" id="phone" placeholder="Your phone number">
                            </div>
                        </form>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="button" class="btn btn-primary" onclick="sendContactMessage(${carId})">Send Message</button>
                    </div>
                </div>
            </div>
        </div>
    `;
    
    document.body.insertAdjacentHTML('beforeend', modalHtml);
    const modal = new bootstrap.Modal(document.getElementById('contactModal'));
    modal.show();
    
    // Remove modal from DOM after hidden
    document.getElementById('contactModal').addEventListener('hidden.bs.modal', function() {
        this.remove();
    });
}

function sendContactMessage(carId) {
    const message = document.getElementById('message').value;
    const phone = document.getElementById('phone').value;
    
    if (!message.trim()) {
        showToast('Please enter a message', 'error');
        return;
    }
    
    // Send message via AJAX
    fetch(`/cars/${carId}/contact`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
            'X-Requested-With': 'XMLHttpRequest'
        },
        body: JSON.stringify({
            message: message,
            phone: phone
        })
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            showToast('Message sent successfully!', 'success');
            bootstrap.Modal.getInstance(document.getElementById('contactModal')).hide();
        } else {
            showToast(data.message || 'Error sending message', 'error');
        }
    })
    .catch(error => {
        console.error('Error:', error);
        showToast('Error sending message', 'error');
    });
}

// Initialize everything when DOM is ready
document.addEventListener('DOMContentLoaded', function() {
    // Add event listeners for wishlist buttons
    document.querySelectorAll('.wishlist-btn').forEach(button => {
        button.addEventListener('click', function() {
            const carId = this.getAttribute('data-car-id');
            const isInWishlist = this.classList.contains('btn-danger');
            
            if (isInWishlist) {
                removeFromWishlist(carId);
            } else {
                addToWishlist(carId);
            }
        });
    });
    
    // Add event listeners for contact buttons
    document.querySelectorAll('.contact-btn').forEach(button => {
        button.addEventListener('click', function() {
            const carId = this.getAttribute('data-car-id');
            showContactForm(carId);
        });
    });
});
