import 'package:sifonet/core/constant/imgaeasset.dart';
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
      ),
    );
  }
}
