import 'package:flutter/material.dart';

class CardAdminHome extends StatelessWidget {
  final void Function()? onClick;
  final String url;
  final String title;
  final IconData? icon;
  const CardAdminHome({
    super.key,
    required this.url,
    required this.title,
    required this.onClick,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onClick,
      borderRadius: BorderRadius.circular(18),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        margin: const EdgeInsets.all(6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon != null
                ? Icon(icon, size: 68, color: const Color(0xff213547))
                : Image.asset(url, width: 68),
            const SizedBox(height: 8),
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xff213547),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
