# EatAtHome (Home Food India) - Complete API & Data Documentation

This document provides a comprehensive end-to-end reference for all APIs consumed by the **EatAtHome / Home Food India** Flutter application. It details every endpoint, HTTP method, request payload, response data model, and an in-depth breakdown of which response fields are actively consumed in the UI/controllers versus unused fields in the model.

---

## 1. Architecture & Global Configurations

* **Base URL**: `https://eatathome.in/app/api/` (configured in [`lib/core/config/app_config.dart`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/config/app_config.dart))
* **Cashfree PG URL**:
  * Development / UAT Sandbox: `https://sandbox.cashfree.com/pg/orders`
  * Production: `https://api.cashfree.com/pg/orders`
* **Google Distance Matrix URL**: `https://maps.googleapis.com/maps/api/distancematrix/json`
* **Network Client**: Dio (`_dio`) with 45s connect timeout and 35s receive timeout.
* **Global Headers & Interceptor**:
  * Authorization: `Bearer <token>` automatically attached if `storageService.getUserToken()` exists (except for Cashfree requests).
  * `Content-Type: application/json` or `multipart/form-data` (FormData).

---

## 2. Module 1: Authentication & User Profile

### 2.1 Send Login OTP
* **Endpoint**: `POST /v2/login`
* **Method**: `POST` (FormData)
* **Payload**:
  ```json
  {
    "phone": "+919876543210",
    "device_token": "<FCM_DEVICE_TOKEN>"
  }
  ```
* **Response**:
  ```json
  {
    "success": true,
    "message": "OTP sent successfully",
    "data": { ... }
  }
  ```
* **Fields Used in App**: `success`, `message`.

---

### 2.2 Verify Login OTP
* **Endpoint**: `POST /v2/verify-login`
* **Method**: `POST` (FormData)
* **Payload**:
  ```json
  {
    "phone": "+919876543210",
    "code": "1234"
  }
  ```
* **Response Model**: [`OtpResponse`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/otp_model.dart)
* **Model vs Used Fields Comparison**:
  | Response Field | In Model | Used in App? | Where & How Used |
  | :--- | :---: | :---: | :--- |
  | `success` | Yes | **Yes** | Validates successful login flow |
  | `message` | Yes | **Yes** | Displayed in error toasts/snackbars |
  | `data.id` | Yes | **Yes** | Saved to local storage via `storageService.saveUserId()` |
  | `data.api_token` | Yes | **Yes** | Saved to local storage via `storageService.saveUserToken()` |
  | `data.name` | Yes | **Yes** | Saved in profile cache `storageService.saveUserProfile()` |
  | `data.email` | Yes | **Yes** | Saved in profile cache `storageService.saveUserProfile()` |
  | `data.custom_fields.phone.value` | Yes | **Yes** | Saved in profile cache (`user_mobile_number`) |
  | `data.custom_fields.address.value` | Yes | **Yes** | Saved in profile cache (`user_address`) |
  | `data.device_token` | Yes | No | Unused in UI (handled on login payload) |
  | `data.media` | Yes | No | Unused in OTP verification step |
  | `data.created_at` / `updated_at` | Yes | No | Unused in client app |

---

### 2.3 Resend Verification OTP
* **Endpoint**: `POST /v2/resend-verification-code`
* **Method**: `POST` (FormData)
* **Payload**:
  ```json
  {
    "phone": "+919876543210"
  }
  ```
* **Response**: `{"success": true, "message": "OTP resent successfully"}`
* **Fields Used in App**: `success`, `message`.

---

### 2.4 Register New User
* **Endpoint**: `POST /v2/register`
* **Method**: `POST` (FormData)
* **Payload**:
  ```json
  {
    "phone": "+919876543210",
    "device_token": "<FCM_DEVICE_TOKEN>",
    "referral_code": "REF123" // Optional
  }
  ```
* **Response**: `{"success": true, "message": "OTP sent"}`
* **Fields Used in App**: `success`, `message`.

---

### 2.5 Verify Registration OTP
* **Endpoint**: `POST /v2/verify-code`
* **Method**: `POST` (FormData)
* **Payload**:
  ```json
  {
    "phone": "+919876543210",
    "code": "1234",
    "type": "Registration"
  }
  ```
* **Response Model**: [`OtpResponse`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/otp_model.dart)
* **Fields Used in App**: `data.api_token`, `data.id`, `data.name`, `data.email`, `data.custom_fields.phone.value`, `data.custom_fields.address.value`. Navigates user to `InitialProfileScreen`.

---

### 2.6 Get User Profile
* **Endpoint**: `GET /profile`
* **Method**: `GET`
* **Query Parameters**: `api_token=<API_TOKEN>`
* **Response Model**: [`ProfileResponse` / `ProfileData`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/profile_model.dart)
* **Model vs Used Fields Comparison**:
  | Response Field | In Model | Used in App? | Where & How Used |
  | :--- | :---: | :---: | :--- |
  | `data.id` | Yes | **Yes** | User identity & API calls |
  | `data.name` | Yes | **Yes** | Displayed in Profile screen, Drawer, Order tracking |
  | `data.email` | Yes | **Yes** | Displayed in Profile Screen |
  | `data.custom_fields.phone.value` | Yes | **Yes** | Displayed in Profile Screen & Drawer |
  | `data.custom_fields.address.value`| Yes | **Yes** | Displayed in Profile Screen & default address forms |
  | `data.custom_fields.bio.value` | Yes | **Yes** | Displayed in profile bio text field |
  | `data.media[0].url` / `thumb` | Yes | **Yes** | User avatar image in profile screen & drawer |
  | `data.latitude` / `longitude` | Yes | **Yes** | Fallback user coordinate location |
  | `data.country` | Yes | **Yes** | Country code detection (`IN` / `SA`) |
  | `data.is_profile_complete` | Yes | **Yes** | Checks whether to show profile completion screen |
  | `data.bank_name`, `bank_customer_name`, `bank_account_id`, `bank_ifsc` | Yes | No | Backend/Cook fields, unused in Customer UI |
  | `data.stripe_id`, `braintree_id`, `paypal_email` | Yes | No | Unused payment fields in India build |
  | `data.card_brand`, `card_last_four` | Yes | No | Unused in customer app |

