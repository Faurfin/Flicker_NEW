import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';

class PrivacySettingsScreen extends StatelessWidget {
  const PrivacySettingsScreen({super.key});

  // Геометрия из Figma (кадр 375 px; отсчёт от нижней границы статус-бара)
  static const double _topBarTopGap = 12.0;
  static const double _topBarHeight = 56.0;
  static const double _sidePadding = 16.0;
  static const double _contentTopGap = 16.0;
  static const double _optionMinHeight = 88.0;
  static const double _linkMinHeight = 80.0;
  static const double _itemVerticalPadding = 12.0;
  static const double _itemGap = 12.0;
  static const double _textGap = 4.0;
  static const double _leadingIconSize = 24.0;
  static const double _chevronSize = 20.0;
  static const double _dividerGroupPadding = 12.0;

  static const String _fontFamily = 'Inter Tight';

  static const TextStyle _titleStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.white,
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    height: 24.0 / 16.0,
    letterSpacing: 0.96,
  );

  static const TextStyle _valueStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.textFriends,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    height: 20.0 / 14.0,
    letterSpacing: 0.42,
  );

  // Моковые значения настроек (до подключения API)
  static const List<(String title, String value)> _options = [
    ('Кто может писать мне', 'Друзья'),
    ('Кто может отправлять заявки в друзья', 'Друзья'),
    ('Кто видит мой статус онлайн', 'Друзья'),
    ('Кто видит мои истории', 'Друзья'),
  ];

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
              for (final option in _options)
                _buildOption(title: option.$1, value: option.$2),
              _buildGroupDivider(),
              _buildBlockedUsersItem(),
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
              'Конфиденциальность',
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

  Widget _buildOption({required String title, required String value}) {
    return _buildRow(
      minHeight: _optionMinHeight,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _textGap,
        children: [
          Text(title, style: _titleStyle),
          Text(value, style: _valueStyle),
        ],
      ),
    );
  }

  Widget _buildBlockedUsersItem() {
    return _buildRow(
      minHeight: _linkMinHeight,
      leadingIconPath: 'assets/icons/settings_blocked_users.svg',
      content: const Text('Заблокированные пользователи', style: _titleStyle),
    );
  }

  Widget _buildRow({
    required double minHeight,
    required Widget content,
    String? leadingIconPath,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: _itemVerticalPadding),
          child: Row(
            spacing: _itemGap,
            children: [
              if (leadingIconPath != null)
                SvgPicture.asset(
                  leadingIconPath,
                  width: _leadingIconSize,
                  height: _leadingIconSize,
                  colorFilter: const ColorFilter.mode(
                    AppColors.white,
                    BlendMode.srcIn,
                  ),
                ),
              Expanded(child: content),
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