import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/ui/main_screen.dart';
import '../../home/ui/qr_screen.dart';
import '../../home/ui/widgets/custom_bottom_nav_bar.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';

class MyProfileScreen extends StatefulWidget {
  final ValueChanged<int>? onSelectTab;

  const MyProfileScreen({
    super.key,
    this.onSelectTab,
  });

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  static const int _profileNavIndex = 4;

  // Геометрия из Figma (кадр 375 px; отсчёт сверху — от нижней границы статус-бара)
  static const double _cardTopOffset = 205.0;
  static const double _cardRadius = 24.0;
  static const double _avatarSize = 94.0;
  static const double _avatarOverlap = 48.0;
  static const double _headerGap = 12.0;
  static const double _headerHeight = 56.0;
  static const double _sidePadding = 16.0;
  static const double _tabsHeight = 44.0;
  static const double _tabHeight = 37.0;
  static const double _tabWidth = 104.0;

  static const String _fontFamily = 'Inter Tight';

  static const TextStyle _mutedTextStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.textMuted,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    height: 20.0 / 14.0,
    letterSpacing: 0.42,
  );

  static const TextStyle _buttonLabelStyle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    height: 18.0 / 12.0,
  );

  static const List<String> _tabLabels = ['Публикации', 'Истории', 'О себе'];

  // Переменные состояния
  bool isLoading = true;
  String? errorMessage;
  UserProfileResponse? profileData;

  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserProfile();
  }

  Future<void> _loadCurrentUserProfile() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await ApiClient().getCurrentUserProfile();
      if (!mounted) return;
      setState(() {
        profileData = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'Не удалось загрузить данные профиля';
        isLoading = false;
      });
    }
  }

  /// Обработчик переключения вкладок нижней панели ("Главная", "Поиск", "Чаты")
  void _openMainTab(int index) {
    if (index == _profileNavIndex) return;

    if (widget.onSelectTab != null) {
      widget.onSelectTab!(index);
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            MainScreen(initialIndex: index),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
      (route) => false,
    );
  }

  void _handleBackTap() {
    _openMainTab(0);
  }

  Future<void> _openEditProfile() async {
    if (profileData == null) return;
    final bool? updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(profileData: profileData!),
      ),
    );
    if (updated == true && mounted) {
      _loadCurrentUserProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.paddingOf(context).top;
    final double cardTop = topInset + _cardTopOffset;
    final double footerHeight = CustomBottomNavBar.footerHeight(context);
    final String? coverUrl = profileData?.coverUrl;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      extendBody: true,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1. Верхняя базовая зона / Обложка профиля (за скруглёнными углами карточки)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: cardTop + _cardRadius,
            child: (coverUrl != null && coverUrl.isNotEmpty)
                ? Image.network(
                    coverUrl,
                    width: double.infinity,
                    height: cardTop + _cardRadius,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const ColoredBox(color: AppColors.darkCharcoal),
                  )
                : const ColoredBox(color: AppColors.darkCharcoal),
          ),
          // 2. Шапка
          Positioned(
            top: topInset + _headerGap,
            left: 0,
            right: 0,
            child: _buildHeader(),
          ),
          // 3. Карточка контента со скруглением сверху
          Positioned.fill(
            top: cardTop,
            child: _buildCard(footerHeight),
          ),
          // 4. Аватар на стыке верхней зоны и карточки
          Positioned(
            top: cardTop - _avatarOverlap,
            left: _sidePadding,
            child: _buildMainAvatar(),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _profileNavIndex,
        onSelectTab: _openMainTab,
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: _headerHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
        child: Row(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _handleBackTap,
              child: SvgPicture.asset(
                'assets/icons/back.svg',
                width: 24.0,
                height: 24.0,
                colorFilter: const ColorFilter.mode(
                  AppColors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
            const SizedBox(width: 12.0),
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontFamily: 'SF Pro Rounded',
                  fontSize: 28.0,
                  fontWeight: FontWeight.w500,
                  height: 1.0,
                ),
                children: [
                  TextSpan(
                    text: 'Фли',
                    style: TextStyle(color: AppColors.white),
                  ),
                  TextSpan(
                    text: 'кер',
                    style: TextStyle(color: AppColors.brandPrimary),
                  ),
                ],
              ),
            ),
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
                if (mounted) {
                  _loadCurrentUserProfile();
                }
              },
              child: SvgPicture.asset(
                'assets/icons/settings.svg',
                width: 24.0,
                height: 24.0,
                colorFilter: const ColorFilter.mode(
                  AppColors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(double footerHeight) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgDark, AppColors.bgDarkEnd],
        ),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(_cardRadius),
        ),
      ),
      child: isLoading
          ? Padding(
              padding: EdgeInsets.only(bottom: footerHeight),
              child: const Center(
                child: CircularProgressIndicator(
                  color: AppColors.brandPrimary,
                ),
              ),
            )
          : errorMessage != null
              ? Padding(
                  padding: EdgeInsets.only(
                    left: _sidePadding,
                    right: _sidePadding,
                    bottom: footerHeight,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: _fontFamily,
                            color: AppColors.white,
                            fontSize: 15.0,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16.0),
                        SizedBox(
                          width: 160.0,
                          child: _buildActionButton(
                            label: 'Повторить',
                            isFilled: true,
                            onPressed: _loadCurrentUserProfile,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: _avatarSize - _avatarOverlap + 16.0),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: _sidePadding),
                      child: _buildProfileInfo(),
                    ),
                    const SizedBox(height: 16.0),
                    _buildTabSwitcher(),
                    Expanded(child: _buildTabContent(footerHeight)),
                  ],
                ),
    );
  }

  Widget _buildMainAvatar() {
    final String initial = profileData?.initial ?? 'А';
    final String? avatarUrl = profileData?.avatarUrl;

    Widget buildInitialText() {
      return Text(
        initial,
        style: const TextStyle(
          fontFamily: _fontFamily,
          color: AppColors.white,
          fontSize: 32.0,
          fontWeight: FontWeight.w400,
        ),
      );
    }

    return Container(
      width: _avatarSize,
      height: _avatarSize,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.bgDark,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.strokeDark,
          width: 1.0,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: (avatarUrl != null && avatarUrl.isNotEmpty)
          ? ClipOval(
              child: Image.network(
                avatarUrl,
                width: _avatarSize,
                height: _avatarSize,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Center(child: buildInitialText()),
              ),
            )
          : buildInitialText(),
    );
  }

  Widget _buildProfileInfo() {
    final String username = profileData?.username ?? '';
    final String rawBio = profileData?.bio ?? '';
    final String bio =
        rawBio == 'Пользователь пока ничего не рассказал о себе' ? '' : rawBio;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          username,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: _fontFamily,
            color: AppColors.white,
            fontSize: 20.0,
            fontWeight: FontWeight.w500,
            height: 30.0 / 20.0,
          ),
        ),
        const SizedBox(height: 4.0),
        Text(
          bio.isEmpty ? 'О вас пока ничего не известно...' : bio,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: _mutedTextStyle,
        ),
        const SizedBox(height: 16.0),
        _buildActionButtons(),
        const SizedBox(height: 16.0),
        _buildFriendsRow(),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          flex: 168,
          child: _buildActionButton(
            label: 'Редактировать профиль',
            isFilled: true,
            onPressed: _openEditProfile,
          ),
        ),
        const SizedBox(width: 8.0),
        Expanded(
          flex: 167,
          child: _buildActionButton(
            label: 'Поделиться профилем',
            isFilled: false,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const QrScreen()),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required bool isFilled,
    required VoidCallback onPressed,
  }) {
    final Color foreground =
        isFilled ? AppColors.darkCharcoal : AppColors.brandPrimary;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowXs,
            offset: const Offset(0, 1),
            blurRadius: isFilled ? 2.0 : 1.0,
          ),
        ],
      ),
      child: SizedBox(
        height: 48.0,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            backgroundColor:
                isFilled ? AppColors.brandPrimary : Colors.transparent,
            foregroundColor: foreground,
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            side: const BorderSide(
              color: AppColors.brandPrimary,
              width: 1.0,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: _buttonLabelStyle.copyWith(color: foreground),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFriendsRow() {
    final int friendsCount = profileData?.friendsCount ?? 0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          friendsCount == 0 ? 'У вас пока нет друзей' : '$friendsCount друзей',
          style: _mutedTextStyle,
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _openMainTab(1),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Найти друзей',
                style: _buttonLabelStyle.copyWith(
                  color: AppColors.brandPrimary,
                ),
              ),
              const SizedBox(width: 4.0),
              SvgPicture.asset(
                'assets/icons/chevron_right.svg',
                width: 16.0,
                height: 16.0,
                colorFilter: const ColorFilter.mode(
                  AppColors.brandPrimary,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabSwitcher() {
    return Container(
      height: _tabsHeight,
      padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.darkCharcoal, width: 1.0),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16.0,
        children: [
          for (int i = 0; i < _tabLabels.length; i++)
            if (i < _tabLabels.length - 1)
              SizedBox(width: _tabWidth, child: _buildTab(i))
            else
              Expanded(child: _buildTab(i)),
        ],
      ),
    );
  }

  Widget _buildTab(int index) {
    final bool isActive = _selectedTab == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        height: _tabHeight,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: isActive
              ? const Border(
                  bottom: BorderSide(
                    color: AppColors.brandPrimary,
                    width: 2.0,
                  ),
                )
              : null,
        ),
        child: Text(
          _tabLabels[index],
          maxLines: 1,
          style: TextStyle(
            fontFamily: _fontFamily,
            color: isActive ? AppColors.brandPrimary : AppColors.textMuted,
            fontSize: 14.0,
            fontWeight: FontWeight.w500,
            height: 20.0 / 14.0,
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(double footerHeight) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double minHeight = constraints.maxHeight - footerHeight;

        return SingleChildScrollView(
          padding: EdgeInsets.only(bottom: footerHeight),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: minHeight > 0 ? minHeight : 0,
            ),
            child: Center(
              child: _selectedTab == 0
                  ? _buildEmptyPosts()
                  : const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyPosts() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/empty_posts_illustration.png',
          width: 300.0,
          height: 206.0,
          fit: BoxFit.cover,
        ),
        const SizedBox(height: 4.0),
        const Text(
          'Пока нет публикаций',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: _fontFamily,
            color: AppColors.white,
            fontSize: 16.0,
            fontWeight: FontWeight.w500,
            height: 24.0 / 16.0,
            letterSpacing: 0.96,
          ),
        ),
        const SizedBox(height: 4.0),
        const SizedBox(
          width: 263.0,
          child: Text(
            'Создайте первую публикацию и поделитесь моментом',
            textAlign: TextAlign.center,
            style: _mutedTextStyle,
          ),
        ),
      ],
    );
  }
}