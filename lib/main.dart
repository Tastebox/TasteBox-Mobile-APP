import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/cache/cache_helper.dart';
import 'package:tasteify/Feature/Auth/ViewModel/auth_cubit.dart';
import 'package:tasteify/Feature/Cart/ViewModel/cubit/cart_cubit.dart';
import 'package:tasteify/Feature/Categories/ViewModel/cubit/categories_cubit.dart';
import 'package:tasteify/Feature/Favourite/ViewModel/Cubit/fav_cubit.dart';
import 'package:tasteify/Feature/Notification/ViewModel/Cubit/notification_cubit.dart';
import 'package:tasteify/Feature/Profile/modelView/Cubit/profile_cubit.dart';
import 'package:tasteify/Feature/address/viewModel/cubit/address_cubit.dart';
import 'package:tasteify/Feature/productdetails/viewmodel/cubit/product_details_cubit.dart';
import 'package:tasteify/Feature/productdetails/viewmodel/cubit/products_cubit.dart';
import 'package:tasteify/Feature/splash/splashScreen.dart';

// 1. Background message handler (Must be top-level)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Handling a background message: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  await CacheHelper().init();

  // 2. Setup Background Handling
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // 3. Request Permissions (Crucial for Android 13+)
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );

  print('User granted permission: ${settings.authorizationStatus}');

  // 4. Get FCM Token
  String? token = await messaging.getToken();
  print("FCM TOKEN: $token");

  // 5. Handle Foreground Messages
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('Got a message whilst in the foreground!');
    print('Message data: ${message.data}');

    if (message.notification != null) {
      print('Message also contained a notification: ${message.notification?.title}');
      // Here you would normally use flutter_local_notifications to show the notification
    }
  });

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      print("NEW FCM TOKEN: $newToken");
      // Note: context might not be available here directly in initState without a delay or builder
      // Better to handle this inside a BlocListener or a logic component
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => NotificationCubit()),
          BlocProvider(
            create: (context) => AuthCubit(context.read<NotificationCubit>()),
          ),
          BlocProvider(create: (_) => CategoriesCubit()),
          BlocProvider(create: (_) => ProductsCubit()),
          BlocProvider(create: (_) => ProductDetailsCubit()),
          BlocProvider(create: (_) => FavCubit()),
          BlocProvider(create: (_) => CartCubit()),
          BlocProvider(create: (_) => AddressCubit()),
          BlocProvider(create: (_) => ProfileCubit()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar', 'EG'),
          supportedLocales: const [
            Locale('ar', 'EG'),
            Locale('ar'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            );
          },
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
