import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef PrivacySettingsMap = Map<String, String>;
typedef SearchResultList = List<dynamic>;
typedef RecommendedUserList = List<RecommendedUser>;

/// Модель рекомендованного пользователя (GET /api/users/recommendations)
class RecommendedUser {
  final String id;
  final String username;
  final String subtitle;
  final String? avatar;

  const RecommendedUser({
    required this.id,
    required this.username,
    required this.subtitle,
    this.avatar,
  });

  factory RecommendedUser.fromJson(Map<String, dynamic> json) {
    final rawAvatar = (json['avatar'] ?? json['avatar_url']) as String?;
    return RecommendedUser(
      id: (json['id'] ?? '').toString(),
      username: (json['username'] ?? 'Пользователь') as String,
      subtitle: (json['subtitle'] ?? '') as String,
      avatar: UserProfileResponse.normalizeImageUrl(rawAvatar),
    );
  }
}

/// Модель ответа профиля пользователя (GET /api/users/{user_id} и GET /api/users/me)
class UserProfileResponse {
  static const String baseHost = 'http://localhost:8000';

  final int id;
  final String username;
  final String bio;
  final String? avatarUrl;
  final String? coverUrl;
  final int friendsCount;
  final String friendshipStatus; // 'none' | 'request_sent' | 'friends' | 'self'

  const UserProfileResponse({
    required this.id,
    required this.username,
    required this.bio,
    this.avatarUrl,
    this.coverUrl,
    required this.friendsCount,
    required this.friendshipStatus,
  });

  static String? normalizeImageUrl(String? rawUrl) {
    if (rawUrl == null) return null;
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty ||
        trimmed.contains('i.pravatar.cc') ||
        trimmed.contains('via.placeholder.com')) {
      return null;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return '$baseHost/${trimmed.replaceFirst(RegExp(r'^/+'), '')}';
  }

  factory UserProfileResponse.fromJson(Map<String, dynamic> json) {
    final rawAvatar = (json['avatar_url'] ?? json['avatar']) as String?;
    final rawCover = (json['cover_url'] ?? json['cover']) as String?;

    return UserProfileResponse(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      username: (json['username'] ?? 'Пользователь') as String,
      bio: (json['bio'] ?? '') as String,
      avatarUrl: normalizeImageUrl(rawAvatar),
      coverUrl: normalizeImageUrl(rawCover),
      friendsCount: (json['friends_count'] ?? 0) as int,
      friendshipStatus: (json['friendship_status'] ?? 'self') as String,
    );
  }

  /// Первая буква имени для аватарки, если avatar_url пустой
  String get initial {
    final trimmed = username.trim();
    if (trimmed.isEmpty) return 'А';
    return trimmed[0].toUpperCase();
  }
}

typedef UserProfileDetailResponse = UserProfileResponse;