---

### 2.7 Update Profile
* **Endpoint**: `POST /profile/update`
* **Method**: `POST` (FormData / Multipart)
* **Payload**:
  ```json
  {
    "api_token": "<API_TOKEN>",
    "name": "John Doe",
    "phone": "9876543210",
    "email": "john@example.com",
    "address": "123 Street",
    "bio": "Food lover",
    "is_profile_complete": 1,
    "latitude": 13.0827,
    "longitude": 80.2707,
    "country": "IN",
    "avatar": "<File_Binary>" // Optional image file
  }
  ```
* **Response**: `{"success": true, "data": { ... }, "message": "Profile updated"}`
* **Fields Used in App**: Updates `StorageService` user profile cache and refreshes UI.

---

### 2.8 Logout
* **Endpoint**: `GET /logout`
* **Method**: `GET`
* **Payload (Body / Query)**: `{"api_token": "<API_TOKEN>"}`
* **Response**: `{"success": true, "message": "Logged out"}`
* **Action in App**: Clears local token, user ID, kitchen ID, and profile cache; redirects to login.

---

### 2.9 Delete Account
* **Endpoint**: `GET /delete-account`
* **Method**: `GET`
* **Payload (Body)**: `{"email": "<USER_EMAIL>"}`
* **Response**: `{"success": true, "message": "Account deletion scheduled"}`
* **Action in App**: Clears user session and navigates out.

---

## 3. Module 2: Delivery Addresses & Location

### 3.1 Get Delivery Addresses
* **Endpoint**: `GET /delivery_addresses`
* **Method**: `GET`
* **Query Parameters**: `user_id=<USER_ID>`
* **Response Model**: [`Addressmodel` / `Datum`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/address_model.dart)
* **Model vs Used Fields Comparison**:
  | Response Field | In Model | Used in App? | Where & How Used |
  | :--- | :---: | :---: | :--- |
  | `data[].id` | Yes | **Yes** | Selected address ID for cart and order creation |
  | `data[].description` | Yes | **Yes** | Complete formatted address shown in address selection |
  | `data[].address` | Yes | **Yes** | Street/Landmark detail |
  | `data[].flat_number` | Yes | **Yes** | House/Flat/Door number |
  | `data[].address_type` | Yes | **Yes** | Address label ("Home", "Work", "Other") |
  | `data[].latitude` | Yes | **Yes** | Used for kitchen distance calculations & maps |
  | `data[].longitude` | Yes | **Yes** | Used for kitchen distance calculations & maps |
  | `data[].is_default` | Yes | **Yes** | Auto-selects default delivery destination |
  | `data[].name` | Yes | **Yes** | Recipient contact name |
  | `data[].address_conact` | Yes | **Yes** | Recipient phone number for delivery |
  | `data[].user_id` | Yes | No | Unused (already queried by logged in user) |
  | `data[].created_at`, `updated_at`, `custom_fields` | Yes | No | Unused metadata |

---

### 3.2 Add Delivery Address
* **Endpoint**: `POST /delivery_addresses`
* **Method**: `POST` (JSON)
* **Payload**:
  ```json
  {
    "description": "Anna Nagar, Chennai, Tamil Nadu",
    "address": "2nd Avenue",
    "flat_number": "Flat 4B",
    "latitude": 13.0850,
    "longitude": 80.2100,
    "is_default": true,
    "user_id": 123,
    "address_type": "Home",
    "name": "John Doe",
    "address_conact": "9876543210"
  }
  ```
* **Response Model**: `address_model.Datum`

---

### 3.3 Update Delivery Address
* **Endpoint**: `PUT /delivery_addresses/{addressId}`
* **Method**: `PUT` (JSON)
* **Payload**: Same schema as Add Delivery Address.
* **Response Model**: `address_model.Datum`

---

### 3.4 Google Distance Matrix
* **Endpoint**: `GET https://maps.googleapis.com/maps/api/distancematrix/json`
* **Query Parameters**: `origins=<lat,lng>&destinations=<lat,lng>&key=<API_KEY>&units=metric`
* **Response Fields Used**: `rows[0].elements[0].distance.value` (converted to kilometers).

---

## 4. Module 3: App Configuration & Settings

### 4.1 Get Version
* **Endpoint**: `GET /version`
* **Method**: `GET`
* **Response Fields Used**: `version`, `build_number`, `force_update`.

### 4.2 Get App Settings
* **Endpoint**: `GET /settings`
* **Method**: `GET`
* **Response Model**: [`SettingsModel`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/settings_model.dart)
* **Model vs Used Fields Comparison**:
  | Response Field | In Model | Used in App? | Where & How Used |
  | :--- | :---: | :---: | :--- |
  | `app_name` | Yes | **Yes** | Fallback app title |
  | `default_currency` | Yes | **Yes** | Currency symbol formatting (`₹` or `SAR`) |
  | `currency_right` | Yes | **Yes** | Currency position (prefix vs suffix) |
  | `enable_version` | Yes | **Yes** | Controls version update banner |
  | `google_maps_key` | Yes | **Yes** | Google map initialization fallback |
  | `mobile_language` | Yes | **Yes** | Default language configuration |
  | `theme_contrast_color` | Yes | No | Handled by static app theme colors |

