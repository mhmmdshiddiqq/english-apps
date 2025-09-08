import 'package:aplikasi_bahasa_inggris/pages/core/analitics_page.dart';
import 'package:aplikasi_bahasa_inggris/pages/core/homepage.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

class SharedBottomNavigationBar extends StatefulWidget {
  const SharedBottomNavigationBar({super.key});

  @override
  State<SharedBottomNavigationBar> createState() =>
      _SharedBottomNavigationBarState();
}

class _SharedBottomNavigationBarState extends State<SharedBottomNavigationBar> {
  int _currentIndex = 0;
  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [MainPage(), AnaliticsPage()];
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.blue[800],
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: HeroIcon(HeroIcons.home, style: HeroIconStyle.outline),
            label: 'Home',
            activeIcon: HeroIcon(HeroIcons.home, style: HeroIconStyle.solid),
          ),
          BottomNavigationBarItem(
            icon: HeroIcon(HeroIcons.chartBar, style: HeroIconStyle.outline),
            label: 'Analitics',
            activeIcon: HeroIcon(
              HeroIcons.chartBar,
              style: HeroIconStyle.solid,
            ),
          ),
        ],
        currentIndex: _currentIndex,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey[400],
        showUnselectedLabels: true,
        onTap: _onItemTapped,
      ),
    );
  }
}