class ApiClient {
  final Dio dio;

  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  ApiClient._internal()
      : dio = Dio(
          BaseOptions(
            baseUrl: 'http://localhost:8000/api',
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        );

  /// Поиск пользователей (GET /api/users/search)
  Future<SearchResultList> searchUsers(String query) async {
    final prefs = await SharedPreferences.getInstance();
    final currentPhone = prefs.getString('current_phone') ?? '';

    final response = await dio.get(
      '/users/search',
      queryParameters: {
        'q': query,
        if (currentPhone.isNotEmpty) 'phone_number': currentPhone,
      },
    );

    final List<dynamic> rawList = response.data as List<dynamic>;
    return rawList.map((item) {
      final map = Map<String, dynamic>.from(item as Map);
      final rawAvatar = map['avatar'] as String?;
      if (rawAvatar != null && rawAvatar.startsWith('/')) {
        map['avatar'] = '${UserProfileResponse.baseHost}$rawAvatar';
      }
      return map;
    }).toList();
  }

  /// Получение списка рекомендаций по общим интересам (GET /api/users/recommendations)
  Future<RecommendedUserList> getRecommendations() async {
    final prefs = await SharedPreferences.getInstance();
    final currentPhone = prefs.getString('current_phone') ?? '';

    if (currentPhone.isEmpty) {
      return [];
    }

    final response = await dio.get(
      '/users/recommendations',
      queryParameters: {
        'phone_number': currentPhone,
      },
    );

    final List<dynamic> rawList = response.data as List<dynamic>;
    return rawList
        .map((item) => RecommendedUser.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Получение данных профиля пользователя по ID
  Future<UserProfileResponse> getUserProfile(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final currentPhone = prefs.getString('current_phone');

    final response = await dio.get(
      '/users/$userId',
      queryParameters: {
        if (currentPhone != null && currentPhone.isNotEmpty)
          'phone_number': currentPhone,
      },
    );

    return UserProfileResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  /// Получение данных профиля текущего авторизованного пользователя (/api/users/me)
  Future<UserProfileResponse> getCurrentUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final currentPhone = prefs.getString('current_phone');

    if (currentPhone == null || currentPhone.isEmpty) {
      throw Exception('Номер телефона текущего пользователя не найден');
    }

    final meResponse = await dio.get(
      '/users/me',
      queryParameters: {'phone_number': currentPhone},
    );

    final meData = meResponse.data as Map<String, dynamic>;

    if (meData.containsKey('bio') && meData.containsKey('friends_count')) {
      return UserProfileResponse.fromJson(meData);
    }

    final int? userId = meData['id'] is int
        ? meData['id'] as int
        : int.tryParse(meData['id']?.toString() ?? '');

    if (userId != null) {
      try {
        return await getUserProfile(userId);
      } catch (_) {
        return UserProfileResponse.fromJson(meData);
      }
    }

    return UserProfileResponse.fromJson(meData);
  }

  /// Обновление профиля текущего пользователя (имя, био, аватар и обложка)
  Future<bool> updateUserProfile({
    required String name,
    required String bio,
    String? avatarBase64,
    String? coverBase64,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final currentPhone = prefs.getString('current_phone');

    if (currentPhone == null || currentPhone.isEmpty) {
      throw Exception('Номер телефона текущего пользователя не найден');
    }

    final Map<String, dynamic> data = {
      'phone_number': currentPhone,
      'name': name.trim(),
      'bio': bio.trim(),
      if (avatarBase64 != null && avatarBase64.isNotEmpty)
        'avatar_base64': avatarBase64,
      if (coverBase64 != null && coverBase64.isNotEmpty)
        'cover_base64': coverBase64,
    };

    final response = await dio.post(
      '/auth/update-profile',
      data: data,
    );

    return response.statusCode == 200 || response.statusCode == 201;
  }

  /// Получение текущих настроек конфиденциальности (GET /api/users/me/privacy)
  Future<PrivacySettingsMap> getPrivacySettings() async {
    final prefs = await SharedPreferences.getInstance();
    final currentPhone = prefs.getString('current_phone');

    if (currentPhone == null || currentPhone.isEmpty) {
      throw Exception('Номер телефона текущего пользователя не найден');
    }

    try {
      final response = await dio.get(
        '/users/me/privacy',
        queryParameters: {'phone_number': currentPhone},
      );
      final data = response.data as Map<String, dynamic>;
      return data.map((k, v) => MapEntry(k, v.toString()));
    } catch (e) {
      throw Exception('Не удалось загрузить настройки конфиденциальности: $e');
    }
  }

  /// Обновление настройки конфиденциальности (PATCH /api/users/me/privacy)
  Future<void> updatePrivacySetting(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    final currentPhone = prefs.getString('current_phone');

    if (currentPhone == null || currentPhone.isEmpty) {
      throw Exception('Номер телефона текущего пользователя не найден');
    }

    try {
      final response = await dio.patch(
        '/users/me/privacy',
        queryParameters: {'phone_number': currentPhone},
        data: {
          'key': key,
          'value': value,
          'phone_number': currentPhone,
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Ошибка сохранения настройки: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Не удалось сохранить настройку конфиденциальности: $e');
    }
  }
}