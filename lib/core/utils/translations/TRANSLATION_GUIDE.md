# Translation Guide

## How to Use Translations in Your Code

After changing the language in the drawer, all text using translations will automatically update to the selected language (Arabic, English, or Tamil).

### Basic Usage

Replace hardcoded strings with translation keys using `.tr`:

**Before:**
```dart
Text('Home')
```

**After:**
```dart
Text('home'.tr)
```

### Examples

1. **In Text Widgets:**
```dart
Text('my_orders'.tr)  // Shows: "My Orders" (EN), "طلباتي" (AR), "எனது ஆர்டர்கள்" (TA)
```

2. **In Buttons:**
```dart
ElevatedButton(
  onPressed: () {},
  child: Text('login'.tr),
)
```

3. **In AppBar:**
```dart
AppBar(
  title: Text('app_name'.tr),
)
```

4. **In Snackbars:**
```dart
Get.snackbar('language_changed'.tr, 'language_changed_to'.tr);
```

5. **With String Interpolation:**
```dart
Text('${'language_changed_to'.tr} English')
```

### Adding New Translations

1. Open `lib/core/utils/translations/app_translations.dart`
2. Add your translation key to all three language maps:

```dart
'en_US': {
  'your_key': 'Your English Text',
},
'ar_SA': {
  'your_key': 'نصك العربي',
},
'ta_IN': {
  'your_key': 'உங்கள் தமிழ் உரை',
},
```

3. Use it in your code:
```dart
Text('your_key'.tr)
```

### Available Translation Keys

- `app_name` - App name
- `home` - Home
- `my_orders` - My Orders
- `my_subscription` - My Subscription
- `favourites` - Favourites
- `help_and_support` - Help and Support
- `language` - Language
- `login` - Login
- `register` - Register
- `logout` - Logout
- `select_language` - Select Language
- `language_changed` - Language Changed
- `language_changed_to` - Language changed to
- `confirm_logout` - Confirm Logout
- `are_you_sure_logout` - Are you sure you want to log out?
- `cancel` - Cancel
- `yes` - Yes
- `no` - No
- `guest` - Guest
- `search_for_kitchens_or_foods` - Search for kitchens or foods
- `veg_mode` - Veg Mode 🌱
- `order_now` - Order Now
- `pre_order` - Pre Order
- `trending` - Trending
- `nearby` - Nearby
- `view_all` - View all
- `no_items_available` - No items available
- `loading` - Loading...

### Notes

- The `.tr` extension automatically detects the current locale and returns the appropriate translation
- If a translation key is missing, it will return the key itself
- Translations update automatically when language is changed via the drawer
- Arabic text will display right-to-left (RTL) automatically

