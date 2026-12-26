import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';

class _ReportReason {
  final String iconPath;
  final String label;
  final bool requiresDetails;

  const _ReportReason(
    this.iconPath,
    this.label, {
    this.requiresDetails = false,
  });
}

class ReportUserSheet extends StatefulWidget {
  const ReportUserSheet({super.key});

  @override
  State<ReportUserSheet> createState() => _ReportUserSheetState();
}

class _ReportUserSheetState extends State<ReportUserSheet> {
  // Геометрия из Figma (модальное окно жалобы)
  static const double _modalWidth = 343.0;
  static const double _modalRadius = 20.0;
  static const double _modalBorderWidth = 1.0;
  static const double _modalPadding = 15.0;
  static const double _sectionGap = 16.0;
  // Выбранная строка, поле описания и кнопка шире обычных строк на 8 px с каждой стороны
  static const double _rowInset = 8.0;
  static const double _rowHeight = 48.0;
  static const double _rowGap = 12.0;
  static const double _selectedRowRadius = 8.0;
  static const double _reasonIconSize = 18.0;
  static const double _radioSize = 20.0;
  static const double _closeIconSize = 24.0;
  static const double _detailsMinHeight = 94.0;
  static const double _detailsRadius = 10.0;
  static const double _detailsPadding = 12.0;
  static const double _detailsGap = 6.0;
  static const double _buttonHeight = 52.0;
  static const double _buttonRadius = 8.0;
  static const double _disabledButtonOpacity = 0.38;

  static const String _fontFamily = 'Inter Tight';

