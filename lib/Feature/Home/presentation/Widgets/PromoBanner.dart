import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';

class PromoBanner extends StatelessWidget {
  const PromoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 180.h,
      margin: EdgeInsets.symmetric(vertical: 10.h),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24.r),
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryRed,
                  AppColors.darkerRed,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryRed.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
          ),
          
          // Decorative Background Circles
          Positioned(
            top: -30.h,
            left: -30.w,
            child: CircleAvatar(
              radius: 60.r,
              backgroundColor: Colors.white.withOpacity(0.08),
            ),
          ),
          Positioned(
            bottom: -20.h,
            right: 100.w,
            child: CircleAvatar(
              radius: 40.r,
              backgroundColor: Colors.white.withOpacity(0.05),
            ),
          ),

          Row(
            children: [
              Expanded(
                flex: 6,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 20.h, 10.w, 20.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700).withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          'عرض خاص',
                          style: AppTextStyles.bodyStyle.copyWith(
                            fontSize: 10.sp,
                            color: Colors.black,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      
                      Text(
                        'اكتشف نكهات جديدة\nكل يوم مع Tasteify',
                        style: AppTextStyles.subtitleStyle.copyWith(
                          fontSize: 18.sp,
                          color: Colors.white,
                          height: 1.2,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'خصم يصل إلى',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 10.sp,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                              Text(
                                '30%',
                                style: AppTextStyles.titleStyle.copyWith(
                                  fontSize: 24.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            child: InkWell(
                              onTap: () {},
                              borderRadius: BorderRadius.circular(12.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                                child: Text(
                                  'اطلب الآن',
                                  style: AppTextStyles.bodyStyle.copyWith(
                                    fontSize: 12.sp,
                                    color: AppColors.primaryRed,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              // Image Content
              Expanded(
                flex: 4,
                child: Container(
                  padding: EdgeInsets.only(right: 16.w),
                  child: Hero(
                    tag: 'promo_image',
                    child: Transform.scale(
                      scale: 1.2,
                      child: Image.asset(
                        'assets/unsplash_08bOYnH_r_E.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.fastfood,
                          size: 60.sp,
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
