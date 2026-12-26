import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/ui/main_screen.dart';
import '../../home/ui/widgets/alien_profile_options_sheet.dart';
import '../../home/ui/widgets/custom_bottom_nav_bar.dart';
import '../../home/ui/widgets/report_user_sheet.dart';

class AlienProfileScreen extends StatefulWidget {
  final int userId;
  final int initialNavIndex;

  const AlienProfileScreen({
    super.key,
    required this.userId,
    this.initialNavIndex = 1,
  });

  @override
  State<AlienProfileScreen> createState() => _AlienProfileScreenState();
}

class _AlienProfileScreenState extends State<AlienProfileScreen> {
  late int _selectedNavIndex;

  // Переменные состояния
  bool isLoading = true;
  String? errorMessage;
  UserProfileResponse? profileData;

  // Единая геометрия из Figma (идентично MyProfileScreen)
  static const double _cardTopOffset = 205.0;
  static const double _cardRadius = 24.0;
  static const double _avatarSize = 94.0;
  static const double _avatarOverlap = 48.0;
  static const double _headerGap = 12.0;
  static const double _headerHeight = 56.0;
  static const double _sidePadding = 16.0;
  static const double _tabsHeight = 44.0;

  static const String _fontFamily = 'Inter Tight';

  static const List<String> _friendAvatarAssets = [
    'assets/icons/avatar_1.svg',
    'assets/icons/avatar_2.svg',
    'assets/icons/avatar_3.svg',
  ];

