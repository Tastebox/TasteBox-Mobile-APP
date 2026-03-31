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

  final List<Widget> _screens = const [
    HomeScreen(),
    FavScreen(),
    CartScreen(),
    SettingView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: CurvedNavigationBar(
        index: _selectedIndex,
        backgroundColor: Colors.transparent,
        color: AppColors.darkerRed,
        buttonBackgroundColor: AppColors.primaryRed,
        height: 65.h,
        animationDuration: const Duration(milliseconds: 300),
        items: [
          _buildNavItem(Icons.home_outlined, 'الرئيسية'),
          _buildNavItem(Icons.favorite_outline_outlined, 'المفضلة'),
          _buildNavItem(Icons.shopping_cart_outlined, 'السلة'),
          _buildNavItem(Icons.settings_outlined, 'الاعدادات'),
        ],
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }

  CurvedNavigationBarItem _buildNavItem(IconData icon, String label) {
    return CurvedNavigationBarItem(
      child: Icon(
        icon,
        size: 24.sp,
        color: Colors.white,
      ),
      label: label,
      labelStyle: TextStyle(
        color: Colors.white,
        fontSize: 11.sp,
        fontFamily: 'Cairo',
      ),
    );
  }
}
