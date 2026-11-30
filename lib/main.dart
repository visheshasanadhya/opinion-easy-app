import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:opinion_easy/controller/theme_controller.dart';
import 'package:opinion_easy/core/admob/admob.dart';
import 'package:opinion_easy/data/service/fcm_service.dart';
import 'package:opinion_easy/data/service/internet_monitor.dart';
import 'package:opinion_easy/data/service/streak_config_service.dart';
import 'package:opinion_easy/firebase_options.dart';
import 'package:opinion_easy/routes/page_path.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_constants.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (message.notification == null && message.data.isNotEmpty) {
    await FCMService.showNotificationFromBackground(message);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColor.scaffold,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final themeController = Get.put(ThemeController(), permanent: true);
  await themeController.initTheme();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FCMService.initializeLocalNotifications();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await InternetMonitor.init();

  // Fetch dynamic streak milestone config from admin settings (non-blocking)
  StreakConfigService.fetch().ignore();

  if (!kIsWeb) {
    await MobileAds.instance.initialize();
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        tagForChildDirectedTreatment: TagForChildDirectedTreatment.no,
      ),
    );
    Get.put<AdService>(AdService());
  }

  GestureBinding.instance.resamplingEnabled = true;

  // runApp(
  //   DevicePreview(
  //     enabled: !kReleaseMode,
  //     builder: (context) => const MyApp(),
  //   ),
  // );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    InternetMonitor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    return Obx(
      () => GetMaterialApp(
        title: 'Opinion Easy',
        debugShowCheckedModeBanner: false,
        enableLog: false,
        theme: AppTheme.lightTheme(context),
        darkTheme: AppTheme.darkTheme(context),
        themeMode: themeController.themeMode.value,
        getPages: pagePath,
      ),
    );
  }
}