---

## 5. Module 4: Home, Kitchens, Banners & Food Discovery

### 5.1 Get Kitchens (Home Screen)
* **Endpoint**: `GET /kitchens`
* **Method**: `GET`
* **Query Parameters**:
  ```
  with=active,popular&main_content=true&limit=8&trending=week&kitchenType=2&kitchenList=true
  &myLat=13.0827&myLon=80.2707&areaLat=13.0827&areaLon=80.2707
  &is_veg_all_resturants=0&is_veg_resturant=0&popularKitchenType=2&enjoy=1
  ```
* **Response Model**: [`GetHome`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/home_model.dart)
* **Model vs Used Fields Comparison**:
  | Response Field | In Model | Used in App? | Where & How Used |
  | :--- | :---: | :---: | :--- |
  | `banner` / `banner_image_url` | Yes | **Yes** | Home screen promotional header banner |
  | `nearby_text` | Yes | **Yes** | Headline for nearby kitchens |
  | `popular.data[]` | Yes | **Yes** | List of popular home kitchens |
  | `exclusive.data[]` | Yes | **Yes** | List of exclusive kitchens |
  | `trending` | Yes | No | Unused in currently active UI |
  | **RestaurantElement Fields**: | | | |
  | `id` | Yes | **Yes** | Kitchen ID for navigation & details |
  | `name` | Yes | **Yes** | Kitchen name displayed on card |
  | `description` | Yes | **Yes** | Kitchen short bio / chef info |
  | `address` | Yes | **Yes** | Kitchen address / location |
  | `latitude`, `longitude` | Yes | **Yes** | Distance calculation |
  | `is_open` | Yes | **Yes** | Kitchen open/closed status badge |
  | `is_veg` | Yes | **Yes** | Pure veg indicator tag |
  | `rate` | Yes | **Yes** | Star rating |
  | `custom_rate` | Yes | **Yes** | Number of reviews count |
  | `prepration_time` | Yes | **Yes** | Estimated prep time (e.g., "30-45 mins") |
  | `media[0].url` | Yes | **Yes** | Kitchen banner image |
  | `foods[]` | Yes | **Yes** | Showcase food items listed under kitchen card |
  | `foods[].id`, `name`, `price`, `media` | Yes | **Yes** | Food item preview card |

---

### 5.2 Get Offers / Promotional Banners
* **Endpoint**: `GET /offers`
* **Method**: `GET`
* **Response Model**: [`Offers` / `Datum`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/offers_model.dart)
* **Fields Used in App**: `data[].media[0].url` (displayed in top image carousel slider).

---

### 5.3 Kitchen Listing (Paginated)
* **Endpoint**: `GET /restaurants`
* **Method**: `GET`
* **Query Parameters**: `kitchenList=true`
* **Response Model**: [`KitchenList` / `Datum`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/kitchenList_model.dart)
* **Fields Used in App**: `id`, `name`, `description`, `address`, `is_open`, `is_veg`, `rate`, `custom_rate`, `media[0].url`.

---

### 5.4 Kitchen Details
* **Endpoint**: `GET /restaurants/{kitchenId}`
* **Method**: `GET`
* **Query Parameters**: `myLat=<LAT>&myLong=<LON>&areaLat=<LAT>&areaLong=<LON>&with=users&enjoy=<1|2>`
* **Response Model**: [`KitchenDetail` / `Data`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/kitchen_detail_model.dart)
* **Model vs Used Fields Comparison**:
  | Response Field | In Model | Used in App? | Where & How Used |
  | :--- | :---: | :---: | :--- |
  | `data.id` | Yes | **Yes** | Kitchen ID |
  | `data.name` | Yes | **Yes** | Kitchen title in header |
  | `data.description` | Yes | **Yes** | About kitchen description |
  | `data.address` | Yes | **Yes** | Kitchen address |
  | `data.is_open` | Yes | **Yes** | Availability banner & order button enabled/disabled |
  | `data.rate`, `custom_rate` | Yes | **Yes** | Rating and review count |
  | `data.prepration_time` | Yes | **Yes** | Average cooking time |
  | `data.restaurant_distance` | Yes | **Yes** | Distance badge (e.g. "3.2 km") |
  | `data.average_price` | Yes | **Yes** | Cost for two (e.g. "₹250 for two") |
  | `data.category_format[]` | Yes | **Yes** | Category tabs (e.g., Breakfast, Lunch, Dinner, Snacks) |
  | `data.media[0].url` | Yes | **Yes** | Kitchen cover photo |
  | `data.admin_commission`, `default_tax` | Yes | No | Backend calculation values (handled by Cart API) |

---

### 5.5 Foods by Category
* **Endpoint**: `GET /kitchens/{kitchenId}`
* **Method**: `GET`
* **Query Parameters**:
  ```
  with=foods&date=2026-11-17&category=<CATEGORY_ID>&limit=100&offset=0&is_veg=<0|1>&enjoy=<1|2>
  ```
