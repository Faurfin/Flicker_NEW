import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';
import 'account_settings_screen.dart';
import 'appearance_settings_screen.dart';
import 'chat_settings_screen.dart';
import 'help_settings_screen.dart';
import 'notification_settings_screen.dart';
import 'privacy_settings_screen.dart';
import 'profile_settings_screen.dart';
import 'storage_settings_screen.dart';

class _SettingsItem {
  final String iconPath;
  final String label;
  final Widget targetScreen;

  const _SettingsItem(this.iconPath, this.label, this.targetScreen);
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Геометрия из Figma (кадр 375 px; отсчёт от нижней границы статус-бара)
  static const double _topBarTopGap = 12.0;
  static const double _topBarHeight = 56.0;
  static const double _sidePadding = 16.0;
  static const double _contentTopGap = 16.0;
  static const double _itemMinHeight = 64.0;
  static const double _itemVerticalPadding = 12.0;
  static const double _itemGap = 12.0;
  static const double _leadingIconSize = 24.0;
  static const double _chevronSize = 20.0;
  static const double _dividerGroupPadding = 12.0;
  static const double _logoutTopGap = 24.0;
  static const double _logoutButtonHeight = 52.0;
  static const double _logoutRadius = 8.0;

  static const String _fontFamily = 'Inter Tight';

  static const TextStyle _itemTextStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.white,
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    height: 24.0 / 16.0,
    letterSpacing: 0.96,
  );

  static const TextStyle _logoutTextStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.danger,
    fontSize: 16.0,
    fontWeight: FontWeight.w600,
    height: 24.0 / 16.0,
    letterSpacing: 0.96,
  );

  static const List<List<_SettingsItem>> _groups = [
    [
      _SettingsItem(
        'assets/icons/settings_account.svg',
        'Учётная запись',
        AccountSettingsScreen(),
      ),
      _SettingsItem(
        'assets/icons/settings_profile.svg',
        'Профиль',
        ProfileSettingsScreen(),
      ),
    ],
    [
      _SettingsItem(
        'assets/icons/settings_privacy.svg',
        'Конфиденциальность',
        PrivacySettingsScreen(),
      ),
      _SettingsItem(
        'assets/icons/settings_notifications.svg',
        'Уведомления',
        NotificationSettingsScreen(),
      ),
      _SettingsItem(
        'assets/icons/settings_chat.svg',
        'Общение',
        ChatSettingsScreen(),
      ),
    ],
    [
      _SettingsItem(
        'assets/icons/settings_appearance.svg',
        'Внешний вид',
        AppearanceSettingsScreen(),
      ),
      _SettingsItem(
        'assets/icons/settings_storage.svg',
        'Данные и хранилище',
        StorageSettingsScreen(),
      ),
      _SettingsItem(
        'assets/icons/settings_help.svg',
        'Помощь и о приложении',
        HelpSettingsScreen(),
      ),
    ],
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
              for (int i = 0; i < _groups.length; i++) ...[
                if (i > 0) _buildGroupDivider(),
                for (final item in _groups[i]) _buildItem(context, item),
              ],
              _buildLogoutButton(),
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
              'Настройки',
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

  Widget _buildItem(BuildContext context, _SettingsItem item) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => item.targetScreen),
        );
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _itemMinHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: _itemVerticalPadding),
          child: Row(
            spacing: _itemGap,
            children: [
              SvgPicture.asset(
                item.iconPath,
                width: _leadingIconSize,
                height: _leadingIconSize,
                colorFilter: const ColorFilter.mode(
                  AppColors.white,
                  BlendMode.srcIn,
                ),
              ),
              Expanded(child: Text(item.label, style: _itemTextStyle)),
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
        child: ColoredBox(color: AppColors.surfaceStroke),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.only(top: _logoutTopGap),
      child: SizedBox(
        height: _logoutButtonHeight,
        child: OutlinedButton(
          onPressed: () {},
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.danger,
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            side: const BorderSide(color: AppColors.danger, width: 1.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_logoutRadius),
            ),
          ),
          child: const Text('Выйти из аккаунта', style: _logoutTextStyle),
        ),
      ),
    );
  }
}