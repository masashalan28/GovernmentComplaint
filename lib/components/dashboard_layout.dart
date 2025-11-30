import 'package:flutter/material.dart';
import 'sidebar.dart';
import 'topbar.dart';

class DashboardLayout extends StatelessWidget {
  final Widget content;
  final String selectedMenu;
  final Function(String) onMenuSelect;

  const DashboardLayout({
    super.key,
    required this.content,
    required this.selectedMenu,
    required this.onMenuSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TopBar(),
      body: Row(
        children: [
          Sidebar(selected: selectedMenu, onMenuSelect: onMenuSelect),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey[100],
              child: content,
            ),
          )
        ],
      ),
    );
  }
}
