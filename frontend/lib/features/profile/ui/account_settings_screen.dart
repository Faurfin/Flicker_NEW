import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  // Геометрия из Figma (кадр 375 px; отсчёт от нижней границы статус-бара)
  static const double _topBarTopGap = 12.0;
  static const double _topBarHeight = 56.0;
  static const double _sidePadding = 16.0;
  static const double _contentTopGap = 16.0;
  static const double _rowVerticalPadding = 16.0;
  static const double _rowGap = 8.0;
  static const double _chevronSize = 20.0;
  static const double _dividerGroupPadding = 12.0;
  static const double _deleteButtonHeight = 52.0;
  static const double _deleteButtonRadius = 8.0;

  static const String _fontFamily = 'Inter Tight';

  static const TextStyle _labelStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.textFriends,
    fontSize: 14.0,
    fontWeight: FontWeight.w500,
    height: 20.0 / 14.0,
    letterSpacing: 0.42,
  );

  static const TextStyle _valueStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.white,
    fontSize: 16.0,
    fontWeight: FontWeight.w500,
    height: 24.0 / 16.0,
    letterSpacing: 0.96,
  );

  static const TextStyle _deleteTextStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.danger,
    fontSize: 16.0,
    fontWeight: FontWeight.w600,
    height: 24.0 / 16.0,
    letterSpacing: 0.96,
  );

  static const String _defaultMaskedPhone = '+7 ••• •••-••-••';
  static const String _loginMethod = 'По SMS';

  String _formattedPhone = '';

  @override
  void initState() {
    super.initState();
    _loadCurrentPhone();
  }

  Future<void> _loadCurrentPhone() async {
    final prefs = await SharedPreferences.getInstance();
    final rawPhone = prefs.getString('current_phone');

    if (!mounted) return;
    setState(() {
      _formattedPhone = _maskPhoneNumber(rawPhone);
    });
  }

  /// Форматирует номер вида +79261234567 в маску +7 ••• •••-45-67
  String _maskPhoneNumber(String? rawPhone) {
    if (rawPhone == null || rawPhone.trim().isEmpty) {
      return _defaultMaskedPhone;
    }

    final digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) {
      return _defaultMaskedPhone;
    }

    final lastFour = digits.substring(digits.length - 4);
    final part1 = lastFour.substring(0, 2);
    final part2 = lastFour.substring(2, 4);

    return '+7 ••• •••-$part1-$part2';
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
              _buildInfoRow(
                label: 'Номер телефона',
                value: _formattedPhone,
                hasChevron: true,
                onTap: () {},
              ),
              _buildDivider(),
              _buildInfoRow(label: 'Способ входа', value: _loginMethod),
              _buildDivider(),
              _buildDeleteButton(),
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
              'Учётная запись',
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

  Widget _buildInfoRow({
    required String label,
    required String value,
    bool hasChevron = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: _rowVerticalPadding),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _rowGap,
                children: [
                  Text(label, style: _labelStyle),
                  Text(value, style: _valueStyle),
                ],
              ),
            ),
            if (hasChevron)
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
    );
  }

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: _dividerGroupPadding),
      child: SizedBox(
        height: 1.0,
        child: ColoredBox(color: AppColors.surfaceStroke),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _rowVerticalPadding),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Container(
          height: _deleteButtonHeight,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.bgDark, AppColors.bgDarkEnd],
            ),
            borderRadius: BorderRadius.circular(_deleteButtonRadius),
            border: Border.all(
              color: AppColors.danger,
              width: 1.0,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowXs,
                offset: Offset(0, 1),
                blurRadius: 2.0,
              ),
            ],
          ),
          child: const Text('Удалить учётную запись', style: _deleteTextStyle),
        ),
      ),
    );
  }
}