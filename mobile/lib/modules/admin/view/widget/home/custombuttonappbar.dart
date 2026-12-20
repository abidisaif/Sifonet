import 'package:sifonet/modules/admin/core/constant/color.dart';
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
      // 1. ØªÙ… Ø­Ø°Ù Ø§Ù„Ù€ Padding Ø§Ù„Ø¹Ù…ÙˆØ¯ÙŠ Ù…Ù† Ù‡Ù†Ø§
      child: Column(
        // 2. Ù‡Ø°Ø§ ÙŠØ¶Ù…Ù† Ø£Ù† Ø§Ù„Ø¹Ù…ÙˆØ¯ ÙŠØªÙ…Ø±ÙƒØ² Ø¹Ù…ÙˆØ¯ÙŠØ§Ù‹ ÙÙŠ Ø§Ù„Ù…Ø³Ø§Ø­Ø© Ø§Ù„Ù…ØªØ§Ø­Ø©
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icondata,
            size: 24, // ØªØ­Ø¯ÙŠØ¯ Ø­Ø¬Ù… Ø«Ø§Ø¨Øª Ù„Ù„Ø£ÙŠÙ‚ÙˆÙ†Ø©
            color: active == true ? AppColor.primaryColor : Colors.grey[700],
          ),
          // 3. ØªÙ… Ø­Ø°Ù Ø§Ù„Ù€ SizedBox Ù…Ù† Ù‡Ù†Ø§ Ù„ØªÙ‚Ù„ÙŠÙ„ Ø§Ù„Ø§Ø±ØªÙØ§Ø¹
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                textbutton,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 12,
                  color: active == true
                      ? AppColor.primaryColor
                      : Colors.grey[700],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
