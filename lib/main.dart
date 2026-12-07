import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qatar_teachers/core/network/api_constant.dart';
import 'package:qatar_teachers/core/network/dio_helper.dart';
import 'package:qatar_teachers/core/router/app_router.dart';
import 'package:qatar_teachers/core/router/app_routes.dart';
import 'package:qatar_teachers/core/services/fcm_services.dart';
import 'package:qatar_teachers/core/widgets/app_snackbar.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Must be called before runApp. Loads the saved language (if any).
  await EasyLocalization.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  DioHelper.init(
    baseUrl: ApiConstants.baseUrl,
    enableLogger: true,
  );

  final container = ProviderContainer();

  // Initializes FCM, notification permissions,
  // foreground messages, background messages, and notification taps.
  await FcmService.instance.init(container);

  // Do not call registerToken() here.
  //
  // The user may not be logged in yet. Register the FCM token
  // after successful login, when the JWT has already been saved.

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      // Saves the selected language on the device (default is true).
      // Do NOT set startLocale here, it would override the saved language.
      saveLocale: true,
      child: UncontrolledProviderScope(
        container: container,
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Qatar Teachers',
      debugShowCheckedModeBanner: false,
      navigatorKey: FcmService.instance.navigatorKey,
      scaffoldMessengerKey: AppSnackBar.messengerKey,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRouter.generateRoute,

      // Localization
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
    );
  }
}