  @override
  void initState() {
    super.initState();
    _selectedNavIndex = widget.initialNavIndex;
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await ApiClient().getUserProfile(widget.userId);
      if (!mounted) return;
      setState(() {
        profileData = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'Не удалось загрузить профиль пользователя';
        isLoading = false;
      });
    }
  }

  void _onSelectNavTab(int index) {
    if (index == widget.initialNavIndex && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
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

  void _showProfileOptions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => AlienProfileOptionsSheet(
        onReportTap: () async {
          Navigator.pop(sheetContext);

          final bool? result = await showModalBottomSheet<bool>(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            builder: (context) => const ReportUserSheet(),
          );

          if (result == true && mounted) {
            final double bottomOffset =
                CustomBottomNavBar.footerHeight(this.context) + 12.0;
            ScaffoldMessenger.of(this.context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0.0,
                  behavior: SnackBarBehavior.floating,
                  padding: EdgeInsets.zero,
                  margin: EdgeInsets.fromLTRB(
                    _sidePadding,
                    0.0,
                    _sidePadding,
                    bottomOffset,
                  ),
                  content: const ReportSentSnackBarContent(),
                ),
              );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.paddingOf(context).top;
    final double cardTop = topInset + _cardTopOffset;
    final double footerHeight = CustomBottomNavBar.footerHeight(context);
    final String? coverUrl = profileData?.coverUrl;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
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
            // 2. Шапка поверх обложки
            Positioned(
              top: topInset + _headerGap,
              left: 0,
              right: 0,
              child: _buildHeader(context),
            ),
            // 3. Карточка контента со скруглением сверху 24px
            Positioned.fill(
              top: cardTop,
              child: _buildCard(footerHeight),
            ),
            // 4. Аватар на стыке верхней зоны и карточки
            if (!isLoading && errorMessage == null)
              Positioned(
                top: cardTop - _avatarOverlap,
                left: _sidePadding,
                child: _buildMainAvatar(),
              ),
          ],
        ),
        bottomNavigationBar: CustomBottomNavBar(
          currentIndex: _selectedNavIndex,
          onSelectTab: _onSelectNavTab,
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: _headerHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
        child: Row(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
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
              onTap: () => _showProfileOptions(context),
              child: SvgPicture.asset(
                'assets/icons/more.svg',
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
                          height: 44.0,
                          child: ElevatedButton(
                            onPressed: _loadProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandPrimary,
                              foregroundColor: AppColors.darkCharcoal,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24.0,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                            ),
                            child: const Text(
                              'Повторить',
                              style: TextStyle(
                                fontFamily: _fontFamily,
                                fontSize: 14.0,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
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
                      child: _buildNameAndBio(),
                    ),
                    const SizedBox(height: 16.0),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: _sidePadding),
                      child: _buildActionButtons(),
                    ),
                    const SizedBox(height: 16.0),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: _sidePadding),
                      child: _buildStatsRow(),
                    ),
                    const SizedBox(height: 16.0),
                    _buildTabBar(),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildEmptyPostsPlaceholder(footerHeight),
                          _buildEmptyPostsPlaceholder(footerHeight),
                          _buildAboutTab(footerHeight),
                        ],
                      ),
                    ),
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

  Widget _buildNameAndBio() {
    final String username = profileData?.username ?? '';
    final String bio = profileData?.bio ?? '';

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
          bio,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: _fontFamily,
            color: AppColors.textMuted,
            fontSize: 14.0,
            fontWeight: FontWeight.w400,
            height: 20.0 / 14.0,
            letterSpacing: 0.42,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    const Color brandColor = AppColors.brandPrimary;
    const Color darkText = AppColors.darkCharcoal;
    const Color inactiveBg = Color(0xFF27272A);

    final String status = profileData?.friendshipStatus ?? 'none';

    final bool isNone = status == 'none';
    final bool isRequestSent = status == 'request_sent';
    final bool isFriends = status == 'friends';
    final bool isSelf = status == 'self';

    String primaryButtonText = 'Добавить в друзья';
    if (isRequestSent) {
      primaryButtonText = 'Заявка отправлена';
    } else if (isFriends) {
      primaryButtonText = 'В друзьях';
    } else if (isSelf) {
      primaryButtonText = 'Это ваш профиль';
    }

    final Color primaryBgColor = isNone ? brandColor : inactiveBg;
    final Color primaryFgColor = isNone ? darkText : Colors.white;

    return SizedBox(
      height: 48.0,
      child: Row(
        children: [
          Expanded(
            flex: 168,
            child: SizedBox(
              height: 48.0,
              child: ElevatedButton(
                onPressed: isNone
                    ? () {
                        setState(() {
                          if (profileData != null) {
                            profileData = UserProfileResponse(
                              id: profileData!.id,
                              username: profileData!.username,
                              bio: profileData!.bio,
                              avatarUrl: profileData!.avatarUrl,
                              coverUrl: profileData!.coverUrl,
                              friendsCount: profileData!.friendsCount,
                              friendshipStatus: 'request_sent',
                            );
                          }
                        });
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBgColor,
                  foregroundColor: primaryFgColor,
                  disabledBackgroundColor: inactiveBg,
                  disabledForegroundColor: Colors.white70,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isNone) ...[
                      SvgPicture.asset(
                        'assets/icons/add_friend.svg',
                        width: 20.0,
                        height: 20.0,
                        colorFilter: const ColorFilter.mode(
                          darkText,
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 8.0),
                    ],
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          primaryButtonText,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: _fontFamily,
                            color: isNone ? darkText : Colors.white70,
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            height: 18.0 / 12.0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            flex: 167,
            child: SizedBox(
              height: 48.0,
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: brandColor,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  side: const BorderSide(
                    color: brandColor,
                    width: 1.0,
                    strokeAlign: BorderSide.strokeAlignInside,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/chat.svg',
                      width: 20.0,
                      height: 20.0,
                      colorFilter: const ColorFilter.mode(
                        brandColor,
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    const Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Написать сообщение',
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: _fontFamily,
                            color: brandColor,
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            height: 18.0 / 12.0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    final int friendsCount = profileData?.friendsCount ?? 0;
    final int visibleAvatarsCount = friendsCount > 3 ? 3 : friendsCount;
    final bool showPlusBadge = friendsCount > 3;
    final int totalCircles = visibleAvatarsCount + (showPlusBadge ? 1 : 0);

    final double stackWidth =
        totalCircles > 0 ? 32.0 + (totalCircles - 1) * 22.0 : 0.0;

    return SizedBox(
      height: 48.0,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (friendsCount > 0) ...[
            SizedBox(
              width: stackWidth,
              height: 32.0,
              child: Stack(
                children: [
                  for (int i = 0; i < visibleAvatarsCount; i++)
                    Positioned(
                      left: i * 22.0,
                      child: _buildMiniFriendAvatar(_friendAvatarAssets[i]),
                    ),
                  if (showPlusBadge)
                    Positioned(
                      left: visibleAvatarsCount * 22.0,
                      child: _buildMiniFriendBadge('+${friendsCount - 3}'),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 6.0),
          ],
          Text(
            '$friendsCount друзей',
            style: const TextStyle(
              fontFamily: _fontFamily,
              color: AppColors.textFriends,
              fontSize: 14.0,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.42,
              height: 20.0 / 14.0,
            ),
          ),
          const Spacer(),
          SvgPicture.asset(
            'assets/icons/chevron_right.svg',
            width: 24.0,
            height: 24.0,
            colorFilter: const ColorFilter.mode(
              AppColors.white,
              BlendMode.srcIn,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniFriendAvatar(String assetPath) {
    return Container(
      width: 32.0,
      height: 32.0,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.badgeStroke,
        border: Border.all(
          color: AppColors.bgDark,
          width: 1.5,
        ),
      ),
      child: ClipOval(
        child: SvgPicture.asset(
          assetPath,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildMiniFriendBadge(String text) {
    return Container(
      width: 32.0,
      height: 32.0,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xCC000000),
        border: Border.all(
          color: AppColors.badgeStroke,
          width: 1.0,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: _fontFamily,
          color: AppColors.badgeText,
          fontSize: 14.0,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.42,
          height: 20.0 / 14.0,
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      height: _tabsHeight,
      padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.darkCharcoal,
            width: 1.0,
          ),
        ),
      ),
      child: const TabBar(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorColor: AppColors.brandPrimary,
        indicatorWeight: 2.0,
        labelColor: AppColors.brandPrimary,
        unselectedLabelColor: AppColors.textMuted,
        labelPadding: EdgeInsets.symmetric(horizontal: 8.0),
        labelStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14.0,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14.0,
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          Tab(text: 'Публикации'),
          Tab(text: 'Истории'),
          Tab(text: 'О себе'),
        ],
      ),
    );
  }

  Widget _buildEmptyPostsPlaceholder(double footerHeight) {
    return Center(
      child: Padding(
        padding: EdgeInsets.only(
          left: _sidePadding,
          right: _sidePadding,
          bottom: footerHeight,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/empty_posts.svg',
              width: 54.0,
              height: 54.0,
              colorFilter: const ColorFilter.mode(
                AppColors.white,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 4.0),
            const Text(
              'Пока нет публикаций',
              style: TextStyle(
                fontFamily: _fontFamily,
                color: AppColors.white,
                fontSize: 16.0,
                fontWeight: FontWeight.w600,
                height: 20.0 / 16.0,
              ),
            ),
            const SizedBox(height: 4.0),
            const Text(
              'Публикации появятся здесь после размещения',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: _fontFamily,
                color: AppColors.textMuted,
                fontSize: 13.0,
                fontWeight: FontWeight.w400,
                height: 18.0 / 13.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutTab(double footerHeight) {
    final String bio = profileData?.bio ?? '';

    return Padding(
      padding: EdgeInsets.only(
        left: _sidePadding,
        right: _sidePadding,
        top: 16.0,
        bottom: footerHeight,
      ),
      child: Align(
        alignment: Alignment.topLeft,
        child: Text(
          bio,
          style: const TextStyle(
            fontFamily: _fontFamily,
            color: AppColors.white,
            fontSize: 14.0,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}