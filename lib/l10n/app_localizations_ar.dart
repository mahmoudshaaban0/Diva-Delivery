// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'ديفا درايفر';

  @override
  String get hello => 'مرحباً';

  @override
  String welcomeUser(String name) {
    return 'أهلاً، $name!';
  }

  @override
  String get arabic => 'العربيه';

  @override
  String get splashTagline => 'كل توصيلة في مكانها الصحيح';

  @override
  String splashFooter(String version) {
    return 'الإصدار $version · Expert Partners';
  }

  @override
  String get contactSupport => 'التواصل مع الدعم';

  @override
  String get supportSheetSubtitle => 'تواصل معنا بالهاتف أو البريد وسنساعدك';

  @override
  String get supportCall => 'اتصل بنا';

  @override
  String get supportEmail => 'راسلنا بالبريد';

  @override
  String get emailFailed => 'تعذّر فتح تطبيق البريد';

  @override
  String get loginWelcome => 'أهلاً بك، كابتن';

  @override
  String get loginSubtitle => 'سجّل دخولك لبدء يوم التوصيل';

  @override
  String get mobileNumber => 'رقم الجوال';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get phoneHint => '5X XXX XXXX';

  @override
  String get emailHint => 'name@company.com';

  @override
  String get passwordHint => 'أدخل كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get phoneInvalid => 'أدخل رقم جوال صحيحًا يبدأ بـ 5';

  @override
  String get emailInvalid => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get loginInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get otpSendFailed => 'تعذّر إرسال الرمز. تحقق من الرقم وحاول مرة أخرى';

  @override
  String get passwordRequired => 'أدخل كلمة المرور';

  @override
  String get secureConnection => 'اتصال آمن ومشفّر · بياناتك محمية';

  @override
  String get sendOtp => 'إرسال رمز التحقق';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get privacyNotice => 'بالمتابعة أنت توافق على';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get linkOpenFailed => 'تعذّر فتح الرابط';

  @override
  String get otpTitle => 'التحقق من الجوال';

  @override
  String get otpHeading => 'أدخل رمز التحقق';

  @override
  String get otpHeadingError => 'الرمز غير صحيح';

  @override
  String otpSentTo(int length) {
    return 'أرسلنا رمزًا من $length أرقام إلى';
  }

  @override
  String get resendIn => 'إعادة الإرسال خلال';

  @override
  String get otpNotReceived => 'لم يصلك الرمز؟';

  @override
  String get otpResend => 'إعادة إرسال الرمز';

  @override
  String get otpVerify => 'تحقّق ومتابعة';

  @override
  String get otpVerifyAgain => 'تحقّق مرة أخرى';

  @override
  String otpInvalidAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تبقّت $count محاولة',
      few: 'تبقّت $count محاولات',
      two: 'تبقّت محاولتان',
      one: 'تبقّت محاولة واحدة',
      zero: 'لم تتبقَّ محاولات',
    );
    return 'انتهت صلاحية الرمز أو أُدخل خطأً — $_temp0';
  }

  @override
  String get otpInvalid => 'انتهت صلاحية الرمز أو أُدخل خطأً';

  @override
  String get resetEmailNotFound => 'لا يوجد حساب مندوب بهذا البريد الإلكتروني';

  @override
  String get resetLinkSendError => 'تعذّر إرسال الرابط. حاول مرة أخرى';

  @override
  String get forgotPasswordTitle => 'استعادة كلمة المرور';

  @override
  String get forgotPasswordSubtitle =>
      'أدخل بريدك الإلكتروني المسجّل، وهنرسل لك رابط لتعيين كلمة مرور جديدة.';

  @override
  String get sendLink => 'إرسال الرابط';

  @override
  String get checkYourEmail => 'تحقق من بريدك';

  @override
  String resetLinkSentTo(String email, int minutes) {
    return 'أرسلنا رابط إعادة التعيين إلى $email. الرابط صالح لمدة $minutes دقيقة.';
  }

  @override
  String get backToSignIn => 'العودة لتسجيل الدخول';

  @override
  String get linkNotReceived => 'لم يصلك الرابط؟';

  @override
  String get resendLink => 'إعادة إرسال الرابط';

  @override
  String get noInternetConnection => 'لا يوجد اتصال بالإنترنت';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String stepOf(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get locationPermissionTitle => 'فعّل الوصول إلى موقعك';

  @override
  String get locationPermissionSubtitle =>
      'نحتاج موقعك لبدء اليوم وتوجيهك للعملاء بدقة';

  @override
  String get locationBenefitWarehouseTitle => 'بدء اليوم من المستودع';

  @override
  String get locationBenefitWarehouseSubtitle =>
      'نتحقق أنك داخل نطاق المستودع عند البدء';

  @override
  String get locationBenefitRouteTitle => 'أفضل مسار للتوصيل';

  @override
  String get locationBenefitRouteSubtitle => 'ترتيب الطلبات حسب أقرب عميل';

  @override
  String get locationBenefitTrackingTitle => 'متابعة لحظية للرحلة';

  @override
  String get locationBenefitTrackingSubtitle =>
      'تُحدَّث حالة الطلب تلقائيًا لفريق العمليات';

  @override
  String get permissionContinue => 'متابعة';

  @override
  String get locationDeniedTitle => 'الموقع مطلوب لبدء العمل';

  @override
  String get locationDeniedSubtitle =>
      'بدون إذن الموقع لا يمكن تسجيل بدء يومك أو توجيهك للعملاء';

  @override
  String get locationDeniedStepSettingsTitle => 'افتح إعدادات الجهاز';

  @override
  String get locationDeniedStepSettingsSubtitle =>
      'من زر «فتح الإعدادات» بالأسفل';

  @override
  String get locationDeniedStepAppTitle => 'الموقع ← Diva Drivers';

  @override
  String get locationDeniedStepAppSubtitle => 'اختر التطبيق من قائمة التطبيقات';

  @override
  String get locationDeniedStepWhileInUseTitle =>
      'اختر «أثناء استخدام التطبيق»';

  @override
  String get locationDeniedStepWhileInUseSubtitle =>
      'نستخدم موقعك فقط أثناء فتح التطبيق';

  @override
  String get locationPrivacyNote =>
      'نستخدم موقعك أثناء ساعات العمل فقط، ولا نشاركه مع العملاء';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get cameraPermissionTitle => 'الكاميرا والصور';

  @override
  String get cameraPermissionSubtitle =>
      'لتوثيق التسليم بسرعة دون مغادرة التطبيق';

  @override
  String get cameraBenefitProofTitle => 'صورة إثبات التسليم';

  @override
  String get cameraBenefitProofSubtitle => 'التقط صورة الطلب عند باب العميل';

  @override
  String get cameraBenefitCallLogTitle => 'لقطة سجل المكالمات';

  @override
  String get cameraBenefitCallLogSubtitle =>
      'ارفع لقطة شاشة عند تعذّر الوصول للعميل';

  @override
  String get later => 'لاحقًا';

  @override
  String get homeDayNotStarted => 'لم تبدأ يومك بعد';

  @override
  String get homeDayStarted => 'يومك بدأ، بالتوفيق';

  @override
  String homeDayStartedAt(String time) {
    return 'بدأ يومك · $time';
  }

  @override
  String get homeTotalCollected => 'إجمالي المحصّل';

  @override
  String get homeTotalOrders => 'إجمالي الطلبات';

  @override
  String get orderStatusCancelled => 'ملغاة';

  @override
  String get orderStatusCompleted => 'مكتملة';

  @override
  String get orderStatusNew => 'جديدة';

  @override
  String get orderStatusWithCaptain => 'مع الكابتن';

  @override
  String get homeAnnouncements => 'إعلانات الإدارة';

  @override
  String countOf(int current, int total) {
    return '$current من $total';
  }

  @override
  String get inRange => 'داخل النطاق';

  @override
  String get outOfRange => 'خارج النطاق';

  @override
  String get swipeToStartDay => 'اسحب لبدء اليوم';

  @override
  String get checkingLocation => 'جارٍ التحقق من موقعك…';

  @override
  String get noOrdersToStartDay => 'لا توجد طلبات لبدء اليوم';

  @override
  String get noOrdersHint => 'سنرسل لك إشعارًا فور إسناد طلبات جديدة لك';

  @override
  String get deliveredToday => 'تم التسليم اليوم';

  @override
  String get viewOrders => 'عرض الطلبات';

  @override
  String get outOfRangeTitle => 'أنت خارج نطاق المستودع';

  @override
  String outOfRangeSubtitle(String warehouse) {
    return 'اقترب من «$warehouse» ثم حاول مرة أخرى لبدء يومك';
  }

  @override
  String distanceFromWarehouse(String distance) {
    return 'تبعد $distance كم عن المستودع';
  }

  @override
  String get youAreHere => 'أنت هنا';

  @override
  String get openDirections => 'فتح الاتجاهات';

  @override
  String get dayStartedTitle => 'بدأ يومك بنجاح';

  @override
  String dayStartedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استلمت $count طلبًا وأصبحت جميعها «مع الكابتن». بالتوفيق!',
      few: 'استلمت $count طلبات وأصبحت جميعها «مع الكابتن». بالتوفيق!',
      two: 'استلمت طلبين وأصبحا «مع الكابتن». بالتوفيق!',
      one: 'استلمت طلبًا واحدًا وأصبح «مع الكابتن». بالتوفيق!',
    );
    return '$_temp0';
  }

  @override
  String get summaryWarehouse => 'المستودع';

  @override
  String get summaryStartTime => 'وقت البدء';

  @override
  String get summaryOrders => 'الطلبات';

  @override
  String ordersWithCaptain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلبًا · مع الكابتن',
      few: '$count طلبات · مع الكابتن',
      two: 'طلبان · مع الكابتن',
      one: 'طلب واحد · مع الكابتن',
    );
    return '$_temp0';
  }

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navOrders => 'الطلبات';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get locationUnavailable =>
      'تعذّر تحديد موقعك. تأكد من تشغيل الموقع وحاول مرة أخرى.';

  @override
  String get homeNoWarehouse => 'لم يُحدَّد مستودع';

  @override
  String get homeLoadError => 'تعذّر تحميل بيانات يومك';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get profileSubtitle => 'حسابك وإعدادات التطبيق';

  @override
  String profileCaption(String code) {
    return 'كابتن توصيل · $code';
  }

  @override
  String get profileOnDuty => 'في الخدمة';

  @override
  String get profileOffDuty => 'خارج الخدمة';

  @override
  String get profilePersonalInfo => 'المعلومات الشخصية';

  @override
  String get profileLanguage => 'اللغة';

  @override
  String get profileLocationPermission => 'إذن الموقع';

  @override
  String get locationAccessWhileInUse => 'أثناء الاستخدام';

  @override
  String get locationAccessOff => 'غير مفعّل';

  @override
  String get profileSupport => 'الدعم والمساعدة';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String appVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get profileLoadError => 'تعذّر تحميل الملف الشخصي';

  @override
  String get changePhoto => 'تغيير الصورة';

  @override
  String get personalInfoSubtitle => 'بياناتك المسجّلة لدى الشركة';

  @override
  String get personalInfoReadOnly =>
      'البيانات للعرض فقط · لتعديلها تواصل مع المشرف';

  @override
  String get personalInfoBasic => 'البيانات الأساسية';

  @override
  String get personalInfoName => 'الاسم';

  @override
  String get personalInfoCode => 'رقم الكابتن';

  @override
  String get personalInfoPhone => 'رقم الجوال';

  @override
  String get personalInfoEmail => 'البريد الإلكتروني';

  @override
  String get personalInfoWork => 'بيانات العمل';

  @override
  String get personalInfoWarehouse => 'المستودع';

  @override
  String get personalInfoSupervisor => 'المشرف';

  @override
  String get personalInfoVehicle => 'المركبة';

  @override
  String get personalInfoJoined => 'تاريخ الانضمام';

  @override
  String get copied => 'تم النسخ';

  @override
  String get photoSheetTitle => 'صورة الملف الشخصي';

  @override
  String get photoSheetSubtitle => 'تظهر للمشرف وللعميل عند التوصيل';

  @override
  String get photoTake => 'التقاط صورة';

  @override
  String get photoChoose => 'اختيار من المعرض';

  @override
  String get photoDelete => 'حذف الصورة';

  @override
  String get photoUpdated => 'تم تحديث الصورة';

  @override
  String get photoRemoved => 'تم حذف الصورة';

  @override
  String get photoUpdateError => 'تعذّر تحديث الصورة';

  @override
  String get personalInfoNotAssigned => 'غير محدد';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get languageSubtitle => 'لغة واجهة التطبيق';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get profileTheme => 'المظهر';

  @override
  String get themeSubtitle => 'مظهر واجهة التطبيق';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get logoutTitle => 'تسجيل الخروج؟';

  @override
  String get logoutSubtitle =>
      'سيتوقف تتبع موقعك ولن تصلك طلبات جديدة حتى تسجّل الدخول مرة أخرى.';

  @override
  String get logoutOpenOrdersTitle => 'لديك طلبات مفتوحة';

  @override
  String logoutOpenOrdersSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب قيد التوصيل',
      few: '$count طلبات قيد التوصيل',
      two: 'طلبان قيد التوصيل',
      one: 'طلب واحد قيد التوصيل',
    );
    return 'عندك $_temp0 ومبالغ لم تُسلَّم للمستودع. لو خرجت هيتوقف تتبع موقعك ولن تصلك طلبات جديدة.';
  }

  @override
  String get logoutError => 'تعذّر تسجيل الخروج';

  @override
  String get languageSaveError => 'تعذّر حفظ اللغة';

  @override
  String get ordersTitle => 'الطلبات';

  @override
  String ordersCurrentSubtitle(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب',
      many: '$count طلبًا',
      few: '$count طلبات',
      two: 'طلبان',
      one: 'طلب واحد',
    );
    return '$_temp0 · $date';
  }

  @override
  String ordersPreviousSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب سابق',
      many: '$count طلبًا سابقًا',
      few: '$count طلبات سابقة',
      two: 'طلبان سابقان',
      one: 'طلب سابق واحد',
      zero: 'لا توجد طلبات سابقة',
    );
    return '$_temp0';
  }

  @override
  String get ordersNoCurrentSubtitle => 'لا توجد طلبات حالية';

  @override
  String get ordersSearchHint => 'ابحث برقم الطلب أو اسم العميل';

  @override
  String get ordersClearSearch => 'مسح البحث';

  @override
  String ordersTabCurrent(int count) {
    return 'الحالية ($count)';
  }

  @override
  String get ordersTabPrevious => 'السابقة';

  @override
  String get ordersSortTitle => 'ترتيب الطلبات';

  @override
  String get ordersSortNearest => 'الأقرب إليك';

  @override
  String get ordersSortNewest => 'الأحدث إسنادًا';

  @override
  String get ordersSortOldest => 'الأقدم إسنادًا';

  @override
  String get ordersSortStatus => 'حسب الحالة';

  @override
  String get ordersApply => 'تطبيق';

  @override
  String ordersOthersSorted(String sort) {
    String _temp0 = intl.Intl.selectLogic(sort, {
      'nearest': 'الأقرب إليك',
      'newest': 'الأحدث إسنادًا',
      'oldest': 'الأقدم إسنادًا',
      'other': 'الحالة',
    });
    return 'باقي الطلبات · مرتّبة حسب $_temp0';
  }

  @override
  String ordersAllSorted(String sort) {
    String _temp0 = intl.Intl.selectLogic(sort, {
      'nearest': 'الأقرب إليك',
      'newest': 'الأحدث إسنادًا',
      'oldest': 'الأقدم إسنادًا',
      'other': 'الحالة',
    });
    return 'الطلبات · مرتّبة حسب $_temp0';
  }

  @override
  String ordersSearchResults(int count, String tab) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
    );
    String _temp1 = intl.Intl.selectLogic(tab, {
      'current': 'الطلبات الحالية',
      'other': 'الطلبات السابقة',
    });
    return '$_temp0 في $_temp1';
  }

  @override
  String get ordersNoResultsTitle => 'لا توجد نتائج';

  @override
  String ordersNoResultsMessage(String query) {
    return 'لا يوجد طلب يطابق «$query». تأكد من رقم الطلب أو جرّب اسم العميل';
  }

  @override
  String get ordersEmptyTitle => 'أنهيت طلبات اليوم';

  @override
  String get ordersEmptyMessage =>
      'ستظهر هنا أي طلبات جديدة تُسند إليك، وستصلك إشعارات بها';

  @override
  String get ordersShowPrevious => 'عرض الطلبات السابقة';

  @override
  String get ordersPreviousEmptyTitle => 'لا توجد طلبات سابقة';

  @override
  String get ordersPreviousEmptyMessage => 'ستظهر هنا الطلبات التي تنهيها';

  @override
  String get ordersLoadError => 'تعذّر تحميل الطلبات';

  @override
  String ordersToday(String date) {
    return 'اليوم · $date';
  }

  @override
  String ordersYesterday(String date) {
    return 'أمس · $date';
  }

  @override
  String get orderStatusWithCourier => 'مع الكابتن';

  @override
  String get orderStatusOnTheWay => 'في الطريق';

  @override
  String get orderStatusArrived => 'تم الوصول';

  @override
  String get orderStatusDelivered => 'تم التسليم';

  @override
  String get orderStatusNoAnswer => 'لم يتم الرد';

  @override
  String get orderStatusRejected => 'مرفوض';

  @override
  String get customerIndividual => 'أفراد';

  @override
  String get customerBusiness => 'شركات';

  @override
  String get customerIndividualFull => 'أفراد (B2C)';

  @override
  String get customerBusinessFull => 'شركات (B2B)';

  @override
  String orderItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج',
      many: '$count منتجًا',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
    );
    return '$_temp0';
  }

  @override
  String distanceKm(String distance) {
    return '$distance كم';
  }

  @override
  String orderAddress(String district, String city) {
    return '$district، $city';
  }

  @override
  String get paymentCashOnDelivery => 'الدفع عند الاستلام';

  @override
  String get paymentBankTransfer => 'تحويل بنكي';

  @override
  String get paymentPaid => 'مدفوع';

  @override
  String get paymentCollectedCash => 'تم التحصيل نقدًا';

  @override
  String get paymentUnpaid => 'غير مدفوع';

  @override
  String orderDeliveredAt(String time) {
    return 'تم التسليم $time';
  }

  @override
  String orderLastAttemptAt(String time) {
    return 'آخر محاولة $time';
  }

  @override
  String orderRejectedAt(String time) {
    return 'رُفض $time';
  }

  @override
  String orderTimeAndDate(String time, String date) {
    return '$time · $date';
  }

  @override
  String get ordersActiveKicker => 'طلبك الحالي · قيد التوصيل';

  @override
  String ordersActiveMeta(String code, String district, String distance) {
    return '$code · $district · $distance';
  }

  @override
  String get ordersCollect => 'تحصيل';

  @override
  String get ordersContinueNavigation => 'تابع على الخريطة';

  @override
  String get callCustomer => 'اتصال بالعميل';

  @override
  String get callFailed => 'تعذّر بدء الاتصال';

  @override
  String get mapsFailed => 'تعذّر فتح الخرائط';

  @override
  String get orderDetailsTitle => 'تفاصيل الطلب';

  @override
  String orderDetailsSubtitle(String code, String name) {
    return '$code · $name';
  }

  @override
  String get orderDetailsLoadError => 'تعذّر تحميل الطلب';

  @override
  String get orderInfo => 'معلومات الطلب';

  @override
  String get orderNumber => 'رقم الطلب';

  @override
  String get orderDateTime => 'تاريخ ووقت الطلب';

  @override
  String get orderDeliveryDateTime => 'تاريخ ووقت التسليم';

  @override
  String get orderStatus => 'حالة الطلب';

  @override
  String get orderCustomer => 'بيانات العميل';

  @override
  String get customerName => 'اسم العميل';

  @override
  String get customerType => 'نوع العميل';

  @override
  String get customerPhone => 'رقم الجوال';

  @override
  String get customerLocation => 'الموقع';

  @override
  String get customerMap => 'خريطة الموقع';

  @override
  String get openMap => 'فتح الخريطة';

  @override
  String get nationalAddress => 'العنوان الوطني';

  @override
  String orderProducts(int count) {
    return 'المنتجات ($count)';
  }

  @override
  String productQuantity(int quantity) {
    return 'الكمية $quantity';
  }

  @override
  String productMeta(String category, int quantity) {
    return '$category · الكمية $quantity';
  }

  @override
  String get productUnitPrice => 'للوحدة';

  @override
  String showAllProducts(int count) {
    return 'عرض كل المنتجات ($count)';
  }

  @override
  String get showFewerProducts => 'عرض أقل';

  @override
  String get orderPayment => 'الدفع';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get paymentStatus => 'حالة الدفع';

  @override
  String get totalToCollect => 'الإجمالي المطلوب تحصيله';

  @override
  String get totalCollected => 'المبلغ المحصّل';

  @override
  String get orderTotal => 'الإجمالي';

  @override
  String get proofOfDelivery => 'إثبات التسليم';

  @override
  String get proofHomePhoto => 'صورة المنزل';

  @override
  String get proofOrderPhoto => 'صورة الطلب';

  @override
  String get proofStorefrontPhoto => 'صورة واجهة المحل';

  @override
  String get proofInvoicePhoto => 'الفاتورة الموقّعة';

  @override
  String get proofCommunicationPhoto => 'التواصل مع العميل';

  @override
  String get proofReceiptPhoto => 'إيصال التحويل';

  @override
  String get proofPhoto => 'صورة';

  @override
  String get goToCustomer => 'الذهاب للعميل';

  @override
  String get offlineMessage =>
      'تحقق من بيانات الجوال أو الواي فاي، ثم حاول مرة أخرى.';

  @override
  String get ordersOfflineMessage =>
      'تحقق من بيانات الجوال أو الواي فاي، وسنحمّل طلباتك تلقائيًا فور عودة الاتصال.';

  @override
  String get serverErrorTitle => 'تعذّر تحميل البيانات';

  @override
  String get serverErrorMessage =>
      'النظام لا يستجيب حاليًا والمشكلة ليست من جهازك. حاول مرة أخرى بعد قليل، أو تواصل مع المشرف إذا تكرر الأمر.';

  @override
  String get ordersLoadingSubtitle => 'جارٍ تحميل طلبات اليوم…';

  @override
  String ordersOfflineBanner(String time) {
    return 'غير متصل · تعرض آخر بيانات محفوظة $time';
  }

  @override
  String get connectionRestored => 'عاد الاتصال · تمت مزامنة البيانات';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count غير مقروءة',
      many: '$count غير مقروءة',
      few: '$count غير مقروءة',
      two: 'إشعاران غير مقروءين',
      one: 'إشعار واحد غير مقروء',
      zero: 'لا توجد إشعارات غير مقروءة',
    );
    return '$_temp0';
  }

  @override
  String get markAllRead => 'تعليم الكل كمقروء';

  @override
  String get markAllReadError => 'تعذّر تحديث الإشعارات';

  @override
  String get notificationsFilterAll => 'الكل';

  @override
  String get notificationsFilterOrders => 'الطلبات';

  @override
  String get notificationsFilterCollection => 'التحصيل';

  @override
  String get notificationsFilterAlerts => 'التنبيهات';

  @override
  String get notificationsToday => 'اليوم';

  @override
  String get notificationsYesterday => 'أمس';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات';

  @override
  String get notificationsEmptyMessage =>
      'ستظهر هنا الطلبات الجديدة وتحديثات الجدولة والتحصيل فور وصولها.';

  @override
  String get timeNow => 'الآن';

  @override
  String minutesAgo(int count) {
    return 'قبل $count د';
  }

  @override
  String get deliveryKickerReady => 'طلب جاهز للتوصيل';

  @override
  String get deliveryTitleReady => 'توجّه إلى العميل';

  @override
  String get deliveryKickerOnTheWay => 'في الطريق إلى العميل';

  @override
  String get deliveryTitleOnTheWay => 'اتبع الخريطة إلى العميل';

  @override
  String get deliveryKickerArrived => 'وصلت لموقع العميل';

  @override
  String deliveryKickerArrivedAt(String time) {
    return 'وصلت لموقع العميل · $time';
  }

  @override
  String get deliveryTitleArrived => 'سلّم الطلب للعميل';

  @override
  String distanceMeters(String distance) {
    return '$distance م';
  }

  @override
  String get deliveryStartNavigation => 'افتح الخريطة';

  @override
  String get deliveryStartHint => 'يتحوّل الطلب إلى «في الطريق» عند البدء';

  @override
  String get deliverySwipeToArrive => 'اسحب لتأكيد الوصول';

  @override
  String get deliveryContinueNavigation => 'تابع على الخريطة';

  @override
  String get deliveryDelivered => 'تم التسليم';

  @override
  String get deliveryFailed => 'تعذّر التسليم';

  @override
  String get deliveryToCollect => 'المطلوب تحصيله';

  @override
  String get deliveryNothingToCollect => 'لا يوجد تحصيل';

  @override
  String get deliveryFailedTitle => 'لماذا تعذّر التسليم؟';

  @override
  String get deliveryFailedText => 'اختر السبب ليصل لفريق العمليات.';

  @override
  String get deliveryReasonsLoadError => 'تعذّر تحميل الأسباب. حاول مرة أخرى.';

  @override
  String get photoOptional => 'اختيارية';

  @override
  String get deliveryFailedPhotosTitle => 'إثبات المحاولة';

  @override
  String get deliveryFailedPhotosHint =>
      'التقط صورة واحدة على الأقل للباب أو المكان';

  @override
  String get deliveryFailedPhotoPlace => 'الباب أو المكان';

  @override
  String get deliveryFailedPhotoExtra => 'صورة إضافية';

  @override
  String get deliveryFailedAction => 'تأكيد';

  @override
  String get deliveryDoneToast => 'تم تسليم الطلب';

  @override
  String get deliveryFailedToast => 'تم تسجيل تعذّر التسليم';

  @override
  String get deliveryUpdateFailed => 'تعذّر تحديث حالة الطلب، حاول مرة أخرى';

  @override
  String get deliveryLoadError => 'تعذّر تحميل الطلب';

  @override
  String get messageCustomer => 'مراسلة العميل';

  @override
  String get whatsappFailed => 'تعذّر فتح واتساب';

  @override
  String get recenterMap => 'موقعي';

  @override
  String get close => 'إغلاق';

  @override
  String get back => 'رجوع';

  @override
  String get handoverContinue => 'متابعة';

  @override
  String get handoverStepCollect => 'التحصيل';

  @override
  String get handoverStepProof => 'إثبات التسليم';

  @override
  String get handoverStepConfirm => 'التأكيد';

  @override
  String get handoverCollectTitle => 'تحصيل المبلغ';

  @override
  String get handoverCollectSubtitle => 'الطلب غير مدفوع · الدفع عند الاستلام';

  @override
  String get handoverDueCollect => 'المطلوب تحصيله';

  @override
  String get handoverDueTransfer => 'المطلوب تحويله';

  @override
  String handoverDueMeta(String code, String name) {
    return '$code · $name';
  }

  @override
  String get handoverHowPaid => 'كيف استلمت المبلغ؟';

  @override
  String get handoverCash => 'نقدًا';

  @override
  String get handoverCashHint => 'استلمت المبلغ كاش من العميل';

  @override
  String get handoverBankHint => 'العميل حوّل المبلغ لحساب الشركة';

  @override
  String get handoverCashTitle => 'التحصيل نقدًا';

  @override
  String get handoverCashSubtitle => 'أدخل المبلغ الذي استلمته فعليًا';

  @override
  String get handoverReceivedAmount => 'المبلغ المستلم';

  @override
  String get handoverAmountMatch => 'يطابق المبلغ المطلوب';

  @override
  String handoverAmountShort(String amount) {
    return 'أقل من المطلوب بـ $amount';
  }

  @override
  String handoverAmountOver(String amount) {
    return 'أكثر من المطلوب بـ $amount · أرجع الباقي';
  }

  @override
  String get handoverDifferenceNotice =>
      'سيظهر الفرق في ملخص يومك عند تسليم المبالغ للمستودع';

  @override
  String get handoverNoteLabel => 'ملاحظة (اختياري)';

  @override
  String get handoverNoteHint => 'اكتب سبب الفرق إن وجد…';

  @override
  String handoverNoteCounter(String count, String max) {
    return '$count / $max';
  }

  @override
  String get handoverContinueDifferent => 'متابعة بمبلغ مختلف';

  @override
  String get handoverBankTitle => 'التحويل البنكي';

  @override
  String get handoverBankSubtitle => 'صوّر إيصال التحويل من جوال العميل';

  @override
  String get handoverReceiptPhoto => 'صورة إيصال التحويل';

  @override
  String get handoverProofTitle => 'إثبات التسليم';

  @override
  String get handoverProofSubtitleIndividual => 'عميل أفراد · صورتان مطلوبتان';

  @override
  String get handoverProofSubtitleBusiness => 'عميل شركات · صورتان مطلوبتان';

  @override
  String get handoverProofTipIndividual =>
      'صوّر الطلب عند التسليم، ثم واجهة المنزل بحيث يظهر رقمه بوضوح';

  @override
  String get handoverProofTipBusiness =>
      'صوّر الطلب عند التسليم، ثم واجهة المحل بحيث يظهر اسمه، ثم الفاتورة بعد توقيع المستلم';

  @override
  String get handoverPhotoOrder => 'صورة الطلب';

  @override
  String get handoverPhotoHouse => 'صورة المنزل';

  @override
  String get handoverPhotoStorefront => 'واجهة المحل';

  @override
  String get handoverPhotoInvoice => 'الفاتورة الموقّعة';

  @override
  String get handoverTapToCapture => 'اضغط للتصوير';

  @override
  String get handoverPhotoRequired => 'مطلوبة';

  @override
  String get handoverRetake => 'إعادة';

  @override
  String get handoverConfirmTitle => 'تأكيد التسليم';

  @override
  String get handoverConfirmSubtitle => 'راجع البيانات قبل إغلاق الطلب';

  @override
  String get handoverSummary => 'ملخص التسليم';

  @override
  String get handoverCustomer => 'العميل';

  @override
  String get handoverCollected => 'المبلغ المحصّل';

  @override
  String get handoverPrepaid => 'مدفوع مسبقًا';

  @override
  String get handoverProofs => 'إثباتات التسليم';

  @override
  String get handoverEdit => 'تعديل';

  @override
  String get handoverNoEditAfter => 'لا يمكن التعديل بعد التأكيد';

  @override
  String get handoverSwipeToConfirm => 'اسحب لتأكيد التسليم';

  @override
  String get handoverSubmitFailed => 'تعذّر تأكيد التسليم، حاول مرة أخرى';

  @override
  String get handoverDoneTitle => 'تم تسليم الطلب';

  @override
  String handoverDoneCollected(String code) {
    return '$code · تم تحصيل';
  }

  @override
  String handoverDonePrepaid(String code) {
    return '$code · مدفوع مسبقًا';
  }

  @override
  String get handoverNextOrder => 'طلبك التالي';

  @override
  String get handoverBackHome => 'العودة للرئيسية';

  @override
  String get handoverCameraTitle => 'نحتاج الوصول للكاميرا';

  @override
  String get handoverCameraText =>
      'إثبات التسليم يتطلب تصوير الطلب مباشرة. فعّل الكاميرا من إعدادات الجوال ثم ارجع للمتابعة.';

  @override
  String get handoverNotNow => 'ليس الآن';

  @override
  String handoverPhotosRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صورة متبقية',
      few: '$count صور متبقية',
      two: 'صورتان متبقيتان',
      one: 'صورة واحدة متبقية',
    );
    return '$_temp0';
  }
}
