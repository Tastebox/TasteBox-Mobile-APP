import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/cache/cache_helper.dart';
import 'package:tasteify/Feature/Cart/ViewModel/cubit/cart_cubit.dart';
import 'package:tasteify/Feature/Categories/ViewModel/cubit/categories_cubit.dart';
import 'package:tasteify/Feature/Favourite/ViewModel/Cubit/fav_cubit.dart';
import 'package:tasteify/Feature/Profile/modelView/Cubit/profile_cubit.dart';
import 'package:tasteify/Feature/address/viewModel/cubit/address_cubit.dart';
import 'package:tasteify/Feature/productdetails/viewmodel/cubit/product_details_cubit.dart';
import 'package:tasteify/Feature/productdetails/viewmodel/cubit/products_cubit.dart';
import 'package:tasteify/Feature/splash/splashScreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await CacheHelper().init();
  String? token = await FirebaseMessaging.instance.getToken();
  print("FCM TOKEN: $token");

  FirebaseMessaging.onMessage.listen((message) {
  print("Notification: ${message.notification?.title}");
  });
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => CategoriesCubit()),
          BlocProvider(create: (_) => ProductsCubit()),
          BlocProvider(create: (_) => ProductDetailsCubit()),
          BlocProvider(create: (_) => FavCubit()),
          BlocProvider(create: (_) => CartCubit()),
          BlocProvider(create: (_) => AddressCubit()),
          BlocProvider(create: (_) => ProfileCubit()..getProfile()),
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
