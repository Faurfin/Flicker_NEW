import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../profile/ui/my_profile_screen.dart';
import 'search_screen.dart';
import 'widgets/custom_bottom_nav_bar.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _currentIndex;

  final Color _bgColor = const Color(0xFF0A0A0A);
  final Color _accentColor = const Color(0xFFC7F431); // Brand/900
  final Color _textGrey = const Color(0xFFA1A1AA); // Gray/600

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onSelectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    // 5-й таб ("Профиль", index == 4) имеет собственный полноэкранный Scaffold
    if (_currentIndex == 4) {
      return MyProfileScreen(
        onSelectTab: _onSelectTab,
      );
    }

    return Scaffold(
      backgroundColor: _bgColor,
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  _buildEmptyState(),
                  const SearchScreen(),
                  const SizedBox.shrink(), // Слот под центральную кнопку "+" (index 2)
                  const Center(
                    child: Text(
                      'Экран 3',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onSelectTab: _onSelectTab,
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SvgPicture.asset('assets/icons/logo.svg', height: 26),
          GestureDetector(
            onTap: () {},
            child: SvgPicture.asset('assets/icons/bell.svg', width: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/illustration.png',
            height: 240,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 32),
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
              children: [
                const TextSpan(
                  text: 'Добро пожаловать в ',
                  style: TextStyle(color: Colors.white),
                ),
                TextSpan(
                  text: 'Фликер',
                  style: TextStyle(color: _accentColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Здесь будут появляться публикации ваших друзей. Добавьте первых знакомых, чтобы наполнить ленту!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _textGrey,
              fontSize: 16,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: 231,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              onPressed: () => _onSelectTab(1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/icons/add_friend.svg',
                    width: 20,
                    colorFilter: const ColorFilter.mode(
                      Colors.black,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Добавить друзей',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}