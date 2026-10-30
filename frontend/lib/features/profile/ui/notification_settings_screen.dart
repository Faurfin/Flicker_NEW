import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';

class _NotificationOption {
  final String title;
  final bool isEnabled;
  final double minHeight;

  const _NotificationOption(
    this.title, {
    required this.isEnabled,
    this.minHeight = 64.0,
  });
}

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  // Геометрия из Figma (кадр 375 px; отсчёт от нижней границы статус-бара)
  static const double _topBarTopGap = 12.0;
  static const double _topBarHeight = 56.0;
  static const double _sidePadding = 16.0;
  static const double _contentTopGap = 16.0;
  static const double _itemVerticalPadding = 12.0;
  static const double _itemGap = 16.0;
  static const double _dividerGroupPadding = 12.0;
  static const double _switchWidth = 44.0;
  static const double _switchHeight = 26.0;
  static const double _switchThumbSize = 20.0;
  static const double _switchThumbInset = 3.0;

  static const String _fontFamily = 'Inter Tight';

  static const TextStyle _sectionTitleStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.textFriends,
    fontSize: 14.0,
    fontWeight: FontWeight.w500,
    height: 20.0 / 14.0,
    letterSpacing: 0.42,
  );

  static const TextStyle _itemTextStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.white,
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    height: 24.0 / 16.0,
    letterSpacing: 0.96,
  );

  // Моковые состояния переключателей: в макете они помечены как предложенные, не подтверждённые
  static const List<List<_NotificationOption>> _groups = [
    [
      _NotificationOption('Заявки в друзья', isEnabled: true),
      _NotificationOption('Знакомства и мэтчи', isEnabled: true),
    ],
    [
      _NotificationOption('Сообщения', isEnabled: true),
      _NotificationOption('Комментарии и ответы', isEnabled: true),
      _NotificationOption('Приглашения в группы', isEnabled: true),
      _NotificationOption(
        'Приглашения в голосовые комнаты',
        isEnabled: false,
        minHeight: 80.0,
      ),
    ],
    [
      _NotificationOption('Системные уведомления', isEnabled: true),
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
              const Text('Социальные события', style: _sectionTitleStyle),
              for (int i = 0; i < _groups.length; i++) ...[
                if (i > 0) _buildGroupDivider(),
                for (final option in _groups[i]) _buildOption(option),
              ],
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
              'Уведомления',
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

  Widget _buildOption(_NotificationOption option) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: option.minHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: _itemVerticalPadding),
        child: Row(
          spacing: _itemGap,
          children: [
            Expanded(child: Text(option.title, style: _itemTextStyle)),
            _buildSwitch(isOn: option.isEnabled),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitch({required bool isOn}) {
    return Container(
      width: _switchWidth,
      height: _switchHeight,
      padding: const EdgeInsets.all(_switchThumbInset),
      alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: isOn ? AppColors.brandPrimary : AppColors.switchOffTrack,
        borderRadius: BorderRadius.circular(100.0),
      ),
      child: Container(
        width: _switchThumbSize,
        height: _switchThumbSize,
        decoration: BoxDecoration(
          color: isOn ? AppColors.darkCharcoal : AppColors.navInactive,
          shape: BoxShape.circle,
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