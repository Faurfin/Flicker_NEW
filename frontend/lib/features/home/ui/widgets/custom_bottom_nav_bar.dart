import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback? onAddTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onSelectTab,
    this.onAddTap,
  });

  static const double navBarHeight = 64.0;
  static const double _navBarMaxWidth = 367.0;
  static const double _navFooterMinGap = 21.0;
  static const double _navBlurSigma = 25.0; // blur 50px в CSS = sigma 25
  static const String _fontFamily = 'Inter Tight';

  /// Вычисляет полную высоту футера с учетом системного нижнего отступа
  static double footerHeight(BuildContext context) {
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    return navBarHeight +
        (bottomInset > _navFooterMinGap ? bottomInset : _navFooterMinGap);
  }

  @override
  Widget build(BuildContext context) {
    final double height = footerHeight(context);

    return Container(
      height: height,
      alignment: Alignment.topCenter,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            AppColors.navFade,
            AppColors.navFade.withValues(alpha: 0.0),
          ],
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _navBarMaxWidth),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.0),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: _navBlurSigma,
              sigmaY: _navBlurSigma,
            ),
            child: Container(
              height: navBarHeight,
              color: AppColors.navBackground,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildNavItem(0, 'Главная', 'assets/icons/nav_home.svg'),
                  _buildNavItem(1, 'Поиск', 'assets/icons/nav_search.svg'),
                  _buildCenterAddButton(),
                  _buildNavItem(3, 'Чаты', 'assets/icons/nav_chats.svg'),
                  _buildNavItem(4, 'Профиль', 'assets/icons/nav_profile.svg'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, String label, String iconPath) {
    final bool isActive = currentIndex == index;
    final Color color =
        isActive ? AppColors.brandPrimary : AppColors.navInactive;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onSelectTab(index),
      child: SizedBox(
        width: 69.0,
        height: navBarHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 32.0,
              child: Center(
                child: SvgPicture.asset(
                  iconPath,
                  width: 24.0,
                  height: 24.0,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                ),
              ),
            ),
            const SizedBox(height: 2.0),
            Text(
              label,
              style: TextStyle(
                fontFamily: _fontFamily,
                color: color,
                fontSize: 12.0,
                fontWeight: FontWeight.w600,
                height: 18.0 / 12.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterAddButton() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onAddTap ?? () {},
      child: SizedBox(
        width: 67.0,
        height: navBarHeight,
        child: Center(
          child: SvgPicture.asset(
            'assets/icons/nav_center.svg',
            width: 52.0,
          ),
        ),
      ),
    );
  }
}