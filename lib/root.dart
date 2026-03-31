import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Feature/Home/presentation/Screens/Home.dart';
import 'package:tasteify/Feature/Favourite/presentation/Screen/FavScreen.dart';
import 'package:tasteify/Feature/Cart/Presentation/Screen/Cart.dart';
import 'package:tasteify/Feature/Settings/presentation/screens/settingView.dart';



class Root extends StatefulWidget {
  const Root({super.key});

  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {

  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const FavScreen(),
    const CartScreen(),
    const SettingView(),

  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: _screens[_selectedIndex],

      bottomNavigationBar: CurvedNavigationBar(
        index: _selectedIndex,
        backgroundColor: Colors.transparent,
        color: AppColors.darkerRed,
        buttonBackgroundColor: AppColors.primaryRed,
        height: MediaQuery.of(context).size.height * 0.1,
        animationDuration: const Duration(milliseconds: 300),
        items: [
          CurvedNavigationBarItem(
            child: Icon(
              Icons.home_outlined,
              size: 26.sp,
              color: Colors.white,
            ),
            label: 'الرئيسية',
            labelStyle: TextStyle(
              color: Colors.white,
              fontSize: 12.sp,
              fontFamily: 'Cairo',
            ),
          ),
          CurvedNavigationBarItem(
            child: Icon(
              Icons.favorite_outline_outlined,
              size: 26.sp,
              color: Colors.white,
            ),
            label: 'المفضلة',
            labelStyle: TextStyle(
              color: Colors.white,
              fontSize: 12.sp,
              fontFamily: 'Cairo',
            ),
          ),
          CurvedNavigationBarItem(
            child: Icon(
              Icons.shopping_cart_outlined,
              size: 26.sp,
              color: Colors.white,
            ),
            label: 'السلة',
            labelStyle: TextStyle(
              color: Colors.white,
              fontSize: 12.sp,
              fontFamily: 'Cairo',
            ),
          ),
          CurvedNavigationBarItem(
            child: Icon(
              Icons.settings_outlined,
              size: 26.sp,
              color: Colors.white,
            ),
            label: 'الاعدادات',
            labelStyle: TextStyle(
              color: Colors.white,
              fontSize: 12.sp,
              fontFamily: 'Cairo',
            ),
          ),

        ],

        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}