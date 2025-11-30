import 'package:flutter/material.dart';

import '../constants/colors.dart';

class Sidebar extends StatelessWidget {
  final Function(String) onMenuSelect;
  final String selected;

  const Sidebar({
    super.key,
    required this.onMenuSelect,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230,
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 30),
          Image.asset('assets/new-syrian-emblem-syria-2025-seeklogo.png',
              height: 60), 
          const SizedBox(height: 20),
          _menuItem('overview', Icons.dashboard, 'اللوحة الرئيسية'),
          _menuItem('complaints', Icons.list_alt, 'الشكاوى'),
          _menuItem('reports', Icons.bar_chart, 'التقارير'),
          _menuItem('profile', Icons.person, 'حسابي'),
          const Spacer(),
          const Divider(),
          _menuItem('logout', Icons.logout, 'تسجيل الخروج'),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _menuItem(String key, IconData icon, String title) {
    final bool isSelected = key == selected;
    return InkWell(
      onTap: () => onMenuSelect(key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        color: isSelected
            ? AppColors.primary.withOpacity(0.1)
            : Colors.transparent,
        child: Row(
          children: [
            Icon(icon,
                color: isSelected ? AppColors.primary : Colors.grey[700]),
            const SizedBox(width: 14),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? AppColors.primary : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
