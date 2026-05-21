import 'package:flutter/material.dart';
import 'widgets/main_layout.dart';
import 'screens/dashboard_screen.dart';
import 'screens/files_screen.dart';
import 'screens/upload_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/cloud_detection_screen.dart';

void main() {
  runApp(const SemantixApp());
}

class SemantixApp extends StatelessWidget {
  const SemantixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Semantix',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Inter',
      ),
      home: const SemantixHomePage(),
    );
  }
}

class SemantixHomePage extends StatefulWidget {
  const SemantixHomePage({super.key});

  @override
  State<SemantixHomePage> createState() => _SemantixHomePageState();
}

class _SemantixHomePageState extends State<SemantixHomePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      title: _getHeaderTitle(),
      selectedIndex: _selectedIndex,
      onTabSelected: (index) {
        setState(() => _selectedIndex = index);
      },
      onUploadPressed: () {
        setState(() => _selectedIndex = 2);
      },
      body: _buildBody(),
    );
  }

  String _getHeaderTitle() {
    switch (_selectedIndex) {
      case 0:
        return "SEMANTIX";
      case 1:
        return "HISTORY";
      case 2:
        return "UPLOAD";
      case 3:
        return "CLOUD";
      case 4:
        return "PROFILE";
      default:
        return "SEMANTIX";
    }
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return DashboardScreen(
          onSeeAllPressed: () => setState(() => _selectedIndex = 1),
        );
      case 1:
        return const FilesScreen();
      case 2:
        return const UploadScreen();
      case 3:
        return const CloudDetectionScreen();
      case 4:
        return const ProfileScreen();
      default:
        return DashboardScreen(
          onSeeAllPressed: () => setState(() => _selectedIndex = 1),
        );
    }
  }
}



