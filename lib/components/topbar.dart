import 'package:flutter/material.dart';


class TopBar extends StatelessWidget implements PreferredSizeWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      titleSpacing: 20,
      title: Text(
        'نظام الشكاوى والمقترحات',
        style: TextStyle(
          color:  Theme.of(context).primaryColor,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
      ),
      actions: [
        IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
        const SizedBox(width: 8),
        const Row(
          children: [
            CircleAvatar(child: Icon(Icons.person)),
            SizedBox(width: 6),
            Text('موظف حكومي', style: TextStyle(color: Colors.black87)),
          ],
        ),
        const SizedBox(width: 20),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}
