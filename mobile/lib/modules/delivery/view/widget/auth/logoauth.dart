import 'package:sifonet/modules/delivery/core/constant/imgaeasset.dart';
import 'package:flutter/material.dart';

class LogoAuth extends StatelessWidget {
  const LogoAuth({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircleAvatar(
        radius: 70,
        backgroundColor: Colors.white,
        foregroundImage: AssetImage(AppImageAsset.logo),
        // Ø¨Ø¯ÙŠÙ„ Ø¥Ø°Ø§ ÙƒÙ†Øª ØªØ±ÙŠØ¯ Ø§Ù„ØªØ­ÙƒÙ… Ø§Ù„ÙƒØ§Ù…Ù„ Ø¨Ø§Ù„ØµÙˆØ±Ø©
        // child: ClipOval(
        //   child: Image.asset(
        //     AppImageAsset.logo,
        //     fit: BoxFit.cover,
        //     width: 120,
        //     height: 120,
        //   ),
        // ),
      ),
    );
  }
}

