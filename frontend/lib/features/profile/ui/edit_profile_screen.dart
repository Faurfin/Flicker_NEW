import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';

class EditProfileScreen extends StatefulWidget {
  final UserProfileResponse? profileData;
  final String? initialUsername;
  final String? initialBio;
  final String? initialAvatarUrl;
  final String? initialCoverUrl;

  const EditProfileScreen({
    super.key,
    this.profileData,
    this.initialUsername,
    this.initialBio,
    this.initialAvatarUrl,
    this.initialCoverUrl,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // Геометрия из Figma (кадр 375 px; отсчёт от нижней границы статус-бара)
  static const double _sheetTopOffset = 24.0;
  static const double _sheetRadius = 24.0;
  static const double _topBarTopGap = 12.0;
  static const double _topBarHeight = 56.0;
  static const double _sidePadding = 16.0;
  static const double _sectionGap = 24.0;
  static const double _coverHeight = 130.0;
  static const double _coverRadius = 12.0;
  static const double _avatarBoxSize = 92.0;
  static const double _avatarSize = 85.0;
  static const double _avatarBadgeOffset = 54.0;
  static const double _avatarBadgePadding = 10.0;
  static const double _iconSize = 18.0;
  static const double _fieldRadius = 8.0;
  static const double _nameFieldHeight = 52.0;
  static const double _bioFieldHeight = 167.0;
  static const double _fieldPadding = 12.0;
  static const int _bioMaxLength = 150;

  static const String _fontFamily = 'Inter Tight';

  static const TextStyle _sectionLabelStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.textFriends,
    fontSize: 14.0,
    fontWeight: FontWeight.w500,
    height: 20.0 / 14.0,
    letterSpacing: 0.42,
  );

  static const TextStyle _fieldLabelStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.textMuted,
    fontSize: 14.0,
    fontWeight: FontWeight.w500,
    height: 20.0 / 14.0,
    letterSpacing: 0.42,
  );