* **Response Model**: [`KitchenDetailfromCategory` / `The9`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/kitchen_detailBy_category.dart)
* **Model vs Used Fields Comparison**:
  | Response Field | In Model | Used in App? | Where & How Used |
  | :--- | :---: | :---: | :--- |
  | `foods[].id` | Yes | **Yes** | Food ID used for adding to cart & favorites |
  | `foods[].name` | Yes | **Yes** | Food item title |
  | `foods[].price` | Yes | **Yes** | Selling price |
  | `foods[].discount_price` | Yes | **Yes** | Strikethrough original price if discounted |
  | `foods[].description` | Yes | **Yes** | Item description |
  | `foods[].is_veg` | Yes | **Yes** | Green veg / red non-veg badge |
  | `foods[].is_available` | Yes | **Yes** | Out-of-stock badge & Add button disable |
  | `foods[].media[0].url` | Yes | **Yes** | Food item photo |
  | `foods[].ingredients` | Yes | **Yes** | Ingredients breakdown popup |
  | `foods[].package_items_count` | Yes | No | Unused |
  | `foods[].weight`, `unit` | Yes | No | Unused |

---

### 5.6 Search Kitchens & Foods
* **Endpoint**: `GET /kitchen-search`
* **Method**: `GET`
* **Query Parameters**: `search=<KEYWORD>&myLat=<LAT>&myLon=<LON>&enjoy=<1|2>`
* **Response Model**: [`Search` / `Data`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/search_model.dart)
* **Fields Used in App**:
  * `kitchens[]`: `id`, `name`, `address`, `media[0].url`, `rate`, `prepration_time`, `is_open`.
  * `foods{category}[]`: `id`, `name`, `price`, `description`, `media[0].url`, `is_veg`, `is_available`, `restaurant_id`.

---

## 6. Module 5: Favorites

### 6.1 Toggle Kitchen Favorite
* **Endpoint**: `GET /favorites`
* **Query Parameters**: `restaurant_id=<RESTAURANT_ID>&user_id=<USER_ID>`
* **Response**: `{"success": true}`

### 6.2 Add Food to Favorites
* **Endpoint**: `POST /favorites/add-food-favorite`
* **Method**: `POST` (FormData)
* **Payload**: `{"food_id": 101, "user_id": 123}`
* **Response**: `{"success": true}`

### 6.3 Get Favorite Kitchens
* **Endpoint**: `GET /favorites`
* **Response Model**: [`FavouiteKitchen` / `Datum`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/favourite_kitchen_model.dart)
* **Fields Used in App**: `id`, `restaurant_id`, `name`, `description`, `image`, `min_price`, `max_price`, `favorite_id`.

### 6.4 Get Favorite Foods
* **Endpoint**: `GET /favorites/food-favorite`
* **Response Model**: [`FavouiteFood` / `Datum`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/favourite_food_model.dart)
* **Fields Used in App**: `id`, `food_id`, `restaurant_id`, `kitchen_id`, `name`, `description`, `image`, `favorite_id`.

### 6.5 Delete Favorite
* **Endpoint**: `DELETE /favorites/{favoriteId}`
* **Response**: `{"success": true}`

---

## 7. Module 6: Cart & Coupons

### 7.1 Add Item to Cart
* **Endpoint**: `POST /carts`
* **Method**: `POST` (JSON)
* **Payload**:
  ```json
  {
    "food_id": 101,
    "user_id": 123,
    "quantity": 1,
    "food_category_type": "Lunch",
    "day_duration": "1",
    "enjoy": "1", // 1 = Order Now, 2 = Pre Order
    "category_id": 5,
    "extras": []
  }
  ```
* **Response**: `{"success": true, "message": "Item added to cart"}`

---

### 7.2 Get Cart Details
* **Endpoint**: `GET /carts`
* **Method**: `GET`
* **Query Parameters**:
  ```
  api_token=<API_TOKEN>&with=food;food.restaurant;food.media;extras
  &search=user_id:<USER_ID>&searchFields=user_id:=&delivery_address_id=<ADDRESS_ID>
  ```
* **Response Model**: [`Cart` / `Data`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/cart_model.dart)
* **Model vs Used Fields Comparison**:
  | Response Field | In Model | Used in App? | Where & How Used |
  | :--- | :---: | :---: | :--- |
  | `data.items[]` | Yes | **Yes** | List of cart line items |
  | `data.items[].id` | Yes | **Yes** | Cart row ID (for update & delete) |
  | `data.items[].quantity` | Yes | **Yes** | Stepper counter (+ / -) |
  | `data.items[].food.id` | Yes | **Yes** | Food ID reference |
  | `data.items[].food.name` | Yes | **Yes** | Food item name |
  | `data.items[].food.price` | Yes | **Yes** | Unit price |
  | `data.items[].food.media[0].url` | Yes | **Yes** | Food thumbnail |
  | `data.items[].food.restaurant.id` | Yes | **Yes** | Kitchen ID for coupon validation |
  | `data.items[].food.restaurant.name`| Yes | **Yes** | Kitchen header card in cart |
  | `data.items[].food.restaurant.is_open` | Yes | **Yes** | Kitchen open status check |
  | `data.items[].food.restaurant.kitchen_charge` | Yes | **Yes** | Packaging / kitchen fee |
  | `data.items[].food.restaurant.default_tax` | Yes | **Yes** | Tax percentage calculation |
  | `data.delivery_address_text` | Yes | **Yes** | Active delivery address display |
  | `data.address_type` | Yes | **Yes** | Address type badge (Home/Work) |
  | `data.delivery_distance` | Yes | **Yes** | Distance badge |
  | `data.porter_delivery_charge` | Yes | **Yes** | Live delivery partner fee |
  | `data.delivery_charge` | Yes | **Yes** | Delivery fee fallback |
  | `data.coupon.coupon_amount` | Yes | **Yes** | Coupon discount deduction in bill |
  | `data.coupon.coupon_code` | Yes | **Yes** | Applied coupon tag |
  | `data.delivery_slots[]` | Yes | **Yes** | Time slot dropdown for pre-orders |
  | `data.average_preparation_time` | Yes | **Yes** | Cooking preparation timer |
  | `data.reward_summary` | Yes | **Yes** | Loyalty points balance & discount rate |
  | `data.items[].custom_fields` | Yes | No | Unused |