  static const TextStyle _titleStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.white,
    fontSize: 20.0,
    fontWeight: FontWeight.w500,
    height: 30.0 / 20.0,
  );

  static const TextStyle _subtitleStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.textMuted,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    height: 20.0 / 14.0,
    letterSpacing: 0.42,
  );

  static const TextStyle _reasonStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.white,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    height: 20.0 / 14.0,
    letterSpacing: 0.42,
  );

  static const TextStyle _detailsLabelStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.brandPrimary,
    fontSize: 14.0,
    fontWeight: FontWeight.w500,
    height: 20.0 / 14.0,
    letterSpacing: 0.42,
  );

  static const TextStyle _buttonTextStyle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w600,
    height: 24.0 / 16.0,
    letterSpacing: 0.96,
  );

  static const List<_ReportReason> _reasons = [
    _ReportReason(
      'assets/icons/report_reason_abuse.svg',
      'Оскорбительное поведение',
    ),
    _ReportReason(
      'assets/icons/report_reason_impersonation.svg',
      'Выдаёт себя за другого',
    ),
    _ReportReason(
      'assets/icons/report_reason_copyright.svg',
      'Нарушение авторских прав',
    ),
    _ReportReason(
      'assets/icons/report_reason_other.svg',
      'Другая причина',
      requiresDetails: true,
    ),
  ];

  final TextEditingController _detailsController = TextEditingController();
  int? _selectedReasonIndex;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  bool get _isDetailsVisible =>
      _selectedReasonIndex != null &&
      _reasons[_selectedReasonIndex!].requiresDetails;

  bool get _isSubmitEnabled =>
      _selectedReasonIndex != null &&
      (!_isDetailsVisible || _detailsController.text.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0.0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _modalWidth),
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            _modalPadding - _rowInset,
            _modalPadding,
            _modalPadding - _rowInset,
            _modalPadding,
          ),
          decoration: BoxDecoration(
            color: AppColors.modalSurface,
            borderRadius: BorderRadius.circular(_modalRadius),
            border: Border.all(
              color: AppColors.modalStroke,
              width: _modalBorderWidth,
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.modalShadow,
                offset: Offset(0, 18),
                blurRadius: 42.0,
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _sectionGap,
              children: [
                _inset(_buildHeader()),
                for (int i = 0; i < _reasons.length; i++) _buildReasonRow(i),
                if (_isDetailsVisible) _buildDetailsField(),
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _inset(Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _rowInset),
      child: child,
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _rowGap,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4.0,
            children: [
              Text('Отправить жалобу', style: _titleStyle),
              Text(
                'Выберите причину, по которой вы хотите пожаловаться на этого пользователя.',
                style: _subtitleStyle,
              ),
            ],
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pop(),
          child: SvgPicture.asset(
            'assets/icons/close.svg',
            width: _closeIconSize,
            height: _closeIconSize,
            colorFilter: const ColorFilter.mode(
              AppColors.white,
              BlendMode.srcIn,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReasonRow(int index) {
    final _ReportReason reason = _reasons[index];
    final bool isSelected = _selectedReasonIndex == index;

    final Widget content = Row(
      spacing: _rowGap,
      children: [
        SvgPicture.asset(
          reason.iconPath,
          width: _reasonIconSize,
          height: _reasonIconSize,
          colorFilter: ColorFilter.mode(
            isSelected ? AppColors.brandPrimary : AppColors.white,
            BlendMode.srcIn,
          ),
        ),
        Expanded(child: Text(reason.label, style: _reasonStyle)),
        _buildRadio(isSelected),
      ],
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selectedReasonIndex = index),
      child: isSelected
          ? ClipRRect(
              borderRadius: BorderRadius.circular(_selectedRowRadius),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.selectedRowSurface,
                  border: Border(
                    bottom: BorderSide(color: AppColors.brandPrimary, width: 1.0),
                  ),
                ),
                child: SizedBox(
                  height: _rowHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _rowInset),
                    child: content,
                  ),
                ),
              ),
            )
          : _inset(
              Container(
                height: _rowHeight,
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.modalStroke, width: 1.0),
                  ),
                ),
                child: content,
              ),
            ),
    );
  }

  Widget _buildRadio(bool isSelected) {
    if (isSelected) {
      return SvgPicture.asset(
        'assets/icons/radio_checked.svg',
        width: _radioSize,
        height: _radioSize,
      );
    }

    return Container(
      width: _radioSize,
      height: _radioSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.radioStroke, width: 1.5),
      ),
    );
  }

  Widget _buildDetailsField() {
    return Container(
      constraints: const BoxConstraints(minHeight: _detailsMinHeight),
      padding: const EdgeInsets.all(_detailsPadding),
      decoration: BoxDecoration(
        color: AppColors.inputSurface,
        borderRadius: BorderRadius.circular(_detailsRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _detailsGap,
        children: [
          const Text('Опишите ситуацию', style: _detailsLabelStyle),
          TextField(
            controller: _detailsController,
            onChanged: (_) => setState(() {}),
            autofocus: true,
            minLines: 2,
            maxLines: 4,
            cursorColor: AppColors.brandPrimary,
            style: _reasonStyle,
            decoration: const InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    final bool isEnabled = _isSubmitEnabled;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _isDetailsVisible ? 0.0 : _rowInset,
      ),
      child: Opacity(
        opacity: isEnabled ? 1.0 : _disabledButtonOpacity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_buttonRadius),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowXs,
                offset: Offset(0, 1),
                blurRadius: 2.0,
              ),
            ],
          ),
          child: Material(
            color: isEnabled
                ? AppColors.brandPrimary
                : AppColors.buttonDisabled,
            borderRadius: BorderRadius.circular(_buttonRadius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: isEnabled
                  ? () => Navigator.of(context).pop(true)
                  : null,
              child: SizedBox(
                height: _buttonHeight,
                child: Center(
                  child: Text(
                    'Отправить жалобу',
                    style: _buttonTextStyle.copyWith(
                      color: isEnabled
                          ? AppColors.darkCharcoal
                          : AppColors.navInactive,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ReportSentSnackBarContent extends StatelessWidget {
  const ReportSentSnackBarContent({super.key});

  static const double _radius = 14.0;
  static const double _minHeight = 58.0;
  static const double _padding = 16.0;
  static const double _gap = 12.0;
  static const double _iconSize = 24.0;
  static const double _blurSigma = 17.5; // blur 35px в CSS = sigma 17.5

  static const TextStyle _textStyle = TextStyle(
    fontFamily: 'Inter Tight',
    color: AppColors.white,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    height: 20.0 / 14.0,
    letterSpacing: 0.42,
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.snackbarShadow,
            offset: Offset(0, 8),
            blurRadius: 24.0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: _blurSigma, sigmaY: _blurSigma),
          child: Container(
            constraints: const BoxConstraints(minHeight: _minHeight),
            padding: const EdgeInsets.all(_padding),
            color: AppColors.snackbarSurface,
            child: Row(
              spacing: _gap,
              children: [
                SvgPicture.asset(
                  'assets/icons/check_circle.svg',
                  width: _iconSize,
                  height: _iconSize,
                  colorFilter: const ColorFilter.mode(
                    AppColors.brandPrimary,
                    BlendMode.srcIn,
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Ваша жалоба была отправлена на проверку модерации',
                    style: _textStyle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}