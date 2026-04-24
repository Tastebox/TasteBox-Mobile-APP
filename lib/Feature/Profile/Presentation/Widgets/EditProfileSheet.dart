// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:tasteify/Core/utils/colors.dart';
// import 'package:tasteify/Feature/Profile/modelView/Cubit/profile_cubit.dart';
//
// class EditProfileSheet {
//   static void show(BuildContext context, ProfileLoaded profileState) {
//     final firstNameController = TextEditingController(text: profileState.firstName);
//     final lastNameController = TextEditingController(text: profileState.lastName);
//     final emailController = TextEditingController(text: profileState.email);
//     final phoneController = TextEditingController(text: profileState.phoneNumber);
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) {
//         return Padding(
//           padding: EdgeInsets.only(
//             bottom: MediaQuery.of(context).viewInsets.bottom,
//           ),
//           child: Container(
//             padding: EdgeInsets.all(16.w),
//             decoration: const BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//             ),
//             child: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   _buildDragHandle(),
//                   SizedBox(height: 20.h),
//                   _buildTextField("الاسم الاول", firstNameController),
//                   _buildTextField("الاسم الاخير", lastNameController),
//                   _buildTextField("الايميل", emailController),
//                   _buildTextField("رقم الموبايل", phoneController),
//                   SizedBox(height: 20.h),
//                   _buildSaveButton(
//                     context,
//                     firstNameController,
//                     lastNameController,
//                     emailController,
//                     phoneController,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   static Widget _buildDragHandle() {
//     return Container(
//       width: 50,
//       height: 5,
//       decoration: BoxDecoration(
//         color: Colors.grey[300],
//         borderRadius: BorderRadius.circular(10),
//       ),
//     );
//   }
//
//   static Widget _buildTextField(String label, TextEditingController controller) {
//     return Padding(
//       padding: EdgeInsets.only(bottom: 12.h),
//       child: TextField(
//         controller: controller,
//         decoration: InputDecoration(
//           labelText: label,
//           focusedBorder: OutlineInputBorder(
//             borderSide: BorderSide(color: AppColors.primaryRed),
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//         ),
//       ),
//     );
//   }
//
//   static Widget _buildSaveButton(
//       BuildContext context,
//       TextEditingController firstNameController,
//       TextEditingController lastNameController,
//       TextEditingController emailController,
//       TextEditingController phoneController,
//       ) {
//     return SizedBox(
//       width: double.infinity,
//       height: 50.h,
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: AppColors.primaryRed,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12.r),
//           ),
//         ),
//         onPressed: () async {
//           await context.read<ProfileCubit>().updateProfile(
//             firstName: firstNameController.text,
//             lastName: lastNameController.text,
//             userName: emailController.text,
//             phoneNumber: phoneController.text,
//           );
//           Navigator.pop(context);
//         },
//         child: const Text(
//           "حفظ التعديلات",
//           style: TextStyle(color: Colors.white),
//         ),
//       ),
//     );
//   }
// }