---

### 7.3 Update Cart Item Quantity
* **Endpoint**: `PUT /carts/{cartId}`
* **Method**: `PUT` (JSON)
* **Payload**: `{"quantity": 2}`
* **Response**: `{"success": true}`

### 7.4 Clear Cart
* **Endpoint**: `GET /carts/remove-all`
* **Response**: `{"success": true}`

### 7.5 Get Kitchen Coupons
* **Endpoint**: `GET /coupons`
* **Query Parameters**: `kitchen_id=<KITCHEN_ID>`
* **Response Model**: [`Coupon` / `Datum`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/couponList_model.dart)
* **Fields Used in App**: `id`, `code`, `discount`, `discount_type`, `description`, `expires_at`, `min_order_amount`.

### 7.6 Apply Coupon Code
* **Endpoint**: `POST /apply-coupon`
* **Method**: `POST` (FormData)
* **Payload**: `{"kitchen_id": "12", "coupon_code": "WELCOME50"}`
* **Response**: `{"success": true, "message": "Coupon applied successfully"}`

### 7.7 Remove Coupon
* **Endpoint**: `POST /remove-coupon`
* **Method**: `POST`
* **Response**: `{"success": true, "message": "Coupon removed"}`

---

## 8. Module 7: Wallet & Reward Points

### 8.1 Get Wallet & Rewards Summary
* **Endpoint**: `GET /user/wallet-rewards`
* **Method**: `GET`
* **Headers**: `Authorization: Bearer <TOKEN>`
* **Response Model**: [`WalletRewards`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/wallet_rewards_model.dart)
* **Model vs Used Fields Comparison**:
  | Response Field | In Model | Used in App? | Where & How Used |
  | :--- | :---: | :---: | :--- |
  | `reward_points` | Yes | **Yes** | Displayed in Drawer, Profile, & Cart Rewards Card |
  | `points_value_inr` | Yes | **Yes** | Equivalent rupee cash value |
  | `point_to_inr_rate` | Yes | **Yes** | Conversion multiplier |
  | `is_system_enabled` | Yes | **Yes** | Toggles rewards section visibility |
  | `min_order_to_redeem` | Yes | **Yes** | Minimum cart value check before redeem |
  | `max_points_per_order`| Yes | **Yes** | Limits maximum points usable per transaction |
  | `referral_code` | Yes | **Yes** | Displayed in "Refer & Earn" tile |
  | `referral_url` | Yes | **Yes** | Native share intent text |
  | `total_friends_referred` | Yes | **Yes** | Referral counter |
  | `recent_transactions[]` | Yes | **Yes** | Transaction history ledger (credit/debit) |

---

### 8.2 Apply Reward Points to Cart
* **Endpoint**: `POST /carts/apply-reward-points`
* **Method**: `POST` (JSON)
* **Payload**: `{"points": 50}` (Optional; if omitted, backend applies max eligible points)
* **Response**: `{"success": true, "message": "Points applied"}`

### 8.3 Remove Reward Points from Cart
* **Endpoint**: `POST /carts/remove-reward-points`
* **Method**: `POST`
* **Response**: `{"success": true, "message": "Points removed"}`

---

## 9. Module 8: Orders & Payment Processing

### 9.1 Create Order
* **Endpoint**: `POST /orders`
* **Method**: `POST` (JSON)
* **Payload**:
  ```json
  {
    "user_id": 123,
    "order_status_id": 1,
    "tax": 15.0,
    "delivery_fee": 40.0,
    "kitchen_charge": 20.0,
    "delivery_address_id": 858,
    "delivery_address": "Flat 4B, 2nd Avenue",
    "delivery_slot": "1:30 PM to 2:00 PM",
    "food_orders": [
      {
        "food_id": 101,
        "quantity": 2,
        "price": 200.0,
        "extras": []
      }
    ],
    "hint": "Please avoid spicy ingredients",
    "payment": {
      "method": "Cashfree",
      "status": "Waiting for Client"
    }
  }
  ```
* **Response**:
  ```json
  {
    "success": true,
    "data": {
      "id": 1054,
      "order_id": 1054,
      "custom_payment_id": "ORD_1054_171000",
      "total": 475.0
    },
    "message": "Order created successfully"
  }
  ```
* **Fields Used in App**: `data.id`, `data.custom_payment_id`, `data.total`.

---

### 9.2 Create Cashfree PG Session
* **Endpoint**: `POST https://api.cashfree.com/pg/orders` (or Sandbox)
* **Headers**:
  ```
  x-client-id: <CASHFREE_APP_ID>
  x-client-secret: <CASHFREE_SECRET_KEY>
  x-api-version: 2023-08-01
  ```
* **Payload**:
  ```json
  {
    "order_id": "ORD_1054_171000",
    "order_amount": 475.00,
    "order_currency": "INR",
    "customer_details": {
      "customer_id": "123",
      "customer_name": "John Doe",
      "customer_phone": "9876543210",
      "customer_email": "john@example.com"
    },
    "order_meta": {
      "return_url": "https://eatathome.in/payment-callback"
    }
  }
  ```
