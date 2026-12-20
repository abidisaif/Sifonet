import 'package:sifonet/core/constant/color.dart';
import 'package:flutter/material.dart';

class CustomButtonAppBar extends StatelessWidget {
  final void Function()? onPressed;
  final String textbutton;
  final IconData icondata;
  final bool? active;
  const CustomButtonAppBar({
    Key? key,
    required this.textbutton,
    required this.icondata,
    required this.onPressed,
    required this.active,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      // 1. تم حذف الـ Padding العمودي من هنا
      child: Column(
        // 2. هذا يضمن أن العمود يتمركز عمودياً في المساحة المتاحة
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icondata,
            size: 24, // تحديد حجم ثابت للأيقونة
            color: active == true ? AppColor.primaryColor : Colors.grey[700],
          ),
          // 3. تم حذف الـ SizedBox من هنا لتقليل الارتفاع
          //Text(
          // textbutton,
          //  style: TextStyle(
          //   fontSize: 12,
          //   color: active == true ? AppColor.primaryColor : Colors.grey[700],
          //  ),
          // ),
        ],
      ),
    );
  }
}
