import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';

class StorageSettingsScreen extends StatelessWidget {
  const StorageSettingsScreen({super.key});

  // Геометрия из Figma (кадр 375 px; отсчёт от нижней границы статус-бара)
  static const double _topBarTopGap = 12.0;
  static const double _topBarHeight = 56.0;
  static const double _sidePadding = 16.0;
  static const double _contentTopGap = 16.0;
  static const double _emptyStateHeight = 520.0;
  static const double _emptyStateIconGap = 20.0;
  static const double _emptyStateTextGap = 8.0;
  static const double _iconSize = 24.0;

  static const String _fontFamily = 'Inter Tight';

  static const TextStyle _emptyTitleStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.white,
    fontSize: 18.0,
    fontWeight: FontWeight.w600,
    height: 28.0 / 18.0,
  );

  static const TextStyle _emptySubtitleStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.textFriends,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    height: 20.0 / 14.0,
    letterSpacing: 0.42,
  );

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgDark, AppColors.bgDarkEnd],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(
            media.padding.top + _topBarTopGap + _topBarHeight,
          ),
          child: Padding(
            padding: EdgeInsets.only(top: media.padding.top + _topBarTopGap),
            child: _buildAppBar(context),
          ),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            _sidePadding,
            _contentTopGap,
            _sidePadding,
            media.padding.bottom + _sidePadding,
          ),
          child: _buildEmptyState(),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return AppBar(
      primary: false,
      toolbarHeight: _topBarHeight,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0.0,
      scrolledUnderElevation: 0.0,
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: _sidePadding,
      title: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.maybePop(context),
        child: Row(
          spacing: 12.0,
          children: [
            SvgPicture.asset(
              'assets/icons/back.svg',
              width: 24.0,
              height: 24.0,
              colorFilter: const ColorFilter.mode(
                AppColors.white,
                BlendMode.srcIn,
              ),
            ),
            const Text(
              'Данные и хранилище',
              style: TextStyle(
                fontFamily: _fontFamily,
                color: AppColors.white,
                fontSize: 18.0,
                fontWeight: FontWeight.w600,
                height: 28.0 / 18.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SizedBox(
      height: _emptyStateHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: _emptyStateIconGap,
          children: [
            SvgPicture.asset(
              'assets/icons/settings_storage.svg',
              width: _iconSize,
              height: _iconSize,
              colorFilter: const ColorFilter.mode(
                AppColors.white,
                BlendMode.srcIn,
              ),
            ),
            const Column(
              spacing: _emptyStateTextGap,
              children: [
                Text(
                  'Нет доступных настроек',
                  textAlign: TextAlign.center,
                  style: _emptyTitleStyle,
                ),
                Text(
                  'В этом разделе пока нет доступных параметров',
                  textAlign: TextAlign.center,
                  style: _emptySubtitleStyle,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}