* **Response**:
  ```json
  {
    "payment_session_id": "session_abc123xyz...",
    "order_id": "ORD_1054_171000",
    "order_status": "ACTIVE"
  }
  ```
* **Fields Used in App**: `payment_session_id` (passed into Cashfree Drop Checkout SDK).

---

### 9.3 Update Order Payment
* **Endpoint**: `POST /orders-update-payment`
* **Method**: `POST` (FormData)
* **Payload**:
  ```json
  {
    "id": "1054",
    "payment_id": "ORD_1054_171000",
    "method": "Cashfree"
  }
  ```
* **Response**: `{"success": true, "message": "Payment updated"}`
* **Action in App**: Marks order paid, triggers `removeAllCartItems()`, shows Success dialog.

---

### 9.4 Get User Orders List (History)
* **Endpoint**: `GET /orders`
* **Method**: `GET`
* **Query Parameters**:
  ```
  api_token=<API_TOKEN>&with=user;foodOrders;foodOrders.food;foodOrders.extras;orderStatus;payment
  &search=user.id:<USER_ID>&searchFields=user.id:=&orderBy=id&sortedBy=desc&delivery_dinein=1&limit=6&offset=0
  ```
* **Response Model**: [`Orderlist` / `Datum`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/orderlist_model.dart)
* **Model vs Used Fields Comparison**:
  | Response Field | In Model | Used in App? | Where & How Used |
  | :--- | :---: | :---: | :--- |
  | `data[].id` | Yes | **Yes** | Order ID reference |
  | `data[].total` | Yes | **Yes** | Total bill amount |
  | `data[].order_status.status` | Yes | **Yes** | Order progress (Placed, Preparing, Delivered) |
  | `data[].order_status_id` | Yes | **Yes** | Status ID mapping for progress stepper |
  | `data[].payment.status` | Yes | **Yes** | "Paid", "Pending", or "Failed" |
  | `data[].food_orders[]` | Yes | **Yes** | List of items ordered |
  | `data[].food_orders[].food.name` | Yes | **Yes** | Item names |
  | `data[].food_orders[].quantity` | Yes | **Yes** | Item quantities |
  | `data[].created_at` | Yes | **Yes** | Order placed date and time |
  | `data[].restaurant_id` | Yes | **Yes** | Re-order kitchen reference |
  | `data[].refund_id`, `cf_refund_id` | Yes | **Yes** | Refund status badge if cancelled |

---

### 9.5 Get Order Details
* **Endpoint**: `GET /orders/{orderId}`
* **Method**: `GET`
* **Query Parameters**:
  ```
  api_token=<API_TOKEN>&with=user;foodOrders;foodOrders.food;foodOrders.extras;orderStatus;deliveryAddress;payment
  ```
* **Response Model**: [`OrderDetail` / `Data`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/order_detail_model.dart)
* **Fields Used in App**:
  * Bill Breakdown: `tax_amount`, `kitchen_charge_amount`, `sub_total`, `delivery_fee`, `coupon_amount`, `total`.
  * Status Tracking: `order_status_id`, `order_status.status`, `order_status_track` (timeline milestones).
  * Delivery Info: `delivery_address_text`, `delivery_slot`, `hint` (cooking instructions).
  * Food Items: `food_orders[].food.name`, `price`, `quantity`, `extras`.

---

### 9.6 Get Current (Active) Orders
* **Endpoint**: `GET /current-orders`
* **Method**: `GET`
* **Response Model**: [`CurrentOrderStatus` / `Datum`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/currentOrders_model.dart)
* **Fields Used in App**: `id`, `restaurant_id`, `total`, `order_status_id`, `order_status_track`, `delivery_address_text`. Used to show persistent active order tracking banner on Home screen.

---

### 9.7 Order Statuses Streaming & List
* **Endpoints**:
  * One-time: `GET /api/order_statuses?api_token=<TOKEN>`
  * Live Stream: `GET /order_statuses?api_token=<TOKEN>`
* **Response Model**: [`OrderStatus` / `Datum`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/ordersStatus_model.dart)
* **Fields Used in App**: `id`, `status`, `priority`.

---

## 10. Module 9: Meal Subscriptions

### 10.1 Get Subscription Plans
* **Endpoint**: `GET /plan`
* **Method**: `GET`
* **Response Model**: [`SubscriptionList` / `PlanType`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/subscriptionList_model.dart)
* **Fields Used in App**:
  * `data.banner`: Subscription header graphic.
  * `data.plan_type[]`:
    * `Plan_id`: Plan identifier (Standard vs Premium).
    * `plan_name`: "Breakfast", "Lunch", "Dinner", or "All Meal Combo".
    * `description`: Plan details / inclusions.
    * `price`: Base price per meal.
    * `duration_days`: Plan length.
    * `is_enabled`: Whether plan can be selected.

---

### 10.2 Get Subscription Meal Details
* **Endpoint**: `GET /subscriptionmeal/{planId}`
* **Method**: `GET`
* **Response Model**: [`SubscriptionDetail` / `Data`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/subscriptionDetail_model.dart)
* **Model vs Used Fields Comparison**:
  | Response Field | In Model | Used in App? | Where & How Used |
  | :--- | :---: | :---: | :--- |
  | `data.meals[]` | Yes | **Yes** | Meal selection cards |
  | `data.meals[].id` | Yes | **Yes** | Meal ID |
  | `data.meals[].name` | Yes | **Yes** | "Breakfast", "Lunch", "Dinner" |
  | `data.meals[].price` | Yes | **Yes** | Meal price |
  | `data.meals[].image` | Yes | **Yes** | Meal graphic |
  | `data.duration_options[]` | Yes | **Yes** | 3-Day, 7-Day, or 30-Day duration chips |
  | `data.duration_options[].label` | Yes | **Yes** | Display title (e.g., "7 Days") |
  | `data.duration_options[].min_days` | Yes | **Yes** | Duration calculation limit |
  | `data.duration_options[].max_days` | Yes | **Yes** | Calendar selection range limit |
  | `data.duration_options[].required_weekdays` | Yes | **Yes** | Weekend exclusion logic |

