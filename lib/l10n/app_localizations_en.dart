// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Diva Drivers';

  @override
  String get hello => 'Hello';

  @override
  String welcomeUser(String name) {
    return 'Welcome, $name!';
  }

  @override
  String get arabic => 'arabic';

  @override
  String get splashTagline => 'Every delivery in its right place';

  @override
  String splashFooter(String version) {
    return 'Expert Partners · Version $version';
  }

  @override
  String get contactSupport => 'Contact support';

  @override
  String get supportSheetSubtitle =>
      'Reach us by phone or email and we\'ll help you';

  @override
  String get supportCall => 'Call us';

  @override
  String get supportEmail => 'Email us';

  @override
  String get emailFailed => 'Couldn\'t open the mail app';

  @override
  String get loginWelcome => 'Welcome, Captain';

  @override
  String get loginSubtitle => 'Sign in to start your delivery day';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get phoneHint => '5X XXX XXXX';

  @override
  String get emailHint => 'name@company.com';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get phoneInvalid => 'Enter a valid mobile number starting with 5';

  @override
  String get emailInvalid => 'Enter a valid email address';

  @override
  String get loginInvalidCredentials => 'Incorrect email or password';

  @override
  String get otpSendFailed =>
      'We couldn\'t send the code. Check the number and try again';

  @override
  String get passwordRequired => 'Enter your password';

  @override
  String get secureConnection =>
      'Secure, encrypted connection · Your data is protected';

  @override
  String get sendOtp => 'Send verification code';

  @override
  String get signIn => 'Sign in';

  @override
  String get privacyNotice => 'By continuing you agree to the';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get linkOpenFailed => 'Couldn\'t open the link';

  @override
  String get otpTitle => 'Verify mobile';

  @override
  String get otpHeading => 'Enter verification code';

  @override
  String get otpHeadingError => 'Incorrect code';

  @override
  String otpSentTo(int length) {
    return 'We sent a $length-digit code to';
  }

  @override
  String get resendIn => 'Resend in';

  @override
  String get otpNotReceived => 'Didn\'t get the code?';

  @override
  String get otpResend => 'Resend code';

  @override
  String get otpVerify => 'Verify and continue';

  @override
  String get otpVerifyAgain => 'Verify again';

  @override
  String otpInvalidAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts left',
      one: '1 attempt left',
      zero: 'no attempts left',
    );
    return 'The code expired or was entered incorrectly — $_temp0';
  }

  @override
  String get otpInvalid => 'The code expired or was entered incorrectly';

  @override
  String get resetEmailNotFound => 'No courier account uses this email';

  @override
  String get resetLinkSendError => 'Couldn\'t send the link. Try again';

  @override
  String get forgotPasswordTitle => 'Reset password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your registered email and we\'ll send you a link to set a new password.';

  @override
  String get sendLink => 'Send link';

  @override
  String get checkYourEmail => 'Check your email';

  @override
  String resetLinkSentTo(String email, int minutes) {
    return 'We sent a reset link to $email. The link is valid for $minutes minutes.';
  }

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get linkNotReceived => 'Didn\'t get the link?';

  @override
  String get resendLink => 'Resend link';

  @override
  String get noInternetConnection => 'No internet connection';

  @override
  String get retry => 'Retry';

  @override
  String stepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get locationPermissionTitle => 'Turn on location access';

  @override
  String get locationPermissionSubtitle =>
      'We need your location to start the day and guide you to customers accurately';

  @override
  String get locationBenefitWarehouseTitle => 'Start the day at the warehouse';

  @override
  String get locationBenefitWarehouseSubtitle =>
      'We check you\'re inside the warehouse zone when you start';

  @override
  String get locationBenefitRouteTitle => 'Best delivery route';

  @override
  String get locationBenefitRouteSubtitle =>
      'Orders sorted by the nearest customer';

  @override
  String get locationBenefitTrackingTitle => 'Live trip tracking';

  @override
  String get locationBenefitTrackingSubtitle =>
      'Order status updates automatically for the operations team';

  @override
  String get permissionContinue => 'Continue';

  @override
  String get locationDeniedTitle => 'Location is required to start work';

  @override
  String get locationDeniedSubtitle =>
      'Without location access you can\'t start your day or get directions to customers';

  @override
  String get locationDeniedStepSettingsTitle => 'Open device settings';

  @override
  String get locationDeniedStepSettingsSubtitle =>
      'Using the “Open settings” button below';

  @override
  String get locationDeniedStepAppTitle => 'Location → Diva Drivers';

  @override
  String get locationDeniedStepAppSubtitle =>
      'Choose the app from the apps list';

  @override
  String get locationDeniedStepWhileInUseTitle =>
      'Choose “While Using the App”';

  @override
  String get locationDeniedStepWhileInUseSubtitle =>
      'We only use your location while the app is open';

  @override
  String get locationPrivacyNote =>
      'We only use your location during working hours and never share it with customers';

  @override
  String get openSettings => 'Open settings';

  @override
  String get tryAgain => 'Try again';

  @override
  String get cameraPermissionTitle => 'Camera & photos';

  @override
  String get cameraPermissionSubtitle =>
      'To document deliveries quickly without leaving the app';

  @override
  String get cameraBenefitProofTitle => 'Proof-of-delivery photo';

  @override
  String get cameraBenefitProofSubtitle =>
      'Take a photo of the order at the customer\'s door';

  @override
  String get cameraBenefitCallLogTitle => 'Call log screenshot';

  @override
  String get cameraBenefitCallLogSubtitle =>
      'Upload a screenshot when you can\'t reach the customer';

  @override
  String get later => 'Later';

  @override
  String get homeDayNotStarted => 'You haven\'t started your day yet';

  @override
  String get homeDayStarted => 'Your day has started, good luck';

  @override
  String homeDayStartedAt(String time) {
    return 'Day started · $time';
  }

  @override
  String get homeTotalCollected => 'Total collected';

  @override
  String get homeTotalOrders => 'Total orders';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get orderStatusCompleted => 'Completed';

  @override
  String get orderStatusNew => 'New';

  @override
  String get orderStatusWithCaptain => 'With captain';

  @override
  String get homeAnnouncements => 'Management announcements';

  @override
  String countOf(int current, int total) {
    return '$current of $total';
  }

  @override
  String get inRange => 'In range';

  @override
  String get outOfRange => 'Out of range';

  @override
  String get swipeToStartDay => 'Swipe to start the day';

  @override
  String get checkingLocation => 'Checking your location…';

  @override
  String get noOrdersToStartDay => 'No orders to start the day';

  @override
  String get noOrdersHint =>
      'We\'ll notify you as soon as new orders are assigned to you';

  @override
  String get deliveredToday => 'Delivered today';

  @override
  String get viewOrders => 'View orders';

  @override
  String get outOfRangeTitle => 'You\'re outside the warehouse zone';

  @override
  String outOfRangeSubtitle(String warehouse) {
    return 'Get closer to “$warehouse” and try again to start your day';
  }

  @override
  String distanceFromWarehouse(String distance) {
    return '$distance km from the warehouse';
  }

  @override
  String get youAreHere => 'You are here';

  @override
  String get openDirections => 'Open directions';

  @override
  String get dayStartedTitle => 'Your day has started';

  @override
  String dayStartedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You received $count orders and they\'re all “with the captain”. Good luck!',
      one: 'You received 1 order and it\'s now “with the captain”. Good luck!',
    );
    return '$_temp0';
  }

  @override
  String get summaryWarehouse => 'Warehouse';

  @override
  String get summaryStartTime => 'Start time';

  @override
  String get summaryOrders => 'Orders';

  @override
  String ordersWithCaptain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders · with captain',
      one: '1 order · with captain',
    );
    return '$_temp0';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navOrders => 'Orders';

  @override
  String get navProfile => 'Profile';

  @override
  String get notifications => 'Notifications';

  @override
  String get locationUnavailable =>
      'Couldn\'t get your location. Make sure location is on and try again.';

  @override
  String get homeNoWarehouse => 'No warehouse assigned';

  @override
  String get homeLoadError => 'Couldn\'t load your day';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSubtitle => 'Your account and app settings';

  @override
  String profileCaption(String code) {
    return 'Delivery captain · $code';
  }

  @override
  String get profileOnDuty => 'On duty';

  @override
  String get profileOffDuty => 'Off duty';

  @override
  String get profilePersonalInfo => 'Personal information';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileLocationPermission => 'Location permission';

  @override
  String get locationAccessWhileInUse => 'While using';

  @override
  String get locationAccessOff => 'Off';

  @override
  String get profileSupport => 'Help & support';

  @override
  String get logout => 'Log out';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get profileLoadError => 'Couldn\'t load your profile';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get personalInfoSubtitle => 'Your details on record with the company';

  @override
  String get personalInfoReadOnly =>
      'View only · contact your supervisor to change it';

  @override
  String get personalInfoBasic => 'Basic details';

  @override
  String get personalInfoName => 'Name';

  @override
  String get personalInfoCode => 'Captain number';

  @override
  String get personalInfoPhone => 'Mobile number';

  @override
  String get personalInfoEmail => 'Email';

  @override
  String get personalInfoWork => 'Work details';

  @override
  String get personalInfoWarehouse => 'Warehouse';

  @override
  String get personalInfoSupervisor => 'Supervisor';

  @override
  String get personalInfoVehicle => 'Vehicle';

  @override
  String get personalInfoJoined => 'Joined';

  @override
  String get copied => 'Copied';

  @override
  String get photoSheetTitle => 'Profile photo';

  @override
  String get photoSheetSubtitle =>
      'Shown to your supervisor and to customers on delivery';

  @override
  String get photoTake => 'Take a photo';

  @override
  String get photoChoose => 'Choose from gallery';

  @override
  String get photoDelete => 'Remove photo';

  @override
  String get photoUpdated => 'Profile photo updated';

  @override
  String get photoRemoved => 'Profile photo removed';

  @override
  String get photoUpdateError => 'Couldn\'t update the photo';

  @override
  String get personalInfoNotAssigned => 'Not assigned';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get languageSubtitle => 'App interface language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get profileTheme => 'Appearance';

  @override
  String get themeSubtitle => 'How the app looks';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get logoutTitle => 'Log out?';

  @override
  String get logoutSubtitle =>
      'Location tracking will stop and you won\'t get new orders until you sign in again.';

  @override
  String get logoutOpenOrdersTitle => 'You have open orders';

  @override
  String logoutOpenOrdersSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders',
      one: '1 order',
    );
    return 'You have $_temp0 out for delivery and cash not yet handed in to the warehouse. If you log out, location tracking will stop and you won\'t get new orders.';
  }

  @override
  String get logoutError => 'Couldn\'t log out';

  @override
  String get languageSaveError => 'Couldn\'t save the language';

  @override
  String get ordersTitle => 'Orders';

  @override
  String ordersCurrentSubtitle(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders',
      one: '1 order',
    );
    return '$_temp0 · $date';
  }

  @override
  String ordersPreviousSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count past orders',
      one: '1 past order',
    );
    return '$_temp0';
  }

  @override
  String get ordersNoCurrentSubtitle => 'No current orders';

  @override
  String get ordersSearchHint => 'Search by order number or customer name';

  @override
  String get ordersClearSearch => 'Clear search';

  @override
  String ordersTabCurrent(int count) {
    return 'Current ($count)';
  }

  @override
  String get ordersTabPrevious => 'Past';

  @override
  String get ordersSortTitle => 'Sort orders';

  @override
  String get ordersSortNearest => 'Nearest to you';

  @override
  String get ordersSortNewest => 'Newest assigned';

  @override
  String get ordersSortOldest => 'Oldest assigned';

  @override
  String get ordersSortStatus => 'By status';

  @override
  String get ordersApply => 'Apply';

  @override
  String ordersOthersSorted(String sort) {
    String _temp0 = intl.Intl.selectLogic(sort, {
      'nearest': 'nearest to you',
      'newest': 'newest assigned',
      'oldest': 'oldest assigned',
      'other': 'status',
    });
    return 'Other orders · sorted by $_temp0';
  }

  @override
  String ordersAllSorted(String sort) {
    String _temp0 = intl.Intl.selectLogic(sort, {
      'nearest': 'nearest to you',
      'newest': 'newest assigned',
      'oldest': 'oldest assigned',
      'other': 'status',
    });
    return 'Orders · sorted by $_temp0';
  }

  @override
  String ordersSearchResults(int count, String tab) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    String _temp1 = intl.Intl.selectLogic(tab, {
      'current': 'current orders',
      'other': 'past orders',
    });
    return '$_temp0 in $_temp1';
  }

  @override
  String get ordersNoResultsTitle => 'No results';

  @override
  String ordersNoResultsMessage(String query) {
    return 'No order matches “$query”. Check the order number or try the customer name';
  }

  @override
  String get ordersEmptyTitle => 'You\'ve finished today\'s orders';

  @override
  String get ordersEmptyMessage =>
      'New orders assigned to you will show up here, and you\'ll get a notification';

  @override
  String get ordersShowPrevious => 'View past orders';

  @override
  String get ordersPreviousEmptyTitle => 'No past orders yet';

  @override
  String get ordersPreviousEmptyMessage =>
      'Orders you finish will show up here';

  @override
  String get ordersLoadError => 'Couldn\'t load your orders';

  @override
  String ordersToday(String date) {
    return 'Today · $date';
  }

  @override
  String ordersYesterday(String date) {
    return 'Yesterday · $date';
  }

  @override
  String get orderStatusWithCourier => 'With courier';

  @override
  String get orderStatusOnTheWay => 'On the way';

  @override
  String get orderStatusArrived => 'Arrived';

  @override
  String get orderStatusDelivered => 'Delivered';

  @override
  String get orderStatusNoAnswer => 'No answer';

  @override
  String get orderStatusRejected => 'Rejected';

  @override
  String get customerIndividual => 'Individual';

  @override
  String get customerBusiness => 'Business';

  @override
  String get customerIndividualFull => 'Individual (B2C)';

  @override
  String get customerBusinessFull => 'Business (B2B)';

  @override
  String orderItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String distanceKm(String distance) {
    return '$distance km';
  }

  @override
  String orderAddress(String district, String city) {
    return '$district, $city';
  }

  @override
  String get paymentCashOnDelivery => 'Cash on delivery';

  @override
  String get paymentBankTransfer => 'Bank transfer';

  @override
  String get paymentPaid => 'Paid';

  @override
  String get paymentCollectedCash => 'Collected in cash';

  @override
  String get paymentUnpaid => 'Unpaid';

  @override
  String orderDeliveredAt(String time) {
    return 'Delivered $time';
  }

  @override
  String orderLastAttemptAt(String time) {
    return 'Last attempt $time';
  }

  @override
  String orderRejectedAt(String time) {
    return 'Refused $time';
  }

  @override
  String orderTimeAndDate(String time, String date) {
    return '$time · $date';
  }

  @override
  String get ordersActiveKicker => 'Your current order · out for delivery';

  @override
  String ordersActiveMeta(String code, String district, String distance) {
    return '$code · $district · $distance';
  }

  @override
  String get ordersCollect => 'Collect';

  @override
  String get ordersContinueNavigation => 'Continue navigation';

  @override
  String get callCustomer => 'Call customer';

  @override
  String get callFailed => 'Couldn\'t start the call';

  @override
  String get mapsFailed => 'Couldn\'t open maps';

  @override
  String get orderDetailsTitle => 'Order details';

  @override
  String orderDetailsSubtitle(String code, String name) {
    return '$code · $name';
  }

  @override
  String get orderDetailsLoadError => 'Couldn\'t load the order';

  @override
  String get orderInfo => 'Order info';

  @override
  String get orderNumber => 'Order number';

  @override
  String get orderDateTime => 'Order date & time';

  @override
  String get orderDeliveryDateTime => 'Delivery date & time';

  @override
  String get orderStatus => 'Order status';

  @override
  String get orderCustomer => 'Customer details';

  @override
  String get customerName => 'Customer name';

  @override
  String get customerType => 'Customer type';

  @override
  String get customerPhone => 'Mobile number';

  @override
  String get customerLocation => 'Location';

  @override
  String get customerMap => 'Location map';

  @override
  String get openMap => 'Open map';

  @override
  String get nationalAddress => 'National address';

  @override
  String orderProducts(int count) {
    return 'Products ($count)';
  }

  @override
  String productQuantity(int quantity) {
    return 'Qty $quantity';
  }

  @override
  String productMeta(String category, int quantity) {
    return '$category · Qty $quantity';
  }

  @override
  String get productUnitPrice => 'each';

  @override
  String showAllProducts(int count) {
    return 'Show all products ($count)';
  }

  @override
  String get showFewerProducts => 'Show less';

  @override
  String get orderPayment => 'Payment';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get paymentStatus => 'Payment status';

  @override
  String get totalToCollect => 'Total to collect';

  @override
  String get totalCollected => 'Amount collected';

  @override
  String get orderTotal => 'Total';

  @override
  String get proofOfDelivery => 'Proof of delivery';

  @override
  String get proofHomePhoto => 'Home photo';

  @override
  String get proofOrderPhoto => 'Order photo';

  @override
  String get proofStorefrontPhoto => 'Storefront photo';

  @override
  String get proofInvoicePhoto => 'Signed invoice';

  @override
  String get proofCommunicationPhoto => 'Customer contact';

  @override
  String get proofReceiptPhoto => 'Transfer receipt';

  @override
  String get proofPhoto => 'Photo';

  @override
  String get goToCustomer => 'Go to customer';

  @override
  String get offlineMessage =>
      'Check your mobile data or Wi-Fi, then try again';

  @override
  String get ordersOfflineMessage =>
      'Check your mobile data or Wi-Fi. We\'ll load your orders as soon as you\'re back online.';

  @override
  String get serverErrorTitle => 'Couldn\'t load data';

  @override
  String get serverErrorMessage =>
      'The system isn\'t responding right now, and it\'s not your device. Try again in a moment, or contact your supervisor if it keeps happening.';

  @override
  String get ordersLoadingSubtitle => 'Loading today\'s orders…';

  @override
  String ordersOfflineBanner(String time) {
    return 'Offline · showing data saved at $time';
  }

  @override
  String get connectionRestored => 'Back online · data synced';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread',
      one: '1 unread',
      zero: 'All caught up',
    );
    return '$_temp0';
  }

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get markAllReadError => 'Couldn\'t update notifications';

  @override
  String get notificationsFilterAll => 'All';

  @override
  String get notificationsFilterOrders => 'Orders';

  @override
  String get notificationsFilterCollection => 'Collection';

  @override
  String get notificationsFilterAlerts => 'Alerts';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsYesterday => 'Yesterday';

  @override
  String get notificationsEmptyTitle => 'No notifications';

  @override
  String get notificationsEmptyMessage =>
      'New orders, schedule changes and collection updates will show up here as they arrive.';

  @override
  String get timeNow => 'Now';

  @override
  String minutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String get deliveryKickerReady => 'Ready for delivery';

  @override
  String get deliveryTitleReady => 'Head to the customer';

  @override
  String get deliveryKickerOnTheWay => 'On the way to the customer';

  @override
  String get deliveryTitleOnTheWay => 'Keep navigating to the customer';

  @override
  String get deliveryKickerArrived => 'You\'re at the customer';

  @override
  String deliveryKickerArrivedAt(String time) {
    return 'You\'re at the customer · $time';
  }

  @override
  String get deliveryTitleArrived => 'Hand over the order';

  @override
  String distanceMeters(String distance) {
    return '$distance m';
  }

  @override
  String get deliveryStartNavigation => 'Start navigation';

  @override
  String get deliveryStartHint =>
      'The order changes to “On the way” when you start';

  @override
  String get deliverySwipeToArrive => 'Swipe to confirm arrival';

  @override
  String get deliveryContinueNavigation => 'Continue navigation';

  @override
  String get deliveryDelivered => 'Delivered';

  @override
  String get deliveryFailed => 'Couldn\'t deliver';

  @override
  String get deliveryToCollect => 'To collect';

  @override
  String get deliveryNothingToCollect => 'Nothing to collect';

  @override
  String get deliveryFailedTitle => 'Why couldn\'t you deliver?';

  @override
  String get deliveryFailedText =>
      'Pick the reason so the operations team knows.';

  @override
  String get deliveryReasonsLoadError =>
      'Couldn\'t load the reasons. Try again.';

  @override
  String get photoOptional => 'Optional';

  @override
  String get deliveryFailedPhotosTitle => 'Photo proof';

  @override
  String get deliveryFailedPhotosHint =>
      'Take at least one photo of the door or the place';

  @override
  String get deliveryFailedPhotoPlace => 'Door or place';

  @override
  String get deliveryFailedPhotoExtra => 'Extra photo';

  @override
  String get deliveryFailedAction => 'Confirm';

  @override
  String get deliveryDoneToast => 'Order delivered';

  @override
  String get deliveryFailedToast => 'Failed delivery recorded';

  @override
  String get deliveryUpdateFailed => 'Couldn\'t update the order, try again';

  @override
  String get deliveryLoadError => 'Couldn\'t load the order';

  @override
  String get messageCustomer => 'Message the customer';

  @override
  String get whatsappFailed => 'Couldn\'t open WhatsApp';

  @override
  String get recenterMap => 'My location';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get handoverContinue => 'Continue';

  @override
  String get handoverStepCollect => 'Collection';

  @override
  String get handoverStepProof => 'Proof';

  @override
  String get handoverStepConfirm => 'Confirm';

  @override
  String get handoverCollectTitle => 'Collect payment';

  @override
  String get handoverCollectSubtitle => 'Unpaid · cash on delivery';

  @override
  String get handoverDueCollect => 'Amount to collect';

  @override
  String get handoverDueTransfer => 'Amount to transfer';

  @override
  String handoverDueMeta(String code, String name) {
    return '$code · $name';
  }

  @override
  String get handoverHowPaid => 'How did you receive the payment?';

  @override
  String get handoverCash => 'Cash';

  @override
  String get handoverCashHint => 'I received cash from the customer';

  @override
  String get handoverBankHint =>
      'The customer transferred to the company account';

  @override
  String get handoverCashTitle => 'Cash collection';

  @override
  String get handoverCashSubtitle => 'Enter the amount you actually received';

  @override
  String get handoverReceivedAmount => 'Amount received';

  @override
  String get handoverAmountMatch => 'Matches the amount due';

  @override
  String handoverAmountShort(String amount) {
    return '$amount less than due';
  }

  @override
  String handoverAmountOver(String amount) {
    return '$amount more than due · return the change';
  }

  @override
  String get handoverDifferenceNotice =>
      'The difference will show in your day summary when you hand the cash to the warehouse';

  @override
  String get handoverNoteLabel => 'Note (optional)';

  @override
  String get handoverNoteHint => 'Write the reason for the difference, if any…';

  @override
  String handoverNoteCounter(String count, String max) {
    return '$count / $max';
  }

  @override
  String get handoverContinueDifferent => 'Continue with a different amount';

  @override
  String get handoverBankTitle => 'Bank transfer';

  @override
  String get handoverBankSubtitle =>
      'Photograph the transfer receipt on the customer\'s phone';

  @override
  String get handoverReceiptPhoto => 'Transfer receipt photo';

  @override
  String get handoverProofTitle => 'Proof of delivery';

  @override
  String get handoverProofSubtitleIndividual =>
      'Individual customer · 2 photos required';

  @override
  String get handoverProofSubtitleBusiness =>
      'Business customer · 2 photos required';

  @override
  String get handoverProofTipIndividual =>
      'Photograph the order at handover, then the front of the house with its number clearly visible';

  @override
  String get handoverProofTipBusiness =>
      'Photograph the order at handover, then the storefront with its name visible, then the invoice signed by the receiver';

  @override
  String get handoverPhotoOrder => 'Order photo';

  @override
  String get handoverPhotoHouse => 'House photo';

  @override
  String get handoverPhotoStorefront => 'Storefront';

  @override
  String get handoverPhotoInvoice => 'Signed invoice';

  @override
  String get handoverTapToCapture => 'Tap to take a photo';

  @override
  String get handoverPhotoRequired => 'Required';

  @override
  String get handoverRetake => 'Retake';

  @override
  String get handoverConfirmTitle => 'Confirm delivery';

  @override
  String get handoverConfirmSubtitle =>
      'Review the details before closing the order';

  @override
  String get handoverSummary => 'Delivery summary';

  @override
  String get handoverCustomer => 'Customer';

  @override
  String get handoverCollected => 'Amount collected';

  @override
  String get handoverPrepaid => 'Paid in advance';

  @override
  String get handoverProofs => 'Delivery proofs';

  @override
  String get handoverEdit => 'Edit';

  @override
  String get handoverNoEditAfter => 'You can\'t make changes after confirming';

  @override
  String get handoverSwipeToConfirm => 'Swipe to confirm delivery';

  @override
  String get handoverSubmitFailed =>
      'Couldn\'t confirm the delivery, try again';

  @override
  String get handoverDoneTitle => 'Order delivered';

  @override
  String handoverDoneCollected(String code) {
    return '$code · Collected';
  }

  @override
  String handoverDonePrepaid(String code) {
    return '$code · Paid in advance';
  }

  @override
  String get handoverNextOrder => 'Your next order';

  @override
  String get handoverBackHome => 'Back to home';

  @override
  String get handoverCameraTitle => 'We need camera access';

  @override
  String get handoverCameraText =>
      'Proof of delivery needs a photo taken on the spot. Turn on the camera in your phone\'s settings, then come back to continue.';

  @override
  String get handoverNotNow => 'Not now';

  @override
  String handoverPhotosRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos left',
      one: '1 photo left',
    );
    return '$_temp0';
  }
}
