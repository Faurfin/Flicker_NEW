import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';

class _SheetOption {
  final String iconPath;
  final String label;
  final bool isDestructive;

  const _SheetOption(this.iconPath, this.label, {this.isDestructive = false});
}

class AlienProfileOptionsSheet extends StatelessWidget {
  final VoidCallback onReportTap;

  const AlienProfileOptionsSheet({
    super.key,
    required this.onReportTap,
  });

  // Геометрия из Figma (bottom-sheet-container)
  static const EdgeInsets _containerPadding = EdgeInsets.fromLTRB(
    16.0,
    20.0,
    16.0,
    12.0,
  );
  static const double _cardGap = 12.0;
  static const double _cardRadius = 16.0;
  static const double _cardPadding = 10.0;
  static const double _itemPadding = 14.0;
  static const double _itemGap = 12.0;
  static const double _iconSize = 20.0;

  static const String _fontFamily = 'Inter Tight';

  static const TextStyle _itemTextStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.white,
    fontSize: 16.0,
    fontWeight: FontWeight.w500,
    height: 24.0 / 16.0,
    letterSpacing: 0.96,
  );

  static const List<_SheetOption> _options = [
    _SheetOption('assets/icons/share.svg', 'Поделиться профилем'),
    _SheetOption('assets/icons/copy_link.svg', 'Скопировать ссылку'),
    _SheetOption('assets/icons/report.svg', 'Пожаловаться'),
    _SheetOption(
      'assets/icons/block.svg',
      'Заблокировать',
      isDestructive: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: _containerPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _cardGap,
          children: [
            _buildCard(
              child: Padding(
                padding: const EdgeInsets.all(_cardPadding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < _options.length; i++)
                      _buildOption(
                        _options[i],
                        showDivider: i < _options.length - 1,
                      ),
                  ],
                ),
              ),
            ),
            _buildCard(
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                child: const Padding(
                  padding: EdgeInsets.all(_itemPadding),
                  child: Center(child: Text('Отмена', style: _itemTextStyle)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Material(
      color: AppColors.darkCharcoal,
      borderRadius: BorderRadius.circular(_cardRadius),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _buildOption(_SheetOption option, {required bool showDivider}) {
    final Color color =
        option.isDestructive ? AppColors.destructive : AppColors.white;

    return InkWell(
      onTap: () {
        if (option.label == 'Пожаловаться') {
          onReportTap();
        }
      },
      child: Container(
        padding: const EdgeInsets.all(_itemPadding),
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(
                  bottom: BorderSide(color: AppColors.menuDivider, width: 1.0),
                )
              : null,
        ),
        child: Row(
          spacing: _itemGap,
          children: [
            SvgPicture.asset(
              option.iconPath,
              width: _iconSize,
              height: _iconSize,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            Expanded(
              child: Text(
                option.label,
                style: _itemTextStyle.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}