  static const TextStyle _inputTextStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.white,
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    height: 24.0 / 16.0,
    letterSpacing: 0.96,
  );

  static const TextStyle _counterStyle = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.textCounter,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    height: 20.0 / 14.0,
    letterSpacing: 0.42,
  );

  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _bioController;

  String _originalName = '';
  String _originalBio = '';

  String? _avatarUrl;
  String? _coverUrl;

  Uint8List? _newAvatarBytes;
  Uint8List? _newCoverBytes;

  bool _isFetching = false;
  bool _hasChanges = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final String initialName =
        widget.profileData?.username ?? widget.initialUsername ?? '';
    final String rawBio = widget.profileData?.bio ?? widget.initialBio ?? '';
    final String initialBio =
        rawBio == 'Пользователь пока ничего не рассказал о себе' ? '' : rawBio;

    _originalName = initialName.trim();
    _originalBio = initialBio.trim();

    _avatarUrl = widget.profileData?.avatarUrl ?? widget.initialAvatarUrl;
    _coverUrl = widget.profileData?.coverUrl ?? widget.initialCoverUrl;

    _nameController = TextEditingController(text: initialName);
    _bioController = TextEditingController(text: initialBio);

    _nameController.addListener(_onFieldsChanged);
    _bioController.addListener(_onFieldsChanged);

    if (widget.profileData == null &&
        (widget.initialUsername == null ||
            widget.initialUsername!.trim().isEmpty)) {
      _isFetching = true;
      _fetchCurrentProfile();
    }
  }

  Future<void> _fetchCurrentProfile() async {
    try {
      final data = await ApiClient().getCurrentUserProfile();
      if (!mounted) return;

      final String cleanBio =
          data.bio == 'Пользователь пока ничего не рассказал о себе'
              ? ''
              : data.bio;

      _originalName = data.username.trim();
      _originalBio = cleanBio.trim();
      _avatarUrl = data.avatarUrl;
      _coverUrl = data.coverUrl;

      _nameController.text = data.username;
      _bioController.text = cleanBio;

      setState(() {
        _hasChanges = false;
        _isFetching = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isFetching = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.removeListener(_onFieldsChanged);
    _bioController.removeListener(_onFieldsChanged);
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _onFieldsChanged() {
    final bool nameChanged = _nameController.text.trim() != _originalName;
    final bool bioChanged = _bioController.text.trim() != _originalBio;
    final bool imagesChanged =
        _newAvatarBytes != null || _newCoverBytes != null;
    final bool hasValidName = _nameController.text.trim().isNotEmpty;

    final bool nextHasChanges =
        hasValidName && (nameChanged || bioChanged || imagesChanged);

    setState(() {
      _hasChanges = nextHasChanges;
    });
  }

  Future<void> _pickAvatar() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    if (!mounted) return;

    setState(() {
      _newAvatarBytes = bytes;
      _hasChanges = _nameController.text.trim().isNotEmpty;
    });
  }

  Future<void> _pickCover() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    if (!mounted) return;

    setState(() {
      _newCoverBytes = bytes;
      _hasChanges = _nameController.text.trim().isNotEmpty;
    });
  }

  Future<void> _saveChanges() async {
    if (!_hasChanges || _isSaving) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    try {
      final String? avatarBase64 =
          _newAvatarBytes != null ? base64Encode(_newAvatarBytes!) : null;
      final String? coverBase64 =
          _newCoverBytes != null ? base64Encode(_newCoverBytes!) : null;

      final bool success = await ApiClient().updateUserProfile(
        name: _nameController.text.trim(),
        bio: _bioController.text.trim(),
        avatarBase64: avatarBase64,
        coverBase64: coverBase64,
      );

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pop(true);
      } else {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Не удалось сохранить изменения профиля'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ошибка сети при сохранении профиля'),
        ),
      );
    }
  }

  String get _initial {
    final trimmed = _nameController.text.trim();
    if (trimmed.isEmpty) {
      return widget.profileData?.initial ?? 'А';
    }
    return trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.darkCharcoal,
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(top: topInset + _sheetTopOffset),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.bgDark, AppColors.bgDarkEnd],
                ),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(_sheetRadius),
                ),
              ),
              child: SizedBox.expand(
                child: Column(
                  children: [
                    _buildTopBar(),
                    Expanded(
                      child: _isFetching
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.brandPrimary,
                              ),
                            )
                          : _buildContent(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_isSaving)
            const Positioned.fill(
              child: ColoredBox(
                color: Colors.black54,
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.brandPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.only(top: _topBarTopGap),
      child: SizedBox(
        height: _topBarHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
          child: Row(
            spacing: 12.0,
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _isSaving ? null : () => Navigator.maybePop(context),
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
                        'Профиль',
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
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: (_hasChanges && !_isSaving && !_isFetching)
                    ? _saveChanges
                    : null,
                child: Text(
                  'Сохранить',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: _hasChanges
                        ? AppColors.brandPrimary
                        : AppColors.brandDisabled,
                    fontSize: 16.0,
                    fontWeight: FontWeight.w600,
                    height: 24.0 / 16.0,
                    letterSpacing: 0.96,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        _sidePadding,
        12.0,
        _sidePadding,
        _sectionGap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _sectionGap,
        children: [
          _buildCoverSection(),
          _buildAvatarSection(),
          _buildNameField(),
          _buildBioField(),
        ],
      ),
    );
  }

  Widget _buildCoverSection() {
    Widget? coverImage;
    if (_newCoverBytes != null) {
      coverImage = Image.memory(
        _newCoverBytes!,
        width: double.infinity,
        height: _coverHeight,
        fit: BoxFit.cover,
      );
    } else if (_coverUrl != null && _coverUrl!.isNotEmpty) {
      coverImage = Image.network(
        _coverUrl!,
        width: double.infinity,
        height: _coverHeight,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8.0,
      children: [
        const Text('Обложка профиля', style: _sectionLabelStyle),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _pickCover,
          child: Container(
            width: double.infinity,
            height: _coverHeight,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(_coverRadius),
            ),
            child: Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                if (coverImage != null) coverImage,
                Center(child: _buildCameraIcon()),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8.0,
      children: [
        const Text('Аватарка', style: _sectionLabelStyle),
        SizedBox(
          width: _avatarBoxSize,
          height: _avatarBoxSize,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(top: 0, left: 0, child: _buildAvatar()),
              Positioned(
                top: _avatarBadgeOffset,
                left: _avatarBadgeOffset,
                child: _buildAvatarBadge(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar() {
    Widget buildInitialText() {
      return Text(
        _initial,
        style: const TextStyle(
          fontFamily: _fontFamily,
          color: AppColors.white,
          fontSize: 36.0,
          fontWeight: FontWeight.w400,
        ),
      );
    }

    Widget avatarContent;
    if (_newAvatarBytes != null) {
      avatarContent = ClipOval(
        child: Image.memory(
          _newAvatarBytes!,
          width: _avatarSize,
          height: _avatarSize,
          fit: BoxFit.cover,
        ),
      );
    } else if (_avatarUrl != null && _avatarUrl!.isNotEmpty) {
      avatarContent = ClipOval(
        child: Image.network(
          _avatarUrl!,
          width: _avatarSize,
          height: _avatarSize,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              Center(child: buildInitialText()),
        ),
      );
    } else {
      avatarContent = buildInitialText();
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _pickAvatar,
      child: Container(
        width: _avatarSize,
        height: _avatarSize,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.bgDark, AppColors.bgDarkEnd],
          ),
          border: Border.all(
            color: AppColors.strokeDark,
            width: 1.0,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: avatarContent,
      ),
    );
  }

  Widget _buildAvatarBadge() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _pickAvatar,
      child: Container(
        padding: const EdgeInsets.all(_avatarBadgePadding),
        decoration: const BoxDecoration(
          color: AppColors.avatarBadge,
          shape: BoxShape.circle,
        ),
        child: _buildCameraIcon(),
      ),
    );
  }

  Widget _buildCameraIcon() {
    return SvgPicture.asset(
      'assets/icons/camera.svg',
      width: _iconSize,
      height: _iconSize,
      colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
    );
  }

  Widget _buildNameField() {
    return _buildLabeledField(
      label: 'Отображаемое имя',
      field: SizedBox(
        height: _nameFieldHeight,
        child: TextFormField(
          controller: _nameController,
          expands: true,
          maxLines: null,
          textAlignVertical: TextAlignVertical.center,
          style: _inputTextStyle,
          cursorColor: AppColors.brandPrimary,
          decoration: _inputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: _fieldPadding,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBioField() {
    final int remainingChars = _bioMaxLength - _bioController.text.length;

    return _buildLabeledField(
      label: 'О себе',
      field: SizedBox(
        height: _bioFieldHeight,
        child: Stack(
          children: [
            TextFormField(
              controller: _bioController,
              expands: true,
              maxLines: null,
              textAlignVertical: TextAlignVertical.top,
              inputFormatters: [
                LengthLimitingTextInputFormatter(_bioMaxLength),
              ],
              style: _inputTextStyle,
              cursorColor: AppColors.brandPrimary,
              decoration: _inputDecoration(
                contentPadding: const EdgeInsets.fromLTRB(
                  _fieldPadding,
                  _fieldPadding,
                  _fieldPadding,
                  _fieldPadding + 24.0,
                ),
              ),
            ),
            Positioned(
              right: _fieldPadding,
              bottom: _fieldPadding,
              child: IgnorePointer(
                child: Text(
                  '${remainingChars >= 0 ? remainingChars : 0}',
                  style: _counterStyle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabeledField({required String label, required Widget field}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4.0,
      children: [
        Text(label, style: _fieldLabelStyle),
        field,
      ],
    );
  }

  InputDecoration _inputDecoration({required EdgeInsets contentPadding}) {
    const OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(_fieldRadius)),
      borderSide: BorderSide(color: AppColors.surfaceStroke, width: 1.0),
    );

    return InputDecoration(
      filled: true,
      fillColor: AppColors.surface,
      isDense: true,
      contentPadding: contentPadding,
      border: border,
      enabledBorder: border,
      focusedBorder: border,
    );
  }
}