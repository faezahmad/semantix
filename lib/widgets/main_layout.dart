import 'dart:ui';
import 'package:flutter/material.dart';
import 'bottom_nav_bar.dart';

class MainLayout extends StatelessWidget {
  final String title;
  final Widget body;
  final int selectedIndex;
  final Function(int) onTabSelected;
  final VoidCallback? onUploadPressed;

  const MainLayout({
    super.key,
    required this.title,
    required this.body,
    required this.selectedIndex,
    required this.onTabSelected,
    this.onUploadPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F172A), // Deep Navy
              Color(0xFF1E1B4B), // Deep Indigo
              Color(0xFF312E81), // Indigo
            ],
          ),
        ),
        child: Stack(
          children: [
            // Background decorative shapes
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.blue.withOpacity(0.1),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
                  child: Container(color: Colors.transparent),
                ),
              ),
            ),

            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(child: body),
                ],
              ),
            ),

            // Sticky Bottom Nav Bar
            Positioned(
              bottom: 32,
              left: 24,
              right: 24,
              child: CustomBottomNavBar(
                selectedIndex: selectedIndex,
                onTabSelected: onTabSelected,
                onUploadPressed: onUploadPressed ?? () {},
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24, width: 1),
            ),
            child: const CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white10,
              backgroundImage: AssetImage('assets/images/logo.png'),
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
