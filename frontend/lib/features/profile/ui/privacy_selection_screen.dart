import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';

class PrivacySelectionScreen extends StatefulWidget {
  final String settingKey;
  final String title;
  final String description;
  final List<String> options;
  final String currentSelection;

  const PrivacySelectionScreen({
    super.key,
    required this.settingKey,
    required this.title,
    required this.description,
    required this.options,
    required this.currentSelection,
  });

  @override
  State<PrivacySelectionScreen> createState() => _PrivacySelectionScreenState();
}

class _PrivacySelectionScreenState extends State<PrivacySelectionScreen> {
  // Геометрия из Figma (кадр 375 px; отсчёт от нижней границы статус-бара)
  static const double _topBarTopGap = 12.0;
  static const double _topBarHeight = 56.0;
  static const double _sidePadding = 16.0;
  static const double _contentTopGap = 16.0;
  static const double _descriptionGap = 4.0;
  static const double _cardRadius = 16.0;
  static const double _cardHorizontalPadding = 10.0;
  static const double _rowHeight = 60.0;
  static const double _rowHorizontalPadding = 12.0;

  static const String _fontFamily = 'Inter Tight';

  static const TextStyle _descriptionStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.textMuted,
    fontSize: 14.0,
    fontWeight: FontWeight.w500,
    height: 20.0 / 14.0,
    letterSpacing: 0.42,
  );

  static const TextStyle _optionStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.white,
    fontSize: 16.0,
    fontWeight: FontWeight.w500,
    height: 24.0 / 16.0,
    letterSpacing: 0.96,
  );

  late String _selectedOption = widget.currentSelection;
  bool _isSaving = false;

  /// Маппинг русских названий опций в ключи для бэкенда
  String _mapOptionToBackendValue(String label) {
    switch (label.trim()) {
      case 'Все':
      case 'Все пользователи':
        return 'all';
      case 'Друзья':
        return 'friends';
      case 'Никто':
        return 'nobody';
      case 'Контакты':
        return 'contacts';
      default:
        return 'friends';
    }
  }

  Future<void> _onOptionTap(String option) async {
    if (_isSaving || option == _selectedOption) return;

    final String previousSelection = _selectedOption;
    final String mappedValue = _mapOptionToBackendValue(option);

    // Оптимистичное обновление UI
    setState(() {
      _selectedOption = option;
      _isSaving = true;
    });

    try {
      await ApiClient().updatePrivacySetting(widget.settingKey, mappedValue);
      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.selectedRowSurface,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
              side: const BorderSide(color: AppColors.brandPrimary, width: 1.0),
            ),
            content: const Text(
              'Настройки сохранены',
              style: TextStyle(
                fontFamily: _fontFamily,
                color: AppColors.white,
                fontSize: 14.0,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );
    } catch (e) {
      if (!mounted) return;

      // Откатываем галочку на предыдущее место при ошибке
      setState(() {
        _selectedOption = previousSelection;
        _isSaving = false;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.darkCharcoal,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
              side: const BorderSide(color: AppColors.danger, width: 1.0),
            ),
            content: const Text(
              'Ошибка сохранения настроек',
              style: TextStyle(
                fontFamily: _fontFamily,
                color: AppColors.danger,
                fontSize: 14.0,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.of(context).pop(_selectedOption);
        }
      },
      child: DecoratedBox(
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
              spacing: _descriptionGap,
              children: [
                Text(widget.description, style: _descriptionStyle),
                _buildOptionsCard(),
              ],
            ),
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
        onTap: () => Navigator.of(context).pop(_selectedOption),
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
            Text(
              widget.title,
              style: const TextStyle(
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

  Widget _buildOptionsCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(_cardRadius),
      child: ColoredBox(
        color: AppColors.surface,
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: _cardHorizontalPadding),
          child: Column(
            children: [
              for (final option in widget.options) _buildOptionRow(option),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionRow(String option) {
    final bool isSelected = option == _selectedOption;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onOptionTap(option),
      child: Column(
        children: [
          SizedBox(
            height: _rowHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _rowHorizontalPadding,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(option, style: _optionStyle),
                  if (isSelected)
                    SvgPicture.asset(
                      'assets/icons/check_green.svg',
                      width: 5,
                      height: 12,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(
            height: 1.0,
            child: ColoredBox(
              color: AppColors.surfaceStroke,
              child: SizedBox(width: double.infinity),
            ),
          ),
        ],
      ),
    );
  }
}