import 'package:flutter/material.dart';

/// Цветовая палитра дизайн-системы «Фликер»
abstract final class AppColors {
  // Обязательные константы по ТЗ
  static const Color black = Color(0xFF0A0A0A); // Основной черный Base/Black
  static const Color brand900 = Color(0xFFC3F032); // Акцентный салатовый Brand/900
  static const Color white = Color(0xFFFFFFFF); // Основной белый Base/White
  static const Color strokeDark = Color(0xFF414141); // Обводка главного аватара

  // Дополнительные цвета из текущего кода проекта (AlienProfileScreen / MainScreen)
  static const Color strokeCard = Color(0xFF1D1D1D); // Обводка блока друзей и табов
  static const Color textGray = Color(0xFF8E8E93); // Второстепенный серый текст

  // Дизайн-токены из макета профиля Figma (Node 868:10430)
  static const Color brandPrimary = Color(0xFFBDE038); // Акцентный салатовый (#BDE038)
  static const Color bgDark = Color(0xFF090B08); // Фон экрана (#090B08)
  static const Color bgDarkEnd = Color(0xFF0A0A0A); // Нижний цвет градиента карточки
  static const Color darkCharcoal = Color(0xFF151714); // Тёмный разделитель и текст кнопок (#151714)
  static const Color textMuted = Color(0xFF7B7B7B); // Серый текст био и неактивных табов (#7B7B7B)
  static const Color textFriends = Color(0xFF8B8D98); // Цвет счетчика друзей (#8B8D98)
  static const Color badgeStroke = Color(0xFF2C2C2C); // Обводка бейджа друзей (#2C2C2C)
  static const Color badgeText = Color(0xFFB9BBC6); // Текст бейджа друзей (#B9BBC6)

  // Токены теней и нижней навигации для профиля
  static const Color shadowXs = Color(0x0D000000); // Легкая тень кнопок
  static const Color navFade = Color(0xFF090B08); // Градиентное затухание под нижним баром
  static const Color navBackground = Color(0x801C1C1C); // Стеклянный фон навбара (1C1C1C, 50%)
  static const Color navInactive = Color(0xFFA1A1AA); // Неактивная иконка/текст навбара

  // Дизайн-токены для экрана редактирования профиля
  static const Color surface = Color(0xFF111111);        // обложка, поля ввода
  static const Color surfaceStroke = Color(0xFF1F1F1F);   // обводка полей
  static const Color avatarBadge = Color(0xFF171717);     // кнопка камеры у аватара
  static const Color textCounter = Color(0xFF4C4C4C);     // счётчик «150»
  static const Color brandDisabled = Color(0xFF475518);   // неактивная кнопка «Сохранить»
  static const Color danger = Color(0xFFFF3B30); // Красный цвет для опасных действий
  static const Color switchOffTrack = Color(0xFF27272A); // Темный фон выключенного свитча
  static const Color dividerGroup = Color(0xFF1F1F1F);   // Цвет линий-разделителей
  static const Color menuDivider = Color(0xFF2D302A); // разделитель пунктов меню
  static const Color destructive = Color(0xFFFF4D4D); // «Заблокировать»
  
  // Токены для модальных окон (Bottom Sheets) и SnackBar
  static const Color modalSurface = Color(0xF5141714);       // фон окна, 96%
  static const Color modalStroke = Color(0xFF2A2E28);        // рамка окна и разделители строк
  static const Color modalShadow = Color(0x66000000);        // тень модального окна
  static const Color radioStroke = Color(0xFF3A4036);        // кружок невыбранной причины
  static const Color selectedRowSurface = Color(0xFF202619); // выбранная строка
  static const Color inputSurface = Color(0xFF1A1D19);       // поле «Опишите ситуацию»
  static const Color buttonDisabled = Color(0xFF464646);     // неактивная кнопка
  static const Color snackbarSurface = Color(0x99111111);    // фон SnackBar, 60%
  static const Color snackbarShadow = Color(0x52000000);     // тень SnackBar
}