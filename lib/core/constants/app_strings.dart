abstract class AppStrings {
  // App
  static const String appName = 'CraveRush';
  static const String tagline = 'Crave it. Rush it.';

  // Auth
  static const String login = 'Login';
  static const String register = 'Register';
  static const String signOut = 'Sign Out';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String fullName = 'Full Name';
  static const String phone = 'Phone Number';
  static const String forgotPassword = 'Forgot Password?';
  static const String resetPassword = 'Reset Password';
  static const String signInWithGoogle = 'Continue with Google';
  static const String dontHaveAccount = "Don't have an account? ";
  static const String alreadyHaveAccount = 'Already have an account? ';
  static const String signUpNow = 'Sign up';
  static const String signInNow = 'Sign in';
  static const String passwordResetSent = 'Password reset email sent!';
  static const String authErrorInvalidEmail = 'Please enter a valid email address.';
  static const String authErrorWrongPassword = 'Incorrect password. Please try again.';
  static const String authErrorUserNotFound = 'No account found with this email.';
  static const String authErrorEmailInUse = 'An account already exists with this email.';
  static const String authErrorWeakPassword = 'Password must be at least 6 characters.';
  static const String authErrorGeneric = 'Authentication failed. Please try again.';
  static const String authErrorNetworkFailed = 'Network error. Check your connection.';

  // Validation
  static const String validationRequired = 'This field is required.';
  static const String validationEmailInvalid = 'Enter a valid email address.';
  static const String validationPasswordShort = 'Password must be at least 6 characters.';
  static const String validationPasswordMismatch = 'Passwords do not match.';
  static const String validationPhoneInvalid = 'Enter a valid phone number.';
  static const String validationNameShort = 'Name must be at least 2 characters.';

  // Home
  static const String home = 'Home';
  static const String search = 'Search';
  static const String orders = 'Orders';
  static const String profile = 'Profile';
  static const String topRated = 'Top Rated';
  static const String allRestaurants = 'All Restaurants';
  static const String deliverTo = 'Deliver to';
  static const String cityLabel = 'Dubai, UAE';
  static const String pullToRefresh = 'Pull to refresh';

  // Categories
  static const String categoryAll = 'All';
  static const String categoryPizza = 'Pizza';
  static const String categoryBurgers = 'Burgers';
  static const String categorySushi = 'Sushi';
  static const String categorySandwiches = 'Sandwiches';
  static const String categoryChicken = 'Chicken';
  static const String categoryDesserts = 'Desserts';
  static const String categoryDrinks = 'Drinks';

  // Restaurant
  static const String menuLabel = 'Menu';
  static const String ratingLabel = 'Rating';
  static const String reviewsLabel = 'Reviews';
  static const String deliveryTimeLabel = 'Delivery';
  static const String deliveryFeeLabel = 'Delivery Fee';
  static const String minimumOrderLabel = 'Min. Order';
  static const String openNow = 'Open';
  static const String closedNow = 'Closed';
  static const String freeDelivery = 'Free Delivery';
  static const String addToCart = 'Add to Cart';
  static const String quantity = 'Quantity';

  // Cart
  static const String cart = 'My Cart';
  static const String cartEmpty = 'Your cart is empty';
  static const String cartEmptySubtitle = 'Add items from a restaurant to get started.';
  static const String subtotal = 'Subtotal';
  static const String deliveryFee = 'Delivery Fee';
  static const String total = 'Total';
  static const String proceedToCheckout = 'Proceed to Checkout';
  static const String clearCart = 'Clear Cart';
  static const String cartClearTitle = 'Start new cart?';
  static const String cartClearMessage =
      'Your cart contains items from another restaurant. Clear it and add from this restaurant?';
  static const String cartClearConfirm = 'Yes, clear cart';
  static const String cartClearCancel = 'Cancel';
  static const String removeItem = 'Remove';

  // Checkout
  static const String checkout = 'Checkout';
  static const String deliveryAddress = 'Delivery Address';
  static const String addNewAddress = 'Add New Address';
  static const String savedAddresses = 'Saved Addresses';
  static const String paymentMethod = 'Payment Method';
  static const String cashOnDelivery = 'Cash on Delivery';
  static const String creditCard = 'Credit Card';
  static const String orderSummary = 'Order Summary';
  static const String placeOrder = 'Place Order';
  static const String addressLabel = 'Label (e.g. Home)';
  static const String streetAddress = 'Street Address';
  static const String city = 'City';
  static const String saveAddress = 'Save Address';

  // Order
  static const String orderPlaced = 'Order Placed!';
  static const String orderConfirmed = 'Confirmed';
  static const String orderPreparing = 'Preparing';
  static const String orderOutForDelivery = 'Out for Delivery';
  static const String orderDelivered = 'Delivered';
  static const String trackOrder = 'Track Order';
  static const String backToHome = 'Back to Home';
  static const String orderHistory = 'Order History';
  static const String orderTracking = 'Track Order';
  static const String noOrders = 'No orders yet';
  static const String noOrdersSubtitle = 'Your order history will appear here.';
  static const String reorder = 'Reorder';
  static const String orderSuccessMessage = 'Your order has been placed successfully!';
  static const String estimatedDelivery = 'Estimated Delivery';
  static const String orderId = 'Order ID';
  static const String items = 'items';

  // Search
  static const String searchHint = 'Search restaurants or dishes...';
  static const String searchResults = 'Results';
  static const String restaurantsSection = 'Restaurants';
  static const String dishesSection = 'Dishes';
  static const String noResults = 'No results found';
  static const String noResultsSubtitle = 'Try a different keyword.';

  // Profile
  static const String myProfile = 'My Profile';
  static const String editProfile = 'Edit Profile';
  static const String myOrders = 'My Orders';
  static const String myAddresses = 'Saved Addresses';
  static const String changePhoto = 'Change Photo';
  static const String saveChanges = 'Save Changes';
  static const String signOutConfirmTitle = 'Sign Out?';
  static const String signOutConfirmMessage = 'Are you sure you want to sign out?';
  static const String confirm = 'Confirm';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String edit = 'Edit';

  // Errors & States
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorNetwork = 'Network error. Check your connection.';
  static const String errorLoading = 'Failed to load data.';
  static const String retry = 'Retry';
  static const String loading = 'Loading...';
  static const String noData = 'No data available.';

  // Options
  static const String selectOption = 'Select an option';
  static const String required = 'Required';
  static const String optional = 'Optional';
  static const String extraCost = '+AED';
}

