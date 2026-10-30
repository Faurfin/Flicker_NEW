import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';

class _HelpItem {
  final String title;
  final double minHeight;

  const _HelpItem(this.title, {this.minHeight = 64.0});
}

class HelpSettingsScreen extends StatelessWidget {
  const HelpSettingsScreen({super.key});

  // Геометрия из Figma (кадр 375 px; отсчёт от нижней границы статус-бара)
  static const double _topBarTopGap = 12.0;
  static const double _topBarHeight = 56.0;
  static const double _sidePadding = 16.0;
  static const double _contentTopGap = 16.0;
  static const double _itemVerticalPadding = 12.0;
  static const double _itemGap = 12.0;
  static const double _textGap = 4.0;
  static const double _versionMinHeight = 88.0;
  static const double _chevronSize = 20.0;
  static const double _dividerGroupPadding = 12.0;

  static const String _fontFamily = 'Inter Tight';

  static const TextStyle _itemTextStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.white,
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    height: 24.0 / 16.0,
    letterSpacing: 0.96,
  );

  static const TextStyle _versionValueStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.textFriends,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    height: 20.0 / 14.0,
    letterSpacing: 0.42,
  );

  static const List<List<_HelpItem>> _groups = [
    [
      _HelpItem('Поддержка'),
      _HelpItem('Обратная связь'),
    ],
    [
      _HelpItem('Правила сообщества'),
      _HelpItem('Политика конфиденциальности', minHeight: 80.0),
      _HelpItem('Пользовательское соглашение', minHeight: 80.0),
    ],
  ];

  // Мок версии (до подключения package_info_plus)
  static const String _appVersion = '26.704.31';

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < _groups.length; i++) ...[
                if (i > 0) _buildGroupDivider(),
                for (final item in _groups[i]) _buildLinkItem(item),
              ],
              _buildGroupDivider(),
              _buildVersionItem(),
            ],
          ),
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
              'Помощь и о приложении',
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

  Widget _buildLinkItem(_HelpItem item) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: item.minHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: _itemVerticalPadding),
          child: Row(
            spacing: _itemGap,
            children: [
              Expanded(child: Text(item.title, style: _itemTextStyle)),
              SvgPicture.asset(
                'assets/icons/chevron_right.svg',
                width: _chevronSize,
                height: _chevronSize,
                colorFilter: const ColorFilter.mode(
                  AppColors.textFriends,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVersionItem() {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: _versionMinHeight),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: _itemVerticalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: _textGap,
          children: [
            Text('Версия приложения', style: _itemTextStyle),
            Text(_appVersion, style: _versionValueStyle),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: _dividerGroupPadding),
      child: SizedBox(
        height: 1.0,
        child: ColoredBox(color: AppColors.dividerGroup),
      ),
    );
  }
}