---

### 10.3 Create Meal Subscription
* **Endpoint**: `POST /meal-subscriptions`
* **Method**: `POST` (JSON)
* **Payload**:
  ```json
  {
    "user_id": 123,
    "plan_id": 2,
    "address_id": 858,
    "latitude": 13.0850,
    "longitude": 80.2100,
    "breakfast_quantity": 1,
    "lunch_quantity": 2,
    "dinner_quantity": 0,
    "duration_option_id": 3,
    "start_date": "2026-11-20",
    "end_date": "2026-12-19",
    "total_amount": 4200.0,
    "delivery_fee": 300.0,
    "taxes": 150.0,
    "payment_status": "Pending",
    "is_exclude_saturday_sunday": "1",
    "added_instruction": "Less spicy please"
  }
  ```
* **Response Model**: [`SubscriptionCreateResponse`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/subscriptionCreate_model.dart)
* **Fields Used in App**: `success`, `message`.

---

### 10.4 Get Pending Subscription
* **Endpoint**: `GET /subscription/pending/{userId}`
* **Method**: `GET`
* **Response Model**: [`SubscriptionPendingResponse` / `SubscriptionPendingData`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/subscriptionPending_model.dart)
* **Fields Used in App**:
  * Loads active subscription draft in `subscription_cart.dart`:
  * `id`, `plan_id`, `order_id`, `breakfast_quantity`, `lunch_quantity`, `dinner_quantity`, `duration_option_id`, `start_date`, `end_date`, `total_amount`, `delivery_fee`, `taxes`, `added_instruction`, `is_exclude_saturday_sunday`.

---

### 10.5 Create Subscription Order
* **Endpoint**: `POST /subscriptionorder/create-order`
* **Method**: `POST` (JSON)
* **Payload**:
  ```json
  {
    "user_id": 123,
    "subscription_id": 45,
    "total_amount": 4650.0,
    "payment_method": "Cashfree"
  }
  ```
* **Response**: `{"success": true, "order_id": "SUB_ORD_45_981", "data": { ... }}`
* **Fields Used in App**: `order_id` (used to generate Cashfree session and initiate payment).

---

### 10.6 Update Subscription Payment
* **Endpoint**: `POST /subscriptionorder/update-payment`
* **Method**: `POST` (JSON)
* **Payload**:
  ```json
  {
    "order_id": "SUB_ORD_45_981",
    "payment_id": "CF_PAY_881923",
    "status": "PAID"
  }
  ```
* **Response**: `{"success": true}`
* **Action in App**: Navigates to Subscription Order Success screen.

---

