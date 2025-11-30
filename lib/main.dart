import 'package:flutter/material.dart';
import 'package:governmentcomplaint/constants/colors.dart';
import 'features/overview/presentation/screens/overview_screen.dart';
import 'constants/api_config.dart';

void main() {
  ApiConfig.setAuthToken('7|QYdMWzxe3FCO9p7KY9pj25Cx2IYP8GbrDnu0ezJW1c9ec626');
  //3|6w8JYXN2fBjivGlZ014Oj0UEmMs4XdWB8AZSx2Eb3cca934d

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dashboard - موظف حكومي',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColors.primary,
      ),
      home: const OverviewScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
///////////////