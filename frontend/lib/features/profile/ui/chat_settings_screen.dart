import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';

class _ChatOption {
  final String title;
  final bool isEnabled;
  final double minHeight;

  const _ChatOption(
    this.title, {
    required this.isEnabled,
    this.minHeight = 64.0,
  });
}

class _ChatGroup {
  final String title;
  final List<_ChatOption> options;

  const _ChatGroup(this.title, this.options);
}

class ChatSettingsScreen extends StatelessWidget {
  const ChatSettingsScreen({super.key});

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

  static const TextStyle _groupTitleStyle = TextStyle(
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

  // Моковые состояния переключателей: в макете они помечены как предложение для согласования
  static const List<_ChatGroup> _groups = [
    _ChatGroup('Сообщения', [
      _ChatOption('Предпросмотр сообщений', isEnabled: true, minHeight: 80.0),
      _ChatOption('Звуки', isEnabled: true),
      _ChatOption('Вибрация', isEnabled: true),
    ]),
    _ChatGroup('Голосовые комнаты', [
      _ChatOption(
        'Выключать микрофон при входе',
        isEnabled: true,
        minHeight: 96.0,
      ),
    ]),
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
                Text(_groups[i].title, style: _groupTitleStyle),
                for (final option in _groups[i].options) _buildOption(option),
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
              'Общение',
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

  Widget _buildOption(_ChatOption option) {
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