### 10.7 Get User's Subscription Orders
* **Endpoint**: `GET /subscriptionorder/my-orders/{userId}`
* **Method**: `GET`
* **Response Model**: [`SubscriptionMyOrdersResponse` / `SubscriptionMyOrderData`](file:///Volumes/bioera/source_code_ind_ksa/EatAtHome_User/lib/core/data/models/subscriptionMyOrders_model.dart)
* **Fields Used in App**:
  * `id`: Subscription order ID.
  * `plan_id`: Meal plan reference.
  * `order_id`: Custom order string.
  * `meal_type` / quantities (`breakfast_quantity`, `lunch_quantity`, `dinner_quantity`).
  * `start_date` / `end_date`: Active subscription dates.
  * `total_amount`: Total bill paid.
  * `payment_status`: "PAID" badge.
  * `is_exclude_saturday_sunday`: Weekend delivery tag.
  * `added_instruction`: Chef note.

---

## 11. Master API & Data Consumption Summary Matrix

| # | Feature / Action | HTTP Method | Endpoint URL | Request Format | Response Model | Key Fields Consumed in App |
| :-: | :--- | :-: | :--- | :--- | :--- | :--- |
| **1** | Login OTP Request | `POST` | `/v2/login` | FormData | Map | `success`, `message` |
| **2** | Verify Login OTP | `POST` | `/v2/verify-login` | FormData | `OtpResponse` | `data.api_token`, `data.id`, `name`, `custom_fields` |
| **3** | Resend OTP | `POST` | `/v2/resend-verification-code` | FormData | Map | `success`, `message` |
| **4** | Register User | `POST` | `/v2/register` | FormData | Map | `success`, `message` |
| **5** | Verify Register OTP | `POST` | `/v2/verify-code` | FormData | `OtpResponse` | `data.api_token`, `data.id`, `name`, `custom_fields` |
| **6** | Get Profile | `GET` | `/profile` | Query Param | `ProfileResponse` | `name`, `email`, `phone`, `avatar`, `address`, `bio` |
| **7** | Update Profile | `POST` | `/profile/update` | FormData / MultiPart | Map | `name`, `email`, `address`, `bio`, `avatar` |
| **8** | Logout | `GET` | `/logout` | Body / Query | Map | `success` (clears storage) |
| **9** | Delete Account | `GET` | `/delete-account` | Body | Map | `success`, `message` |
| **10** | App Version | `GET` | `/version` | None | Map | `version`, `build_number`, `force_update` |
| **11** | App Settings | `GET` | `/settings` | None | `SettingsModel` | `default_currency`, `currency_right`, `google_maps_key` |
| **12** | Get Addresses | `GET` | `/delivery_addresses` | Query Param | `Addressmodel` | `id`, `description`, `flat_number`, `lat`, `lng`, `is_default` |
| **13** | Add Address | `POST` | `/delivery_addresses` | JSON | `address_model.Datum`| `id`, `description`, `lat`, `lng`, `address_type` |
| **14** | Update Address | `PUT` | `/delivery_addresses/{id}`| JSON | `address_model.Datum`| `id`, `description`, `lat`, `lng`, `address_type` |
| **15** | Google Distance | `GET` | Distance Matrix API | Query Params | JSON Map | `rows.elements.distance.value` |
| **16** | Home Kitchens | `GET` | `/kitchens` | Query Params | `GetHome` | `banner`, `popular.data[]`, `exclusive.data[]` |
| **17** | Promotional Offers | `GET` | `/offers` | None | `Offers` | `data[].media[0].url` |
| **18** | Kitchen List | `GET` | `/restaurants` | Query Params | `KitchenList` | `id`, `name`, `rate`, `prepration_time`, `media` |
| **19** | Kitchen Details | `GET` | `/restaurants/{id}` | Query Params | `KitchenDetail` | `name`, `address`, `distance`, `category_format` |
| **20** | Foods by Category | `GET` | `/kitchens/{id}` | Query Params | `KitchenDetailfromCategory` | `id`, `name`, `price`, `is_veg`, `is_available`, `media` |
| **21** | Search | `GET` | `/kitchen-search` | Query Params | `Search` | `kitchens[]`, `foods{category}[]` |
| **22** | Favorite Kitchen | `GET` | `/favorites` | Query Params | Map | `success` |
| **23** | Favorite Food | `POST` | `/favorites/add-food-favorite` | FormData | Map | `success` |
| **24** | Get Fav Kitchens | `GET` | `/favorites` | Query Params | `FavouiteKitchen` | `restaurant_id`, `name`, `image`, `min_price` |
| **25** | Get Fav Foods | `GET` | `/favorites/food-favorite` | None | `FavouiteFood` | `food_id`, `name`, `image`, `currency` |
| **26** | Remove Favorite | `DELETE`| `/favorites/{id}` | None | Map | `success` |
| **27** | Add to Cart | `POST` | `/carts` | JSON | Map | `success`, `message` |
| **28** | Get Cart | `GET` | `/carts` | Query Params | `Cart` | `items[]`, `porter_delivery_charge`, `slots`, `coupon` |
| **29** | Update Cart Item | `PUT` | `/carts/{id}` | JSON | Map | `success` |
| **30** | Clear Cart | `GET` | `/carts/remove-all` | None | Map | `success` |
| **31** | Kitchen Coupons | `GET` | `/coupons` | Query Params | `coupon_model.Coupon` | `code`, `discount`, `min_order_amount` |
| **32** | Apply Coupon | `POST` | `/apply-coupon` | FormData | Map | `success`, `message` |
| **33** | Remove Coupon | `POST` | `/remove-coupon` | None | Map | `success` |
| **34** | Wallet & Rewards | `GET` | `/user/wallet-rewards` | Headers | `WalletRewards` | `reward_points`, `points_value_inr`, `rate`, `history` |
| **35** | Apply Points | `POST` | `/carts/apply-reward-points` | JSON | Map | `success`, `message` |
| **36** | Remove Points | `POST` | `/carts/remove-reward-points` | None | Map | `success` |
| **37** | Place Order | `POST` | `/orders` | JSON | Map | `data.id`, `data.custom_payment_id`, `total` |
| **38** | Cashfree PG Session| `POST` | Cashfree API | JSON / Headers | Map | `payment_session_id`, `order_id` |
| **39** | Update Payment | `POST` | `/orders-update-payment` | FormData | Map | `success` |
| **40** | Order History | `GET` | `/orders` | Query Params | `Orderlist` | `id`, `total`, `order_status`, `food_orders[]`, `date` |
| **41** | Order Details | `GET` | `/orders/{id}` | Query Params | `OrderDetail` | `sub_total`, `tax`, `delivery_fee`, `order_status_track` |
| **42** | Active Orders | `GET` | `/current-orders` | None | `CurrentOrderStatus`| `id`, `total`, `order_status_id`, `order_status_track` |
| **43** | Order Status Stream| `GET` | `/order_statuses` | Query Params | `order_status_model` | `id`, `status`, `priority` |
| **44** | Subscription Plans | `GET` | `/plan` | None | `SubscriptionList` | `plan_id`, `plan_name`, `price`, `duration_days` |
| **45** | Subscription Meals | `GET` | `/subscriptionmeal/{id}` | None | `SubscriptionDetail` | `meals[]`, `duration_options[]` |
| **46** | Create Meal Sub | `POST` | `/meal-subscriptions` | JSON | `SubscriptionCreateResponse` | `success`, `message` |
| **47** | Pending Sub | `GET` | `/subscription/pending/{userId}` | None | `SubscriptionPendingResponse` | `id`, `quantities`, `dates`, `totals`, `instructions` |
| **48** | Sub Create Order | `POST` | `/subscriptionorder/create-order` | JSON | Map | `order_id` |
| **49** | Sub Update Payment| `POST` | `/subscriptionorder/update-payment` | JSON | Map | `success` |
| **50** | My Sub Orders | `GET` | `/subscriptionorder/my-orders/{userId}` | None | `SubscriptionMyOrdersResponse` | `id`, `order_id`, `meal_type`, `dates`, `status` |
