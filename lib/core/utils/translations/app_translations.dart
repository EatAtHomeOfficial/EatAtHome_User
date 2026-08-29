import 'package:get/get.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': {
          // Common
          'app_name': 'Eat At Home',
          'home': 'Home',
          'my_orders': 'My Orders',
          'my_subscription': 'My Subscription',
          'favourites': 'Favourites',
          'help_and_support': 'Help and Support',
          'language': 'Language',
          'login': 'Login',
          'register': 'Register',
          'logout': 'Logout',
          'select_language': 'Select Language',
          'language_changed': 'Language Changed',
          'language_changed_to': 'Language changed to',
          'confirm_logout': 'Confirm Logout',
          'are_you_sure_logout': 'Are you sure you want to log out?',
          'cancel': 'Cancel',
          'yes': 'Yes',
          'no': 'No',
          'guest': 'Guest',
          'search_for_kitchens_or_foods': 'Search for kitchens or foods',
          'veg_mode': 'Veg Mode 🌱',
          'order_now': 'Order Now',
          'pre_order': 'Pre Order',
          'trending': 'Trending',
          'nearby': 'Nearby',
          'view_all': 'View all',
          'no_items_available': 'No items available',
          'loading': 'Loading...',
          'subscription': 'Subscription',
          'become a homechef': 'Become a Home Chef',
          'Home made foods delivered in 60 minutes.':
              'Home made foods delivered in 60 minutes.',
          'Schedule your orders for a hassle-free experience.':
              'Schedule your orders for a hassle-free experience.',
          'Flexible weekly and monthly plans.':
              'Flexible weekly and monthly plans.',
          'Share your culinary expertise.': 'Share your culinary expertise.',

          //home screen
          '60 Minutes': '60 Minutes',
          'Fresh Home Foods in 60 mins': 'Fresh Home Foods in 60 mins',
          '3+ Hrs': '3+ Hrs',

          'Exclusively Made for you': 'Exclusively Made for you',
          'VEG': 'VEG',
          'Today': 'Today',
          'Tomorrow': 'Tomorrow',

          //kitchen detail screen
          'Go to Cart': 'Go to Cart',
          'Add to Cart': 'Add to Cart',
          'item': 'item',
          'added': 'added',
          'Applied': 'Applied',
          'Apply': 'Apply',
          "added to cart": "added to cart",
          'NON-VEG': 'NON-VEG',

          //kitchen list screen
          'Delivery': 'Delivery',

          //my orders screen
          'Order Details': 'Order Details',
          'Track Order': 'Track Order',
          'Delivery Address': 'Delivery Address',
          'Delivery Time': 'Delivery Time',
          'Delivery Fees': 'Delivery Fees',
          'Kitchen Charges': 'Kitchen Charges',
          'Coupon': 'Coupon',
          'GST': 'GST',
          'Total': 'Total',

          //onboarding screen
          'Skip': 'Skip',
          'Done': 'Done',

          //subscription type screen
          'Welcome,': 'Welcome,',
          'Choose Your Subscription Plan': 'Choose Your Subscription Plan',

          //subscription meal screen
          'Delivering to': 'Delivering to',
          'Use Current Location': 'Use Current Location',
          'Breakfast': 'Breakfast',
          'Lunch': 'Lunch',
          'Dinner': 'Dinner',
          'View Menu': 'View Menu',
          'Choose your dates': 'Choose your dates',
          'Exclude Saturday & Sunday': 'Exclude Saturday & Sunday',
          "No dates selected": "No dates selected",
          "Proceed": "Proceed",
          "10 saved": "10 saved",
          "99 /day": "99 /day",
          "Select Subscription Dates": "Select Subscription Dates",
          "Confirm": "Confirm",

          //subscription cart screen
          'Subscription Cart': 'Subscription Cart',
          'Edit': 'Edit',
          'No pending subscription': 'No pending subscription',
          'Create a subscription to see it here':
              'Create a subscription to see it here',
          'Subtotal': 'Subtotal',
          'Exclude Weekends': 'Exclude Weekends',
          'Quantity': 'Quantity',
          'Payment Summary': 'Payment Summary',
          'Delivery Instructions': 'Delivery Instructions',
          'Subscription Dates': 'Subscription Dates',
          'Taxes': 'Taxes',
          'Proceed to Payment': 'Proceed to Payment',
          'Update Subscription': 'Update Subscription',
          'Leave at door step. Ring the bell. etc':
              'Leave at door step. Ring the bell. etc',
          'Change': 'Change',
          'Start': 'Start',
          'End': 'End',

          //subscription my orders screen
          'My Subscription Orders': 'My Subscription Orders',
          'No Subscription Orders': 'No Subscription Orders',
          'Your subscription orders will appear here':
              'Your subscription orders will appear here',
          'Order #': 'Order #',
          'Meal Details': 'Meal Details',
          'Subscription Period': 'Subscription Period',
          'Start Date': 'Start Date',
          'End Date': 'End Date',
          'Duration': 'Duration',
          'Payment Details': 'Payment Details',

          //cart screen
          'Cart': 'Cart',
          'deliver To': 'deliver To',
          'Order Review': 'Order Review',
          'Verify your quantity and place order':
              'Verify your quantity and place order',
          "Place Order": "Place Order",
          "Your cart is empty": "Your cart is empty",
          "Your food will be delivered in ": "Your food will be delivered in ",
          " minutes": " minutes",
          "Your order is arriving from ": "Your order is arriving from ",
          " Km": " Km",
          "Select pre order time": "Select pre order time",
          "No available slots": "No available slots",
          "Order details": "Order details",
          "Coupon Discount": "Coupon Discount",
          "To Pay": "To Pay",
          "\nIncl. all Taxes and Charges": "\nIncl. all Taxes and Charges",
          'Please add or select a delivery address with type':
              'Please add or select a delivery address with type',
          "Delivery To": "Delivery To",
          'Kitchen Charge': 'Kitchen Charge',

          //search screen
          'Search': 'Search',
          'Nearby': 'Nearby',
          'Search kitchens or foods...': 'Search kitchens or foods...',
          'No kitchens found': 'No kitchens found',
          'No foods found': 'No foods found',
          'Kitchens': 'Kitchens',
          'Foods': 'Foods',

          //favourites screen
          'Favourites': 'Favourites',
          'Search favorites...': 'Search favorites...',
          'No favorite kitchens found': 'No favorite kitchens found',
          'No favorite foods found': 'No favorite foods found',

          //login screen
          'OTP Verification': 'OTP Verification',
          'Enter your phone number to receive a one-time password(OTP)':
              'Enter your phone number to receive a one-time password(OTP)',
          'Phone Number': 'Phone Number',
          'Continue': 'Continue',
          'Loading...': 'Loading...',
          'Mobile Number': 'Mobile Number',
          "Don't have an account? ": "Don't have an account? ",
          "Register Now": "Register Now",

          //otp screen
          'Verification code': 'Verification code',
          "Your verification code has been delivered to your phone number: ":
              "Your verification code has been delivered to your phone number: ",
          'Verifying...': 'Verifying...',
          'Verify': 'Verify',
          'Resend OTP in': 'Resend OTP in',
          "Don't you receive the OTP? ": "Don't you receive the OTP? ",
          "Resend OTP": "Resend OTP",
          'OTP verified successfully': 'OTP verified successfully',
          'Success': 'Success',

          //register screen
          'Registering...': 'Registering...',
          'Register': 'Register',
          'Already have an account? ': 'Already have an account? ',
          'Login Now': 'Login Now',

          //initial profile update screen
          'Profile Settings': 'Profile Settings',
          "Name": "Name",
          'Please enter your name': 'Please enter your name',
          'Email (Optional)': 'Email (Optional)',
          'Email': 'Email',
          'Please enter your email': 'Please enter your email',
          'Updating...': 'Updating...',
          'Success!': 'Success!',
          'Congratulations! You have been successfully authenticated':
              'Congratulations! You have been successfully authenticated',
        },
        'ar_SA': {
          // Common'Verifying...'
          'app_name': 'تناول الطعام في المنزل',
          'home': 'الرئيسية',
          'my_orders': 'طلباتي',
          'my_subscription': 'اشتراكي',
          'favourites': 'المفضلة',
          'help_and_support': 'المساعدة والدعم',
          'language': 'اللغة',
          'login': 'تسجيل الدخول',
          'register': 'التسجيل',
          'logout': 'تسجيل الخروج',
          'select_language': 'اختر اللغة',
          'language_changed': 'تم تغيير اللغة',
          'language_changed_to': 'تم تغيير اللغة إلى',
          'confirm_logout': 'تأكيد تسجيل الخروج',
          'are_you_sure_logout': 'هل أنت متأكد أنك تريد تسجيل الخروج؟',
          'cancel': 'إلغاء',
          'yes': 'نعم',
          'no': 'لا',
          'guest': 'ضيف',
          'search_for_kitchens_or_foods': 'ابحث عن المطابخ أو الأطعمة',
          'veg_mode': 'وضع نباتي 🌱',
          'order_now': 'اطلب الآن',
          'pre_order': 'طلب مسبق',
          'trending': 'رائج',
          'nearby': 'بالقرب',
          'view_all': 'عرض الكل',
          'no_items_available': 'لا توجد عناصر متاحة',
          'loading': 'جاري التحميل...',
          'subscription': 'اشتراك',
          'become a homechef': 'صنع الطعام في المنزل',
          'Home made foods delivered in 60 minutes.':
              'الطعام المنزلي المطبوخ في 60 دقيقة.',
          'Schedule your orders for a hassle-free experience.': 'اطلب الآن',
          'Flexible weekly and monthly plans.': 'طلب مسبق',
          'Share your culinary expertise.': 'رائج',

          //home screen
          '60 Minutes': '60 دقيقة',
          'Fresh Home Foods in 60 mins': 'الطعام المنزلي المطبوخ في 60 دقيقة',
          '3+ Hrs': '3+ ساعات',
          '#Exclusively Made for you': '#مصنوع حصريا لك',
          'Exclusively Made for you': 'مصنوع حصريا لك',
          'VEG': 'نباتي',
          'Today': 'اليوم',
          'Tomorrow': 'الغد',

          //kitchen detail screen
          'Go to Cart': 'العربة السوبر',
          'Add to Cart': 'إضافة إلى العربة السوبر',
          'item': 'عنصر',
          'added': 'إضافة',
          'Applied': 'تم تطبيقه',
          'Apply': 'تطبيق',
          "added to cart": "إضافة إلى العربة السوبر",
          'NON-VEG': 'غير نباتي',

          //kitchen list screen
          'Delivery': 'التوصيل',

          //my orders screen
          'Order Details': 'تفاصيل الطلب',
          'Track Order': 'تتبع الطلب',
          'Delivery Address': 'عنوان التوصيل',
          'Delivery Time': 'وقت التوصيل',
          'Delivery Fees': 'رسوم التوصيل',
          'Kitchen Charges': 'رسوم المطبخ',
          'Coupon': 'الكوبون',
          'GST': 'GST',
          'Total': 'المجموع',

          //onboarding screen
          'Skip': 'تخطي',
          'Done': 'تم',

          //subscription type screen
          'Welcome,': 'مرحبا بك,',
          'Choose Your Subscription Plan': 'اختر برنامج اشتراكك',

          //subscription meal screen
          'Delivering to': 'توصيل إلى',
          'Use Current Location': 'استخدم الموقع الحالي',
          'Breakfast': 'الإفطار',
          'Lunch': 'الغداء',
          'Dinner': 'العشاء',
          'View Menu': 'عرض القائمة',
          'Choose your dates': 'اختر التواريخ',
          'Exclude Saturday & Sunday': 'استبعاد السبت والأحد',
          'No dates selected': 'لا تواريخ محددة',
          'Proceed': 'استمرار',
          '10 saved': '10 محفوظ',
          '99 /day': '99 /يوم',
          'Select Subscription Dates': 'اختر تواريخ الاشتراك',
          'Confirm': 'تأكيد',

          //subscription cart screen
          'Subscription Cart': 'سلة الاشتراك',
          'Edit': 'تعديل',
          'No pending subscription': 'لا يوجد اشتراك معلق',
          'Create a subscription to see it here': 'إنشاء اشتراك لرؤيته هنا',
          'Subtotal': 'المجموع الفرعي',
          'Exclude Weekends': 'استبعاد الأيام السبت والأحد',
          'Quantity': 'الكمية',
          'Payment Summary': 'ملخص الدفع',
          'Delivery Instructions': 'تعليمات التوصيل',
          'Subscription Dates': 'تواريخ الاشتراك',
          'Taxes': 'الضرائب',
          'Proceed to Payment': 'استمرار إلى الدفع',
          'Update Subscription': 'تحديث الاشتراك',
          'Leave at door step. Ring the bell. etc':
              'ترك في الباب. اضغط على النبرة. وهكذا',
          'Change': 'تغيير',
          'Start': 'البداية',
          'End': 'النهاية',
          'Kitchen Charge': 'تهمة المطبخ',

          //subscription my orders screen
          'My Subscription Orders': 'طلباتي الاشتراكية',
          'No Subscription Orders': 'لا يوجد طلبات اشتراكية هنا.',
          'Your subscription orders will appear here':
              'سيظهر طلباتك الاشتراكية هنا.',
          'Order #': 'رقم الطلب #',
          'Meal Details': 'تفاصيل الوجبات المختارة.',
          'Subscription Period': 'فترة الاشتراك',
          'Start Date': 'تاريخ البداية',
          'End Date': 'تاريخ النهاية',
          'Duration': 'مدة الاشتراك',
          'Payment Details': 'تفاصيل الدفع',

          //cart screen
          'Cart': 'العربة السوبر',
          'deliver To': 'توصيل إلى',
          'Order Review': 'مراجعة الطلب',
          'Verify your quantity and place order': 'تأكد من الكمية واطلب الآن',
          "Place Order": "اطلب الآن",
          "Your cart is empty": "العربة السوبر فارغة",
          "Your food will be delivered in ": "الطعام سيتم توصيله في ",
          " minutes": " دقيقة",

          "Your order is arriving from ": "الطلب يصل في ",
          " Km": " كم",

          'Select pre order time': 'اختر وقت الطلب المسبق',
          'No available slots': 'لا توجد مواعيد متاحة',
          'Order details': 'تفاصيل الطلب',
          'Coupon Discount': 'خصم الكوبون',
          'To Pay': 'المبلغ المستحق',
          '\nIncl. all Taxes and Charges': '\nبما في ذلك جميع الضرائب والرسوم',
          'Please add or select a delivery address with type':
              'يرجى إضافة أو تحديد عنوان التوصيل مع النوع',
          'Delivery To': 'التوصيل إلى',

          //search screen
          'Search': 'بحث',
          'Nearby': 'قريب',
          'Search kitchens or foods...': 'بحث عن مطاعم أو أطعمة...',
          'No kitchens found': 'لا توجد مطاعم',
          'No foods found': 'لا توجد أطعمة',
          'Kitchens': 'المطاعم',
          'Foods': 'الأطعمة',

          //favourites screen
          'Favourites': 'المفضلة',
          'Search favorites...': 'بحث عن مفضلات...',
          'No favorite kitchens found': 'لا توجد مطاعم مفضلة',
          'No favorite foods found': 'لا توجد أطعمة مفضلة',

          //login screen
          'OTP Verification': 'تحقق من رمز التحقق',
          'Enter your phone number to receive a one-time password(OTP)':
              'أدخل رقم هاتفك للحصول على كلمة المرور المرة الواحدة(OTP)',
          'Phone Number': 'رقم الهاتف',
          'Continue': 'استمرار',
          'Loading...': 'جاري التحميل...',
          'Mobile Number': 'رقم الهاتف',
          "Don't have an account? ": "ليس لديك حساب؟ ",
          "Register Now": "تسجيل الآن",

          //otp screen
          'Verification code': 'تحقق من رمز التحقق',
          "Your verification code has been delivered to your phone number: ":
              "رمز التحقق تم تسليمه إلى رقم هاتفك: ",
          'Verifying...': 'يتم التحقق...',
          'Verify': 'تحقق',
          'Resend OTP in': 'إعادة إرسال OTP في',
          "Don't you receive the OTP? ": "لم تتلقى ال-OTP؟ ",
          "Resend OTP": "إعادة إرسال OTP",
          'OTP verified successfully': 'تم التحقق من ال-OTP بنجاح',
          'Success': 'نجاح',

          //register screen
          'Registering...': 'يتم التسجيل...',
          'Register': 'تسجيل',
          'Already have an account? ': 'لديك حساب؟ ',
          'Login Now': 'تسجيل الدخول الآن',

          //initial profile update screen
          'Profile Settings': 'الإعدادات الشخصية',
          "Name": "الاسم",
          'Please enter your name': 'يرجى إدخال الاسم',
          'Email (Optional)': 'البريد الإلكتروني (اختياري)',
          'Email': 'البريد الإلكتروني',
          'Please enter your email': 'يرجى إدخال البريد الإلكتروني',
          'Updating...': 'يتم التحديث...',
          'Success!': 'نجاح!',
          'Congratulations! You have been successfully authenticated':
              'تهانينا! لقد تم التحقق بنجاح',
        },
        'ta_IN': {
          // Common
          'app_name': 'வீட்டில் சாப்பிடுங்கள்',
          'home': 'வீடு',
          'my_orders': 'எனது ஆர்டர்கள்',
          'my_subscription': 'எனது சந்தா',
          'favourites': 'பிடித்தவை',
          'help_and_support': 'உதவி மற்றும் ஆதரவு',
          'language': 'மொழி',
          'login': 'உள்நுழைய',
          'register': 'பதிவு செய்',
          'logout': 'வெளியேறு',
          'select_language': 'மொழியைத் தேர்ந்தெடுக்கவும்',
          'language_changed': 'மொழி மாற்றப்பட்டது',
          'language_changed_to': 'மொழி மாற்றப்பட்டது',
          'confirm_logout': 'வெளியேறலை உறுதிப்படுத்தவும்',
          'are_you_sure_logout': 'நீங்கள் வெளியேற விரும்புகிறீர்களா?',
          'cancel': 'ரத்துசெய்',
          'yes': 'ஆம்',
          'no': 'இல்லை',
          'guest': 'விருந்தினர்',
          'search_for_kitchens_or_foods':
              'சமையலறைகள் அல்லது உணவுகளைத் தேடுங்கள்',
          'veg_mode': 'சைவ முறை 🌱',
          'order_now': 'இப்போது ஆர்டர் செய்',
          'pre_order': 'முன்கூட்டிய ஆர்டர்',
          'trending': 'பிரபலமான',
          'nearby': 'அருகிலுள்ள',
          'view_all': 'அனைத்தையும் காட்டு',
          'no_items_available': 'உருப்படிகள் எதுவும் இல்லை',
          'loading': 'ஏற்றுகிறது...',
          'subscription': 'சந்தா',
          'become a homechef': 'வீட்டு சமையல்காரர் ஆக',
          'Home made foods delivered in 60 minutes.':
              'வீட்டில் சாப்பிடுங்கள் 60 நிமிடங்களில் கொண்டு வருகிறது.',
          'Schedule your orders for a hassle-free experience.':
              'தொந்தரவு இல்லாத அனுபவத்திற்காக உங்கள் ஆர்டர்களைத் திட்டமிடுங்கள்.',
          'Flexible weekly and monthly plans.':
              'நெகிழ்வான வாராந்திர மற்றும் மாதாந்திர திட்டங்கள்.',
          'Share your culinary expertise.': 'உங்கள் புகழ்பெயர்வை பகிருங்கள்.',

          //home screen
          '60 Minutes': '60 நிமிடங்கள்',
          'Fresh Home Foods in 60 mins':
              'வீட்டில் சாப்பிடுங்கள் 60 நிமிடங்களில் கொண்டு வருகிறது',
          '3+ Hrs': '3+ மணி',
          '#Exclusively Made for you': '#உங்களுக்காக மட்டுமே உருவாக்கப்பட்டது',
          'Exclusively Made for you': 'உங்களுக்காக மட்டுமே உருவாக்கப்பட்டது',

          'VEG': 'சைவ்',
          'Today': 'இன்று',
          'Tomorrow': 'நாள் மேலும்',

          //kitchen detail screen
          'Go to Cart': 'காட்சிப்பட்டைக்கு செல்லுங்கள்',
          'Add to Cart': 'காட்சிப்பட்டைக்கு செல்லுங்கள்',
          'item': 'பட்டியல்',
          'added': 'சேர்க்கப்பட்டது',
          'Applied': 'சேர்க்கப்பட்டது',
          'Apply': 'சேர்க்க',
          "added to cart": 'சேர்க்கப்பட்டது',
          'NON-VEG': 'நிலையான உணவு',

          //kitchen list screen
          'Delivery': 'வழங்கல்',

          //my orders screen
          'Order Details': 'ஆர்டர் விவரங்கள்',
          'Track Order': 'ஆர்டர் தட்டச்சு',
          'Delivery Address': 'வழங்கல் முகவரி',
          'Delivery Time': 'வழங்கல் நேரம்',
          'Delivery Fees': 'வழங்கல் செலவு',
          'Kitchen Charges': 'கீன் கட்டமைப்பு செலவு',
          'Coupon': 'குபோன் தளவு',
          'GST': 'காம்விட்ட்',
          'Total': 'மொத்தம்',

          //onboarding screen
          'Skip': 'தவிர்',
          'Done': 'செய்திருக்கவும்',

          //subscription type screen
          'Welcome,': 'வணக்கம்,',
          'Choose Your Subscription Plan':
              'உங்கள் சந்தா திட்டத்தைத் தேர்ந்தெடுக்கவும்',

          //subscription meal screen
          'Delivering to': 'வழங்கல் செய்யுங்கள்',
          'Use Current Location': 'தற்போதைய இடத்தைப் பயன்படுத்தவும்',
          'Breakfast': 'காலை',
          'Lunch': 'இரவு',
          'Dinner': 'இரவு',
          'View Menu': 'காட்சிப்பட்டைக்கு செல்லுங்கள்',
          'Choose your dates': 'தேர்ந்தெடுக்கவும்',
          'Exclude Saturday & Sunday': 'சாவியும் ஞாயிறும் தவிர்க்கவும்',
          'No dates selected': 'தேர்ந்தெடுக்கப்படாத தேதிகள்',
          'Proceed': 'தொடர்க்கவும்',
          '10 saved': '10 சேமிக்கப்பட்டது',
          '99 /day': '99 /நாள்',
          'Select Subscription Dates': 'சந்தா தேதிகளைத் தேர்ந்தெடுக்கவும்',
          'Confirm': 'உறுதிப்படுத்தவும்',

          //subscription cart screen
          'Subscription Cart': 'சந்தா காட்சிப்பட்டை',
          'Edit': 'திருத்தவும்',
          'No pending subscription': 'சந்தா நாள்கள் தேர்ந்தெடுக்கப்படாதது',
          'Create a subscription to see it here':
              'சந்தா நாள்களைத் தேர்ந்தெடுக்கவும்',
          'Subtotal': 'மொத்தம்',
          'Exclude Weekends': 'சாவியும் ஞாயிறும் தவிர்க்கவும்',
          'Quantity': 'கனிமிடம்',
          'Payment Summary': 'பணம் சரிபார்ப்பு',
          'Delivery Instructions': 'வழங்கல் விதிமுறைகள்',
          'Subscription Dates': 'சந்தா நாள்கள்',
          'Taxes': 'வரவுக்குறிப்புகள்',
          'Proceed to Payment': 'பணம் சரிபார்ப்பு',
          'Update Subscription': 'சந்தா நாள்கள் திருத்தவும்',
          'Leave at door step. Ring the bell. etc':
              'பொத்தான் குறிப்பிட்ட இடத்தில் விடுங்கள். பொத்தான் செய்யப்பட்ட இடத்தில் விடுங்கள். பொத்தான் செய்யப்பட்ட இடத்தில் விடுங்கள்.',
          'Change': 'மாற்ற',
          'Start': 'தொடக்கம்',
          'End': 'முடிவு',

          //subscription my orders screen
          'My Subscription Orders': 'எனது சந்தா ஆர்டர்கள்',
          'No Subscription Orders': 'சந்தா ஆர்டர்கள் இல்லை.',
          'Your subscription orders will appear here':
              'சந்தா ஆர்டர்கள் இங்கே தோன்றும்.',
          'Order #': 'ஆர்டர் குறியீடு #',
          'Meal Details': 'உணவு விவரங்கள்',
          'Subscription Period': 'சந்தா காலாவதி',
          'Start Date': 'தொடக்க தேதி',
          'End Date': 'முடிவு தேதி',
          'Duration': 'சந்தா காலாவதி',
          'Payment Details': 'பணம் விவரங்கள்',

          //cart screen
          'Cart': 'காட்சிப்பட்டை',
          'deliver To': 'வழங்கல் செய்யுங்கள்',
          'Order Review': 'ஆர்டர் விவரங்கள்',
          'Verify your quantity and place order':
              'கனிமிடம் சரிபார்க்கவும் மற்றும் ஆர்டர் செய்யவும்',
          "Place Order": "ஆர்டர் செய்யவும்",
          "Your cart is empty": "காட்சிப்பட்டை இல்லை",
          "Your food will be delivered in ": "உணவு வழங்கப்படும் ",
          " minutes": " நிமிடங்கள்",
          "Your order is arriving from ": "உணவு வழங்கப்படும் ",
          " Km": " கிமீ",
          'Select pre order time':
              'முன்கூட்டிய ஆர்டர் நேரத்தைத் தேர்ந்தெடுக்கவும்',
          'No available slots': 'காலாவதி தேர்ந்தெடுக்கப்படாதது',
          'Order details': 'ஆர்டர் விவரங்கள்',
          'Coupon Discount': 'குபோன் தளவு',
          'To Pay': 'பணம் சரிபார்ப்பு',
          '\nIncl. all Taxes and Charges':
              '\nஅனைத்து வரவுக்குறிப்புகளும் செலவுகளும் சேர்க்கப்பட்டது',
          'Please add or select a delivery address with type':
              'வழங்கல் முகவரியைத் தேர்ந்தெடுக்கவும்',
          'Delivery To': 'வழங்கல் செய்யுங்கள்',
          'kitchen charge': 'சமையலறை கட்டணம்',

          //search screen
          'Search': 'தேடுங்கள்',
          'Nearby': 'அருகிலுள்ள',
          'Search kitchens or foods...':
              'சமையலறைகள் அல்லது உணவுகளைத் தேடுங்கள்...',
          'No kitchens found': 'சமையலறைகள் எதுவும் இல்லை',
          'No foods found': 'உணவுகள் எதுவும் இல்லை',
          'Kitchens': 'சமையலறைகள்',
          'Foods': 'உணவுகள்',

          //favourites screen
          'Favourites': 'விருப்பங்கள்',
          'Search favorites...': 'விருப்பங்களைத் தேடுங்கள்...',
          'No favorite kitchens found': 'சமையலறைகள் எதுவும் இல்லை',
          'No favorite foods found': 'உணவுகள் எதுவும் இல்லை',

          //login screen
          'OTP Verification':
              'ஒப்பிட்ட பாஸ்வேர்ட் சார்ந்த உணவு வழங்கப்படும் உறுதிப்படுத்தல்',
          'Enter your phone number to receive a one-time password(OTP)':
              'உங்கள் கைப்பேசி எண்ணை உள்ளிடவும் ஒப்பிட்ட பாஸ்வேர்ட் சார்ந்த உணவு வழங்கப்படும் ',
          'Phone Number': 'கைப்பேசி எண்',
          'Continue': 'தொடர்க்கவும்',
          'Loading...': 'ஏற்றுகிறது...',
          'Mobile Number': 'கைப்பேசி எண்',
          "Don't have an account? ": "கைப்பேசி எண் இல்லையா?",
          "Register Now": "பதிவு செய்யவும்",

          //otp screen
          'Verification code': 'உறுதிப்படுத்தல் குறியீடு',
          "Your verification code has been delivered to your phone number: ":
              "உங்கள் கைப்பேசி எண்ணை உள்ளிடவும் ஒப்பிட்ட பாஸ்வேர்ட் சார்ந்த உணவு வழங்கப்படும் ",
          'Verifying...': 'உறுதிப்படுத்தல் செய்யப்படும்...',
          'Verify': 'உறுதிப்படுத்தல்',
          'Resend OTP in':
              'ஒப்பிட்ட பாஸ்வேர்ட் சார்ந்த உணவு வழங்கப்படும் மறுபடுத்தவும்',
          "Don't you receive the OTP? ":
              "ஒப்பிட்ட பாஸ்வேர்ட் சார்ந்த உணவு வழங்கப்படும் மறுபடுத்தவும்",
          "Resend OTP":
              "ஒப்பிட்ட பாஸ்வேர்ட் சார்ந்த உணவு வழங்கப்படும் மறுபடுத்தவும்",
          'OTP verified successfully':
              'ஒப்பிட்ட பாஸ்வேர்ட் சார்ந்த உணவு வழங்கப்படும் உறுதிப்படுத்தல் செய்யப்படும்...',
          'Success': 'வெற்றி!',

          //register screen
          'Registering...': 'பதிவு செய்யப்படும்...',
          'Register': 'பதிவு செய்யவும்',
          'Already have an account? ': 'உங்கள் கைப்பேசி எண் இல்லையா?',
          'Login Now': 'பதிவு செய்யவும்',

          //initial profile update screen

          'Updating...': 'புதுப்பிக்கப்படும்...',
          'Success!': 'வெற்றி!',
          'Congratulations! You have been successfully authenticated':
              'வெற்றி! நீங்கள் வெற்றிகரமாக சரிபார்க்கப்பட்டீர்கள்',
          'Profile Settings': 'சுயவிவர அமைப்புகள்',
          "Name": "பெயர்",
          'Please enter your name': 'உங்கள் பெயரை உள்ளிடவும்',
          'Email (Optional)':
              'மற்றும் பாஸ்வேர்ட் சார்ந்த உணவு வழங்கப்படும் உறுதிப்படுத்தல்',
          'Email': 'மின்னஞ்சல்',
          'Please enter your email': 'உங்கள் மின்னஞ்சலை உள்ளிடவும்',
        },
      };
}
