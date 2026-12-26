import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import 'privacy_selection_screen.dart';

class _PrivacyOption {
  final String settingKey;
  final String title;
  final String screenTitle;
  final String description;
  final String defaultValue;

  const _PrivacyOption({
    required this.settingKey,
    required this.title,
    required this.screenTitle,
    required this.description,
    required this.defaultValue,
  });
}

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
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

  // Варианты одинаковы на всех четырёх экранах выбора (порядок как в макете)
  static const List<String> _audienceOptions = [
    'Друзья',
    'Никто',
    'Все пользователи',
    'Контакты',
  ];

  static const List<_PrivacyOption> _options = [
    _PrivacyOption(
      settingKey: 'who_can_message',
      title: 'Кто может писать мне',
      screenTitle: 'Кто может писать',
      description: 'Кто может отправлять вам сообщения',
      defaultValue: 'Друзья',
    ),
    _PrivacyOption(
      settingKey: 'who_can_add_friend',
      title: 'Кто может отправлять заявки в друзья',
      screenTitle: 'Заявки в друзья',
      description: 'Кто может добавлять вас в друзья',
      defaultValue: 'Друзья',
    ),
    _PrivacyOption(
      settingKey: 'who_sees_online',
      title: 'Кто видит мой статус онлайн',
      screenTitle: 'Статус',
      description: 'Кто видит ваш статус',
      defaultValue: 'Друзья',
    ),
    _PrivacyOption(
      settingKey: 'who_sees_stories',
      title: 'Кто видит мои истории',
      screenTitle: 'Истории',
      description: 'Кто может видеть ваши истории',
      defaultValue: 'Друзья',
    ),
  ];

  final Map<String, String> _selectedValues = {
    for (final opt in _options) opt.settingKey: opt.defaultValue,
  };

  @override
  void initState() {
    super.initState();
    _loadPrivacySettings();
  }

  String _mapBackendValueToLabel(String backendValue) {
    switch (backendValue) {
      case 'all':
        return 'Все пользователи';
      case 'friends':
        return 'Друзья';
      case 'nobody':
        return 'Никто';
      case 'contacts':
        return 'Контакты';
      default:
        return 'Друзья';
    }
  }

  Future<void> _loadPrivacySettings() async {
    try {
      final data = await ApiClient().getPrivacySettings();
      if (!mounted) return;
      setState(() {
        for (final entry in data.entries) {
          if (_selectedValues.containsKey(entry.key)) {
            _selectedValues[entry.key] = _mapBackendValueToLabel(entry.value);
          }
        }
      });
    } catch (_) {
      // Оставляем дефолтные значения при отсутствии сети
    }
  }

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
              for (final option in _options) _buildOption(context, option),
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

  Widget _buildOption(BuildContext context, _PrivacyOption option) {
    final String currentValue =
        _selectedValues[option.settingKey] ?? option.defaultValue;

    return _buildRow(
      minHeight: _optionMinHeight,
      onTap: () async {
        final String? updatedSelection =
            await Navigator.of(context).push<String>(
          MaterialPageRoute(
            builder: (context) => PrivacySelectionScreen(
              settingKey: option.settingKey,
              title: option.screenTitle,
              description: option.description,
              options: _audienceOptions,
              currentSelection: currentValue,
            ),
          ),
        );

        if (updatedSelection != null && mounted) {
          setState(() {
            _selectedValues[option.settingKey] = updatedSelection;
          });
        }
      },
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _textGap,
        children: [
          Text(option.title, style: _titleStyle),
          Text(currentValue, style: _valueStyle),
        ],
      ),
    );
  }

  Widget _buildBlockedUsersItem() {
    return _buildRow(
      minHeight: _linkMinHeight,
      onTap: () {},
      leadingIconPath: 'assets/icons/settings_blocked_users.svg',
      content: const Text('Заблокированные пользователи', style: _titleStyle),
    );
  }

  Widget _buildRow({
    required double minHeight,
    required Widget content,
    required VoidCallback onTap,
    String? leadingIconPath,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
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